// android/settings.gradle.kts

pluginManagement {
    // Путь к Flutter SDK
    val flutterSdkPath = run {
        val props = java.util.Properties()
        file("local.properties").inputStream().use { props.load(it) }
        val p = props.getProperty("flutter.sdk")
        require(p != null) { "flutter.sdk not set in local.properties" }
        p
    }

    // Подключаем gradle-скрипты Flutter
    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }

    // ВАЖНО: без этого Flutter считает проект неподдерживаемым
    plugins {
        id("dev.flutter.flutter-plugin-loader") version "1.0.0"
        // версии возьми из своего скрина/проекта
        id("com.android.application") version "8.9.1" apply false
        id("org.jetbrains.kotlin.android") version "2.1.0" apply false
    }
}

// Общие репозитории для зависимостей
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.PREFER_SETTINGS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "media_discover"
include(":app")
