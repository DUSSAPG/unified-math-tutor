import java.io.FileInputStream
import java.util.Base64
import java.util.Properties
import org.gradle.api.tasks.Copy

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
// MI-PARENT-03: a synthetic-data-only, debug-only identity and entrypoint.
val miParent03Flag = providers.gradleProperty("miParent03").orNull
if (miParent03Flag != null && miParent03Flag != "true") {
    throw GradleException("MI-PARENT-03: miParent03 must be omitted or exactly true")
}
val miParent03 = miParent03Flag == "true"
val miParent03AppId = "com.quantumlab.mathtutor.gb.parentlab03"
if (miParent03 && miProduct01) {
    throw GradleException("MI-PARENT-03: isolated identities are mutually exclusive")
}
if (!miParent03 && allDartDefines.any { it.startsWith("MI_PARENT_") }) {
    throw GradleException("MI-PARENT-03: MI_PARENT_* defines require the isolated parent identity")
}
if (miParent03) {
    val tasks = gradle.startParameter.taskNames
    if (tasks.size != 1 || tasks.single().substringAfterLast(':') != "assembleDebug") {
        throw GradleException("MI-PARENT-03: assembleDebug only; no profile, release or install tasks. Requested: ${tasks.joinToString()}")
    }
    val target = providers.gradleProperty("target").orNull
    val requiredTarget = rootProject.file("../lib/main_parent_intelligence_lab.dart").canonicalFile
    if (target == null || rootProject.file("..").resolve(target).canonicalFile != requiredTarget) {
        throw GradleException("MI-PARENT-03: dedicated lib/main_parent_intelligence_lab.dart required")
    }
    val expected = listOf("ENV=dev", "MI_PARENT_PILOT=true", "MI_PARENT_ANDROID_LAB=true")
    if (allDartDefines.sorted() != expected.sorted()) {
        throw GradleException("MI-PARENT-03: exactly ENV=dev, MI_PARENT_PILOT=true and MI_PARENT_ANDROID_LAB=true required")
    }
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
// MI-DEVICE-12: isolated family-test identity for a supervised child test.
// Opt-in only (-PmiFamily01=true); never a default. Its own application id,
// launcher label and app-private storage, so it never replaces or reads
// production, product01, MI-19, MI-22 or parentlab03. Child-facing, so it is
// assembleDebug of lib/main.dart with exactly ENV=prod: no 3D developer
// preview, no curriculum candidate viewer, no Parent Intelligence defines.
val miFamily01Flag = providers.gradleProperty("miFamily01").orNull
if (miFamily01Flag != null && miFamily01Flag != "true") {
    throw GradleException("MI-DEVICE-12: miFamily01 must be omitted or exactly true")
}
val miFamily01 = miFamily01Flag == "true"
val miFamily01AppId = "com.quantumlab.mathtutor.gb.family01"
if (miFamily01 && (miProduct01 || miParent03)) {
    throw GradleException("MI-DEVICE-12: isolated identities are mutually exclusive")
}
if (miFamily01) {
    val tasks = gradle.startParameter.taskNames
    if (tasks.size != 1 || tasks.single().substringAfterLast(':') != "assembleDebug") {
        throw GradleException("MI-DEVICE-12: family test requires assembleDebug only")
    }
    val target = providers.gradleProperty("target").orNull
    if (target != null &&
        rootProject.file("..").resolve(target).canonicalFile !=
        rootProject.file("../lib/main.dart").canonicalFile
    ) {
        throw GradleException("MI-DEVICE-12: family test requires the lib/main.dart entrypoint")
    }
    if (allDartDefines != listOf("ENV=prod")) {
        throw GradleException("MI-DEVICE-12: family test requires exactly ENV=prod")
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
            if (miParent03) miParent03AppId else if (miFamily01) miFamily01AppId else if (miProduct01) "com.quantumlab.mathtutor.gb.product01" else "com.quantumlab.mathtutor.gb"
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

// Isolated debug settings are separate from the existing GPU variant contract.
if (miParent03) {
    apply(from = "mi_parent03_debug.gradle")
}

flutter {
    source = "../.."
}

// MI-PARENT-11B: pubspec directory assets have no build-mode filter. Filter
// only Flutter's generated release copy, before AGP compresses/signs it. The
// source bundle and debug/profile outputs are never edited. Every release
// invocation uses the trusted production approval policy, even with ENV=dev.
// The task name/destination are pinned Flutter 3.47.7 integration points.
tasks.withType<Copy>().configureEach {
    if (name == "copyFlutterAssetsRelease") {
        outputs.upToDateWhen { false } // never reuse an unsanitised/stale copy
        doLast {
            val appRoot = rootProject.projectDir.parentFile
            val python = if (System.getProperty("os.name").startsWith("Windows")) {
                listOf("py", "-3")
            } else {
                listOf("python3")
            }
            val staged = providers.exec {
                isIgnoreExitValue = true
                commandLine(python + listOf(
                    "-I", "-B", File(appRoot, "scripts/production_asset_policy.py").path,
                    "--root", appRoot.path,
                    "--bundle", File(destinationDir, "flutter_assets").path,
                ))
            }
            logger.lifecycle(staged.standardOutput.asText.get())
            if (staged.result.get().exitValue != 0) {
                throw GradleException("MI-PARENT-11B: " + staged.standardError.asText.get())
            }
        }
    }
}
gradle.taskGraph.whenReady {
    if (allTasks.any { it.project == project && it.name == "assembleRelease" } ||
        allTasks.any { it.project == project && it.name == "bundleRelease" }
    ) {
        if (allTasks.none { it.project == project && it.name == "copyFlutterAssetsRelease" }) {
            throw GradleException("MI-PARENT-11B: release asset boundary task missing")
        }
    }
}

// MI-PRODUCT-04: the isolated build must never carry the production identity.
if (miProduct01 && android.defaultConfig.applicationId != miProduct01AppId) {
    throw GradleException("MI-PRODUCT-01 must build $miProduct01AppId")
}

if (miParent03 && android.defaultConfig.applicationId != miParent03AppId) {
    throw GradleException("MI-PARENT-03: independent application ID required")
}

if (miFamily01 && android.defaultConfig.applicationId != miFamily01AppId) {
    throw GradleException("MI-DEVICE-12: family test must build $miFamily01AppId")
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
        // MI-DEVICE-12: distinct launcher label for the family-test identity.
        if (miFamily01 && variant.buildType == "debug") {
            variant.sources.manifests.addStaticManifestFile(
                "src/miFamily01/AndroidManifest.xml",
            )
        }
        // MI-PRODUCT-01: distinct launcher label for the isolated identity.
        if (miProduct01 && variant.buildType in flutterGpuBuildTypes) {
            variant.sources.manifests.addStaticManifestFile(
                "src/miProduct01/AndroidManifest.xml",
            )
        }
    }
}
