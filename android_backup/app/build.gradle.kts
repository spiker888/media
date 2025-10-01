plugins {
    id("com.android.application")
    kotlin("android")
}

android {
    namespace = "com.example.media_discover" // можно оставить как у тебя
    compileSdk = 34

    defaultConfig {
        applicationId = "com.example.media_discover" // ДОЛЖНО совпадать с package в Manifest и google-services.json
        minSdk = 23
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
        debug {
            // по желанию
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    // зависимости Flutter/плагинов подтянутся сами из .podspec/.gradle плагинов
}

// ПОДКЛЮЧЕНИЕ плагина Google Services (должно быть ПОСЛЕ android{}).
apply(plugin = "com.google.gms.google-services")
