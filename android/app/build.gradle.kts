import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.isFile) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
// Preserve the existing app-module-relative path convention (android/app).
val releaseStoreFile = keystoreProperties.getProperty("storeFile")
    ?.trim()?.takeIf { it.isNotEmpty() }?.let { file(it) }

val validateReleaseSigningConfiguration = tasks.register("validateReleaseSigningConfiguration") {
    group = "verification"
    description = "Require the existing release signing identity before packaging a release."
    doLast {
        if (!keystorePropertiesFile.isFile) {
            throw GradleException(
                "Release signing requires android/key.properties. Configure the existing " +
                    "production/upload keystore using android/key.properties.example; do not use a debug key."
            )
        }
        val missing = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
            .filter { keystoreProperties.getProperty(it).isNullOrBlank() }
        if (missing.isNotEmpty()) {
            throw GradleException("Release signing: missing properties in android/key.properties: ${missing.joinToString()}.")
        }
        if (releaseStoreFile?.isFile != true || !releaseStoreFile.canRead()) {
            throw GradleException(
                "Release signing: storeFile must reference a readable existing keystore. " +
                    "Relative paths resolve from android/app; absolute paths are also supported."
            )
        }
    }
}

// Debug/profile and signingReport remain usable without release credentials.
tasks.matching { it.name.startsWith("pre") && it.name.endsWith("ReleaseBuild") }
    .configureEach { dependsOn(validateReleaseSigningConfiguration) }

android {
    namespace = "app.nexlingo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.nexlingo"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "environment"
    productFlavors {
        create("development") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["appName"] = "Nexlingo Dev"
        }
        create("staging") {
            dimension = "environment"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            manifestPlaceholders["appName"] = "Nexlingo Staging"
        }
        create("production") {
            dimension = "environment"
            manifestPlaceholders["appName"] = "Nexlingo"
        }
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = releaseStoreFile
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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

// Symbol publication is a separate, explicitly approved release operation.
tasks.matching {
    it.name.startsWith("uploadCrashlytics")
}.configureEach { enabled = false }
