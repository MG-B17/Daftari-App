import java.util.Properties
import java.io.FileInputStream
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val isFastlaneBuild = providers.environmentVariable("FASTLANE_BUILD").orNull == "true"
val requestedTasks = gradle.startParameter.taskNames.map { it.lowercase() }
val isReleaseBundleRequested = requestedTasks.any {
    it.contains("bundlerelease") || it.contains("signreleasebundle")
}
val isReleaseBuildRequested = isReleaseBundleRequested || requestedTasks.any {
    it.contains("assemblerelease") || it.contains("packagerelease")
}

if (isFastlaneBuild && isReleaseBundleRequested) {
    throw GradleException(
        "FASTLANE_BUILD=true (debug signing) is forbidden for Android App Bundle release builds. " +
            "Unset FASTLANE_BUILD and configure android/key.properties for Google Play release signing.",
    )
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (!isFastlaneBuild && keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

if (!isFastlaneBuild && isReleaseBuildRequested) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException(
            "Missing android/key.properties required for release signing.",
        )
    }
    val requiredKeys = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
    val missingKeys = requiredKeys.filter {
        (keystoreProperties[it] as String?).isNullOrBlank()
    }
    if (missingKeys.isNotEmpty()) {
        throw GradleException(
            "Incomplete android/key.properties for release signing. Missing entries: ${missingKeys.joinToString(", ")}.",
        )
    }
    val configuredStoreFile = file(keystoreProperties["storeFile"] as String)
    if (!configuredStoreFile.exists()) {
        throw GradleException(
            "Configured release keystore file does not exist. Check storeFile in android/key.properties.",
        )
    }
}

android {
    namespace = "com.mgb.daftari"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.mgb.daftari"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    if (!isFastlaneBuild) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String?
                keyPassword = keystoreProperties["keyPassword"] as String?
                storeFile = keystoreProperties["storeFile"]?.let { file(it as String) }
                storePassword = keystoreProperties["storePassword"] as String?
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (isFastlaneBuild) {
                signingConfigs.getByName("debug")
            } else {
                signingConfigs.getByName("release")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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
    implementation("androidx.work:work-runtime-ktx:2.10.1")
}