import java.io.FileInputStream
import java.util.Properties

val keyProperties = Properties()
val keyPropertiesFile = rootProject.file("key.properties")

if (keyPropertiesFile.isFile) {
    FileInputStream(keyPropertiesFile).use { keyProperties.load(it) }
}

fun releaseSigningProperty(name: String): String? =
    keyProperties.getProperty(name)?.trim()?.takeIf { it.isNotEmpty() }

fun validateReleaseSigning() {
    if (!keyPropertiesFile.isFile) {
        throw GradleException(
            "Assinatura release não configurada: android/key.properties está ausente.",
        )
    }

    val requiredProperties = listOf(
        "keyAlias",
        "keyPassword",
        "storeFile",
        "storePassword",
    )
    val missingProperties = requiredProperties.filter {
        releaseSigningProperty(it) == null
    }

    if (missingProperties.isNotEmpty()) {
        throw GradleException(
            "Assinatura release não configurada: propriedades obrigatórias ausentes.",
        )
    }

    val configuredStoreFile = file(releaseSigningProperty("storeFile")!!)
    if (!configuredStoreFile.isFile) {
        throw GradleException(
            "Assinatura release não configurada: o keystore indicado não existe.",
        )
    }
}

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// Alternate hosts are for historical and synthetic tests. The default is local-only.
val localLab = providers.gradleProperty("lifeOsLocalLab").orNull == "true"
val fenceFixture = providers.gradleProperty("lifeOsFenceFixture").orNull
require(fenceFixture == null || (!localLab && fenceFixture in listOf("uid", "p1", "local"))) {
    "The native fence requires a dedicated Android fixture package."
}
val fenceLab = fenceFixture != null
val officialCandidate = providers.gradleProperty("lifeOsOfficialLocalCandidate").orNull == "true"
val candidateUpdate = providers.gradleProperty("lifeOsOfficialLocalCandidateUpdate").orNull == "true"
require(!officialCandidate || (!localLab && !fenceLab))
require(!candidateUpdate || officialCandidate)
val officialStartup = !localLab && !fenceLab
val qualificationUpdate = providers.gradleProperty("lifeOsQualificationUpdate").orNull == "true"
require(!qualificationUpdate || (officialStartup && !officialCandidate))
val unsignedQualification = providers.gradleProperty("lifeOsUnsignedQualification").orNull == "true"
require(!unsignedQualification || (officialStartup && !officialCandidate))

if (officialStartup) {
    // Named Gradle modules contributed by Flutter packages shared with historical Dart tests.
    val historicalPlugins = listOf(
        "cloud_firestore", "firebase_analytics", "firebase_app_check", "firebase_auth",
        "firebase_core", "firebase_crashlytics", "google_sign_in_android", "in_app_purchase_android",
        "flutter_local_notifications", "flutter_timezone", "image_picker_android",
        "share_plus", "url_launcher_android", "integration_test",
    )
    configurations.configureEach {
        historicalPlugins.forEach { exclude(mapOf("module" to it)) }
    }
}
val fenceUpdate = providers.gradleProperty("lifeOsFenceUpdate").orNull == "true"
require(!fenceUpdate || fenceLab)

