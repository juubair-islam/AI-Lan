plugins {
    id("com.android.application")
    id("kotlin-android")
    // ── IMPORTANT: Firebase Google Services plugin ──────────────────────────
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    // This MUST match your Firebase console setup
    namespace = "com.example.ai_language_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.ai_language_app"
        
        // ── IMPORTANT: Firebase requires minSdk 21 ──────────────────────────
        minSdk = 21 
        // ────────────────────────────────────────────────────────────────────
        
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Helps avoid "dex" errors with many libraries
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // Signing with the debug keys for now so building works
            signingConfig = signingConfigs.getByName("debug")
            minifyEnabled = false
            shrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase BOM (Bill of Materials) ensures version compatibility
    implementation(platform("com.google.firebase:firebase-bom:32.7.4"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("androidx.multidex:multidex:2.0.1")
}