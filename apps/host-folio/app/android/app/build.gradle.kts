import java.security.MessageDigest
import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.vedroxlabs.host_folio"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.vedroxlabs.host_folio"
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
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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

// Host Folio edition key gate (spec "Edition codes", acceptance 6; F-19).
// A release app bundle (the Play upload) must embed the REAL Ed25519 public
// key: --dart-define=EDITION_PUBLIC_KEY=hfpk1.<base64url>. The build fails when
// it is missing, malformed, a test key (hfpk1test.) or listed by fingerprint in
// tool/edition_test_keys.txt. Public keys are not secret; no private key is
// read. Release APKs (CI manifest inspection) are not gated: they never go to
// Play, and without a real key the app keeps codes inactive.
// Kept inside one lambda (no script-level declarations): Android lint crashes
// on script-level members in Gradle Kotlin scripts.
gradle.taskGraph.whenReady {
    val bundlingRelease = allTasks.any {
        it.project == project && it.name.startsWith("bundle") && it.name.endsWith("Release")
    }
    if (bundlingRelease) {
        val raw = (project.findProperty("dart-defines") as String?) ?: ""
        val value = raw.split(",").filter { it.isNotBlank() }.map {
            try {
                String(Base64.getDecoder().decode(it))
            } catch (e: IllegalArgumentException) {
                ""
            }
        }.firstOrNull { it.startsWith("EDITION_PUBLIC_KEY=") }?.substringAfter("=")?.trim() ?: ""
        val bytes = if (value.startsWith("hfpk1.")) {
            try {
                Base64.getUrlDecoder().decode(value.removePrefix("hfpk1."))
            } catch (e: IllegalArgumentException) {
                null
            }
        } else {
            null
        }
        val listFile = rootProject.file("../tool/edition_test_keys.txt")
        val testFingerprints = if (listFile.exists()) {
            listFile.readLines().map { it.trim() }.filter { it.isNotEmpty() && !it.startsWith("#") }.toSet()
        } else {
            emptySet()
        }
        val fingerprint = bytes?.let { b ->
            MessageDigest.getInstance("SHA-256").digest(b).joinToString("") { "%02x".format(it) }
        }
        val problem = when {
            value.isEmpty() -> "EDITION_PUBLIC_KEY is not set (Founder item F-19)."
            value.startsWith("hfpk1test.") -> "EDITION_PUBLIC_KEY is a test key."
            bytes == null || bytes.size != 32 -> "EDITION_PUBLIC_KEY is malformed."
            fingerprint in testFingerprints -> "EDITION_PUBLIC_KEY matches a listed test-key fingerprint."
            else -> null
        }
        if (problem != null) {
            throw GradleException(
                "Host Folio release bundle refused: $problem Build with " +
                    "--dart-define=EDITION_PUBLIC_KEY=<real public key>, see tool/edition_tool.dart.",
            )
        }
    }
}
