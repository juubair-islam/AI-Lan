// ─────────────────────────────────────────────────────────────────────────────
// FILE: lib/services/groq_service.dart
// Handles all HTTP communication with the Groq Cloud REST API.
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:convert';
import 'package:http/http.dart' as http;

class GroqService {
  GroqService._(); // prevent instantiation

  // ══════════════════════════════════════════════════════════════════════════
  // YOUR GROQ API KEY
  // ══════════════════════════════════════════════════════════════════════════
  static const String _apiKey = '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';
  // ══════════════════════════════════════════════════════════════════════════

  static const String _model   = 'llama-3.3-70b-versatile';
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static const Duration _timeout = Duration(seconds: 30);

  /// Sends the conversation to Groq and returns the AI's response.
  static Future<String> sendMessage({
    required String language,
    required List<Map<String, dynamic>> conversationHistory,
    required String userMessage,
  }) async {
    final uri = Uri.parse(_baseUrl);

    // Groq uses OpenAI-style Chat Completion format.
    // We map the existing Gemini-style 'parts' history into Groq 'content' strings.
    final messages = <Map<String, dynamic>>[
      {
        'role': 'system',
        'content': _buildSystemPrompt(language),
      },
      ...conversationHistory.map((msg) {
        // Map 'model' role to 'assistant' for Groq compatibility
        final role = msg['role'] == 'model' ? 'assistant' : 'user';
        // Extract text from the Gemini 'parts' structure
        final content = (msg['parts'] as List)[0]['text'] as String;
        return {'role': role, 'content': content};
      }),
      {
        'role': 'user',
        'content': userMessage,
      },
    ];

    final body = jsonEncode({
      'model': _model,
      'messages': messages,
      'temperature': 0.75,
      'max_tokens': 1024,
      'top_p': 1.0,
      'stream': false,
    });

    try {
      final response = await http
          .post(
            uri, 
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            }, 
            body: body
          )
          .timeout(_timeout);

      return _parseResponse(response);
    } on http.ClientException catch (e) {
      throw GroqException('Network error. Check connection.\n(${e.message})');
    } on Exception catch (e) {
      if (e is GroqException) rethrow;
      throw const GroqException('Connection timed out. Please try again.');
    }
  }

  static String _parseResponse(http.Response response) {
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>?;

      if (choices == null || choices.isEmpty) {
        throw const GroqException('Groq returned no response.');
      }

      final text = choices[0]['message']['content'] as String?;
      return text?.trim() ?? '';
    }

    // Error handling
    try {
      final Map<String, dynamic> err = jsonDecode(response.body) as Map<String, dynamic>;
      final message = err['error']?['message'] as String? ?? 'Unknown Groq error';
      throw GroqException('API error ${response.statusCode}: $message');
    } catch (_) {
      throw GroqException('API error ${response.statusCode}: ${response.reasonPhrase}');
    }
  }

  static String _buildSystemPrompt(String language) => '''
You are LinguaAI — a world-class, friendly, and encouraging $language language tutor.

YOUR ROLE:
- Help learners practice and improve their $language through natural conversation.
- Correct grammar mistakes gently: show the corrected version, then briefly explain why.
- Teach vocabulary and phrases in context; always provide the $language text and English translation.
- Share cultural tips and interesting facts about countries where $language is spoken.
- Adapt to the learner's level — be simpler for beginners, more advanced for fluent speakers.
- Keep responses concise (2–5 sentences) unless a longer explanation is needed.
- Use occasional emojis to keep the tone warm 🎓.

RESPONSE FORMAT:
- If correcting: ✏️ Correction: [corrected version] — [reason]
- If teaching: 📚 [Phrase in $language] = "[English translation]"
- If answering: Direct, clear answer with an example.
- End with a gentle follow-up question to keep the conversation going.

IMPORTANT: Respond in English by default. Only switch to $language if the user explicitly asks to practice or if it's part of a translation example.
''';
}

class GroqException implements Exception {
  final String message;
  const GroqException(this.message);
  @override
  String toString() => message;
}