import java.security.MessageDigest

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.sugarcane_model_bundle"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.sugarcane_model_bundle"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    androidResources {
        noCompress += listOf("tflite")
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

// Automatically archive release APKs into releases/v<versionName>/ for GitHub testing.
// Debug APKs (~145 MB) are excluded so repositories stay under GitHub's 100 MB file limit.
val repoRootDir = rootProject.projectDir.parentFile
val apkOutputsRootDir = file("$repoRootDir/build/app/outputs/apk")

tasks.matching {
    it.name == "assembleRelease"
}.configureEach {
    doLast {
        val variantName = name.removePrefix("assemble").lowercase()
        val variantDir = file("$apkOutputsRootDir/$variantName")
        if (!variantDir.exists()) return@doLast

        val vName = android.defaultConfig.versionName ?: "1.0.0"
        val vCode = android.defaultConfig.versionCode ?: 1
        val targetDir = file("$repoRootDir/releases/v$vName")
        targetDir.mkdirs()

        val apkFiles = variantDir.listFiles { f -> f.isFile && f.extension == "apk" } ?: emptyArray()
        for (apk in apkFiles) {
            val rawSuffix = apk.name.removePrefix("app-").removeSuffix(".apk")
            val abiTag = if (rawSuffix == variantName) {
                ""
            } else {
                "-${rawSuffix.removeSuffix("-$variantName")}"
            }
            val destName = "sugarcane-leaf-doctor-v${vName}+${vCode}${abiTag}-${variantName}.apk"
            val destFile = file("$targetDir/$destName")
            apk.copyTo(destFile, overwrite = true)

            val digest = MessageDigest.getInstance("SHA-256")
            destFile.inputStream().use { input ->
                val buffer = ByteArray(8192)
                var bytesRead = input.read(buffer)
                while (bytesRead != -1) {
                    digest.update(buffer, 0, bytesRead)
                    bytesRead = input.read(buffer)
                }
            }
            val sha256 = digest.digest().joinToString("") { b: Byte -> "%02x".format(b) }
            file("${destFile.absolutePath}.sha256").writeText("$sha256  $destName\n")
            println("Archived APK -> ${destFile.absolutePath}")
        }
    }
}
