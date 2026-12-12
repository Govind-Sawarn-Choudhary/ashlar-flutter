plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ashlarlawyerhub.ashlar_lawyer_hub"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.ashlarlawyerhub.ashlar_lawyer_hub"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    packaging {
        jniLibs {
            pickFirsts += listOf(
                "lib/arm64-v8a/libaosl.so",
                "lib/armeabi-v7a/libaosl.so",
                "lib/x86/libaosl.so",
                "lib/x86_64/libaosl.so",
            )
            // Agora "special-full" ships optional AI/beauty extensions (~45MB).
            // Consultation uses basic audio/video only — safe to omit for smaller APKs.
            val agoraOptionalExtensions = listOf(
                "libagora_clear_vision_extension.so",
                "libagora_lip_sync_extension.so",
                "libagora_spatial_audio_extension.so",
                "libagora_ai_noise_suppression_extension.so",
                "libagora_ai_noise_suppression_ll_extension.so",
                "libagora_segmentation_extension.so",
                "libagora_face_capture_extension.so",
                "libagora_ai_echo_cancellation_extension.so",
                "libagora_audio_beauty_extension.so",
                "libagora_ai_echo_cancellation_ll_extension.so",
                "libagora_content_inspect_extension.so",
                "libagora_video_av1_encoder_extension.so",
                "libagora_video_quality_analyzer_extension.so",
                "libagora_face_detection_extension.so",
                "libagora_screen_capture_extension.so",
                "libagora_video_encoder_extension.so",
            )
            excludes += agoraOptionalExtensions.map { "lib/**/$it" }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}
