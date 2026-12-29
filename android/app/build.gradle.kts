import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Your own signing key, kept out of git. See docs/release.md.
val keyFile = rootProject.file("key.properties")
val key = Properties().apply { if (keyFile.exists()) keyFile.inputStream().use { load(it) } }

// True only for a Google Play bundle that carries the AI model.
val aiPacks = providers.gradleProperty("aiPacks").orNull == "true"

android {
    val flavor = if (aiPacks) "play" else "plain"
    sourceSets["main"].kotlin.directories += "src/$flavor/kotlin"
    sourceSets["release"].manifest.srcFile("src/$flavor/AndroidManifest.xml")
    if (aiPacks) {
        assetPacks += listOf(":ai_model_a", ":ai_model_b") +
            listOf(":ai_model_small").filter { findProject(it) != null }
    }

    namespace = "app.fintrack.fintrack"
    compileSdk {
        version = release(37) { minorApiLevel = 0 }
    }
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.fintrack.fintrack"
        // The on-device AI runtime needs Android 11.
        minSdk = 30
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyFile.exists()) {
            create("release") {
                storeFile = file(key.getProperty("storeFile"))
                storePassword = key.getProperty("storePassword")
                keyAlias = key.getProperty("keyAlias")
                keyPassword = key.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without a key this is a build for your own phone. Google Play refuses it.
            signingConfig = signingConfigs.getByName(if (keyFile.exists()) "release" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("androidx.appcompat:appcompat:1.7.1")
    if (aiPacks) implementation("com.google.android.play:ai-delivery:0.2.0-beta01")
}
