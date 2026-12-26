import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing key: kept outside the repo, see README ("Making a release").
val releaseKeyFile =
    file("${System.getProperty("user.home")}/.backbench/release/key.properties")
val releaseKey = Properties().apply {
    if (releaseKeyFile.exists()) releaseKeyFile.inputStream().use { load(it) }
}

android {
    namespace = "com.sanjay.backbench"
    // flutter_local_notifications 23.x must compile against API 37 (newer than
    // Flutter's default). This only affects compilation, not targetSdk.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    // resValue (used for app_name below) is off by default in recent Android Gradle Plugin versions.
    buildFeatures {
        resValues = true
    }

    compileOptions {
        // flutter_local_notifications needs java.time on old Android (README).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.sanjay.backbench"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // App identity lives in two places: applicationId above + app_name here,
        // and kAppName in lib/app/app_info.dart. Change all three to rename the app.
        resValue("string", "app_name", "Backbench")
    }

    signingConfigs {
        if (releaseKeyFile.exists()) {
            create("release") {
                storeFile = file(releaseKey.getProperty("storeFile"))
                storePassword = releaseKey.getProperty("storePassword")
                keyAlias = releaseKey.getProperty("keyAlias")
                keyPassword = releaseKey.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            // Its own app on the phone, next to the released one: another key
            // signs it, and evals must never touch real data.
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Backbench dev")
        }
        release {
            // Without the key (another computer), fall back to the debug key so
            // `flutter run --release` still works. tools/release.sh refuses to
            // publish such a build.
            signingConfig = signingConfigs.getByName(
                if (releaseKeyFile.exists()) "release" else "debug",
            )
            // Lets a release build be tried next to an installed debug app:
            // BACKBENCH_ID_SUFFIX=.rc flutter build apk --release ...
            System.getenv("BACKBENCH_ID_SUFFIX")?.let { applicationIdSuffix = it }
            // R8 rules for the optional ML Kit script recognisers.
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Scrolling lists in the home-screen widgets, on old and new Android.
    implementation("androidx.core:core-remoteviews:1.1.0")
    testImplementation("junit:junit:4.13.2")
}

flutter {
    source = "../.."
}
