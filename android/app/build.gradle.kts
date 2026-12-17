import java.io.FileInputStream
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use(keystoreProperties::load)
}
// MI-PRODUCT-01: isolated developer identity for the consolidated build with
// the developer-only Flight Path Lab 3D pilot. Opt-in only
// (ORG_GRADLE_PROJECT_miProduct01=true); never a default. It gets its own
// application id and label so it can sit beside production
// (com.quantumlab.mathtutor.gb), MI-19 (.mi19) and MI-22 (.mi22) without
// replacing or reading any of them, and it can only be a debug or profile
// build with exactly ENV=prod and the 3D prototype flag (perf log optional).
val miProduct01Flag = providers.gradleProperty("miProduct01").orNull
if (miProduct01Flag != null && miProduct01Flag != "true") {
    throw GradleException("miProduct01 must be omitted or exactly true")
}
val miProduct01 = miProduct01Flag == "true"
// MI-PRODUCT-04: the developer curriculum candidate viewer. Its defines are
// accepted only in this isolated identity, only together, and only with the
// exact app-private archive path (never shared or external storage).
val miProduct01AppId = "com.quantumlab.mathtutor.gb.product01"
val miCurrViewerDefines = listOf(
    "MI_CURR_CANDIDATE_VIEWER=true",
    "MI_CURR_CANDIDATE_PACKAGE=/data/user/0/$miProduct01AppId/files/mi_curr/candidate-package.zip",
)
val allDartDefines = (providers.gradleProperty("dart-defines").orNull ?: "")
    .split(',').filter { it.isNotEmpty() }.map {
        String(Base64.getDecoder().decode(it), Charsets.UTF_8)
    }
if (!miProduct01 && allDartDefines.any { it.startsWith("MI_CURR_") }) {
    throw GradleException("MI_CURR_* defines are allowed only in the isolated MI-PRODUCT-01 build")
}
if (miProduct01) {
    val tasks = gradle.startParameter.taskNames
    val allowedTasks = setOf("assembleDebug", "assembleProfile")
    if (tasks.size != 1 || tasks.single().substringAfterLast(':') !in allowedTasks) {
        throw GradleException("MI-PRODUCT-01 requires assembleDebug or assembleProfile only")
    }
    // Entrypoint: only the product's lib/main.dart (default when omitted).
    val target = providers.gradleProperty("target").orNull
    if (target != null) {
        val mainDart = rootProject.file("../lib/main.dart").canonicalFile
        // Relative targets resolve against the Flutter project root.
        val given = rootProject.file("..").resolve(target).canonicalFile
        if (given != mainDart) {
            throw GradleException("MI-PRODUCT-01 requires the lib/main.dart entrypoint")
        }
    }
    val definitions = allDartDefines.filter { it != "FLIGHT_PATH_3D_PERF_LOG=true" }
    val expected = listOf("ENV=prod", "FLIGHT_PATH_3D_PROTOTYPE=true")
    val expectedWithViewer = expected + miCurrViewerDefines
    if (definitions.sorted() != expected.sorted() &&
        definitions.sorted() != expectedWithViewer.sorted()
    ) {
        throw GradleException(
            "MI-PRODUCT-01 requires exactly ENV=prod and FLIGHT_PATH_3D_PROTOTYPE=true, " +
                "optionally with both MI_CURR_CANDIDATE_VIEWER=true and the exact " +
                "app-private MI_CURR_CANDIDATE_PACKAGE path",
        )
    }
}
// MI-PRODUCT-04: unapproved curriculum candidates must never be bundled as
// assets (no flavours here, so an asset would reach every APK).
run {
    val pubspec = rootProject.file("../pubspec.yaml").readText()
    for (banned in listOf("dev_content", "candidate-package", "lesson_bank")) {
        if (pubspec.contains(banned)) {
            throw GradleException("pubspec.yaml must not bundle curriculum candidates ($banned)")
        }
    }
}

val isReleaseBuild =
    gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }
if (isReleaseBuild) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException(
            "Release signing requires android/key.properties. " +
                "See android/RELEASE_SIGNING_GUIDE.md.",
        )
    }
    val requiredSigningProperties =
        listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
    val missingSigningProperties =
        requiredSigningProperties.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
    if (missingSigningProperties.isNotEmpty()) {
        throw GradleException(
            "android/key.properties is missing: ${missingSigningProperties.joinToString()}.",
        )
    }
}

android {
    // TODO: change namespace to production ID before first release (see RELEASE_SIGNING_GUIDE.md)
    namespace = "com.quantumlab.mathtutor.gb"
    compileSdk = 36   // flutter.compileSdkVersion resolves to 36 in Flutter 3.41.2
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: set per-flavor applicationId before release (see docs/store_readiness/PACKAGE_ID_PLAN.md)
        applicationId =
            if (miProduct01) "com.quantumlab.mathtutor.gb.product01" else "com.quantumlab.mathtutor.gb"
        minSdk = 24     // flutter.minSdkVersion in Flutter 3.41.2
        targetSdk = 36  // flutter.targetSdkVersion in Flutter 3.41.2
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let(::file)
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

// MI-PRODUCT-04: the isolated build must never carry the production identity.
if (miProduct01 && android.defaultConfig.applicationId != miProduct01AppId) {
    throw GradleException("MI-PRODUCT-01 must build $miProduct01AppId")
}

// MI-INT-02E (D-1): Flutter GPU opt-in for the Flight Path Lab 3D prototype.
// flutter_scene needs io.flutter.embedding.android.EnableFlutterGPU=true.
// It is merged ONLY into debug/profile variants built with
// --dart-define=FLIGHT_PATH_3D_PROTOTYPE=true, mirroring
// BuildFlags.flightPath3dDevEntry (flag && !kReleaseMode). Release variants
// and every flag-off build keep the main manifest unchanged.
val flutterGpuOverlayManifest = "src/flightPath3dGpu/AndroidManifest.xml"
val flutterGpuBuildTypes = setOf("debug", "profile")

fun decodedDartDefines(): Map<String, String> {
    val raw = project.findProperty("dart-defines")?.toString() ?: return emptyMap()
    return raw.split(",").filter { it.isNotBlank() }.mapNotNull { encoded ->
        val define = String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
        val eq = define.indexOf('=')
        if (eq <= 0) null else define.substring(0, eq) to define.substring(eq + 1)
    }.toMap()
}

val flightPath3dPrototype = decodedDartDefines()["FLIGHT_PATH_3D_PROTOTYPE"] == "true"

androidComponents {
    onVariants { variant ->
        if (flightPath3dPrototype && variant.buildType in flutterGpuBuildTypes) {
            variant.sources.manifests.addStaticManifestFile(flutterGpuOverlayManifest)
        }
        // MI-PRODUCT-01: distinct launcher label for the isolated identity.
        if (miProduct01 && variant.buildType in flutterGpuBuildTypes) {
            variant.sources.manifests.addStaticManifestFile(
                "src/miProduct01/AndroidManifest.xml",
            )
        }
    }
}
