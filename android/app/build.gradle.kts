plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.blangkis_app"
    
    // --- WAJIB 36 SESUAI REQUEST ERROR ---
    compileSdk = 36 
    // -------------------------------------

    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.blangkis_app"
        
        // Midtrans butuh minimal 21
        minSdk = flutter.minSdkVersion 

        // Target juga naikkan ke 36
        targetSdk = 36
        
        // Syntax Kotlin yang benar adalah toInt()
        versionCode = flutter.versionCode.toInt()
        versionName = flutter.versionName
        
        multiDexEnabled = true

        // Settingan Midtrans
        manifestPlaceholders["MIDTRANS_CLIENT_KEY"] = "Mid-client-4c1rER8E-lcTD8QK"
        manifestPlaceholders["MIDTRANS_MERCHANT_BASE_URL"] = "https://app.sandbox.midtrans.com/snap/v1/transactions/"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
    
    packaging {
        resources {
            excludes += "/META-INF/{AL2.0,LGPL2.1}"
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}
