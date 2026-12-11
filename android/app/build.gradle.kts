import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firma de release estable: busca key.properties en android/ y, si no está,
// en ~/.android/gym-app/ (lo crea `make android-keystore`). Sin él se firma con
// la clave de debug de la máquina y el móvil puede rechazar la actualización.
val keyPropertiesFile =
    listOf(
        rootProject.file("key.properties"),
        File(System.getProperty("user.home"), ".android/gym-app/key.properties"),
    ).firstOrNull { it.exists() }
val keyProperties =
    Properties().apply { keyPropertiesFile?.inputStream()?.use { load(it) } }

android {
    namespace = "com.example.gym_app"
    // flutter_local_notifications y androidx.core 1.19 exigen compilar contra 37.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications needs java.time on older Android.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.gym_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Health Connect (package:health) needs API 26.
        minSdk = maxOf(flutter.minSdkVersion, 26)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyPropertiesFile != null) {
            create("release") {
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
                storePassword = keyProperties.getProperty("storePassword")
                storeFile =
                    keyProperties.getProperty("storeFile")?.let {
                        keyPropertiesFile.parentFile.resolve(it)
                    }
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                if (keyPropertiesFile != null) {
                    signingConfigs.getByName("release")
                } else {
                    logger.warn(
                        "Sin key.properties: la APK de release se firma con la clave de debug. " +
                            "Ejecuta `make android-keystore` para una firma estable.",
                    )
                    signingConfigs.getByName("debug")
                }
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