android {
    namespace = "com.rafalacerda.lifeos"
    compileSdk = 36 
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.rafalacerda.lifeos"
        if (localLab) applicationIdSuffix = ".localdev"
        if (fenceLab) applicationIdSuffix = ".fence$fenceFixture"
        // The official host identifies its Android process before admitting the Dart engine.
        minSdk = if (officialStartup || fenceLab) 28 else 24
        targetSdk = 36 
        multiDexEnabled = true // Corrigido
        versionCode = flutter.versionCode + if (fenceUpdate || candidateUpdate || qualificationUpdate) 1 else 0
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = releaseSigningProperty("keyAlias")
            keyPassword = releaseSigningProperty("keyPassword")
            storeFile = releaseSigningProperty("storeFile")?.let { file(it) }
            storePassword = releaseSigningProperty("storePassword")
        }
    }

    buildTypes {
        release {
            if (!unsignedQualification) signingConfig = signingConfigs.getByName("release")
        }
    }
    if (localLab) {
        buildTypes.matching { it.name == "profile" }.configureEach { isDebuggable = true }
        sourceSets.getByName("debug").manifest.srcFile("src/localLab/AndroidManifest.xml")
        sourceSets.getByName("profile").manifest.srcFile("src/localLabProfile/AndroidManifest.xml")
    }
    if (fenceLab) {
        buildTypes.getByName("profile").isDebuggable = true
        sourceSets.getByName("profile").manifest.srcFile("src/fenceLab/AndroidManifest.xml")
    }
    if (officialStartup) {
        buildTypes.getByName("profile").apply {
            isDebuggable = true
            signingConfig = signingConfigs.getByName("debug")
        }
    }
    if (officialStartup) {
        // The default host registers its local Kotlin plugin list after native admission.
        sourceSets.getByName("main").java.setSrcDirs(listOf("src/officialLocalCandidate/java"))
        listOf("debug", "profile", "release").forEach { buildType ->
            sourceSets.getByName(buildType).manifest.srcFile("src/officialLocalCandidate/AndroidManifest.xml")
            sourceSets.getByName(buildType).res.srcDir("src/officialLocalCandidate/res")
        }
    }
}

if (fenceLab) {
    kotlin.sourceSets.getByName("profile").kotlin.srcDir("src/fenceLab/kotlin")
    androidComponents.beforeVariants(androidComponents.selector()) {
        if (it.buildType != "profile") it.enable = false
    }
}

if (officialStartup) {
    kotlin.sourceSets.getByName("main").kotlin.srcDir("src/officialLocalCandidate/kotlin")
} else {
    kotlin.sourceSets.getByName("main").kotlin.srcDir("src/legacyHost/kotlin")
}

if (officialCandidate) {
    androidComponents.beforeVariants(androidComponents.selector()) {
        if (it.buildType != "profile") it.enable = false
    }
}

if (localLab || fenceLab || officialCandidate) {
    androidComponents.beforeVariants(androidComponents.selector().withBuildType("release")) {
        it.enable = false
    }
}

tasks.matching { it.name.startsWith("compileFlutterBuild") }.configureEach {
    doFirst {
        val target = project.findProperty("target")?.toString()?.replace('\\', '/') ?: "lib/main.dart"
        val allowed = listOf("lib/main_local.dart", "integration_test/local_tasks_native_test.dart", "integration_test/local_finance_native_test.dart", "integration_test/local_habits_native_test.dart", "integration_test/local_goals_native_test.dart", "integration_test/local_checkin_native_test.dart", "integration_test/local_study_native_test.dart", "integration_test/local_focus_native_test.dart", "integration_test/local_health_native_test.dart", "integration_test/local_home_native_test.dart", "integration_test/local_market_native_test.dart", "integration_test/local_market_capacity_native_test.dart", "integration_test/local_profile_native_test.dart", "integration_test/local_task_reminder_native_test.dart", "integration_test/local_notification_center_native_test.dart")
        val localTarget = allowed.any { target == it || target.endsWith("/$it") }
        val candidateTarget = "lib/main_official_local_candidate.dart"
        fun isTarget(entry: String) = target == entry || target.endsWith("/$entry")
        if (officialStartup && !officialCandidate && !isTarget("lib/main.dart")) {
            throw GradleException("The official Android host can build only lib/main.dart.")
        }
        if (officialCandidate != (target == candidateTarget || target.endsWith("/$candidateTarget"))) {
            throw GradleException("The official Local-First candidate requires its explicit profile target.")
        }
        val fenceTarget = "integration_test/native_writer_fence_probe.dart"
        if (fenceLab != (target == fenceTarget || target.endsWith("/$fenceTarget"))) {
            throw GradleException("The native writer fence probe requires its isolated package.")
        }
        if (localLab && !localTarget) {
            throw GradleException("Local lab requires an explicitly qualified local entrypoint.")
        }
        if (!localLab && localTarget) {
            throw GradleException("Local entrypoint requires the isolated lifeOsLocalLab package.")
        }
    }
}

tasks.matching { it.name == "validateSigningRelease" }.configureEach {
    doFirst {
        if (!unsignedQualification) validateReleaseSigning()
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
    implementation("androidx.multidex:multidex:2.0.1") // Corrigido
}
