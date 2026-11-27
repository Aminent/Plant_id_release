buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.google.gms:google-services:4.4.0") // Firebase dependency
    }
}

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    // The Firebase plugin will be applied later with apply plugin
}

// Apply the Google Services plugin
apply(plugin = "com.google.gms.google-services")

android {
    namespace = "com.example.enaya_care"
    compileSdk = 35
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.enaya_care"
        minSdk = 21  // Set this explicitly
        targetSdk = 33  // Set this explicitly
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Add any Firebase libraries you need here
    // For example:
    // implementation(platform("com.google.firebase:firebase-bom:32.5.0"))
    // implementation("com.google.firebase:firebase-analytics")
}