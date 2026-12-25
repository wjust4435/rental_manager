import java.util.Base64
import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.wjust4435.rental_manager"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.wjust4435.rental_manager"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val ciKeystorePath = System.getenv("KEYSTORE_PATH")
        ?: System.getenv("CI_PROJECT_DIR")?.let { "$it/.gitlab/secure_files/rental_manager_release.jks" }
    val ciKeystoreFile = ciKeystorePath?.let { file(it) }
    val ciKeystorePassword = System.getenv("KEYSTORE_PASSWORD")
    val ciKeyAlias = System.getenv("KEY_ALIAS")
    val ciKeyPassword = System.getenv("KEY_PASSWORD")
    val hasCiSigning = System.getenv("CI") != null &&
        ciKeystoreFile != null &&
        ciKeystoreFile.exists() &&
        !ciKeystorePassword.isNullOrEmpty() &&
        !ciKeyAlias.isNullOrEmpty() &&
        !ciKeyPassword.isNullOrEmpty()

    val keystorePropertiesFile = rootProject.file("key.properties")
    val keystoreProperties = Properties()
    val hasLocalSigning = if (keystorePropertiesFile.exists()) {
        keystoreProperties.load(FileInputStream(keystorePropertiesFile))
        val storePath = keystoreProperties.getProperty("storeFile")
        !storePath.isNullOrBlank() && file(storePath).exists()
    } else {
        false
    }

    signingConfigs {
        if (hasCiSigning || hasLocalSigning) {
            create("release") {
                if (hasCiSigning) {
                    storeFile = ciKeystoreFile
                    storePassword = ciKeystorePassword
                    keyAlias = ciKeyAlias
                    keyPassword = ciKeyPassword
                } else {
                    storeFile = file(keystoreProperties.getProperty("storeFile"))
                    storePassword = keystoreProperties.getProperty("storePassword")
                    keyAlias = keystoreProperties.getProperty("keyAlias")
                    keyPassword = keystoreProperties.getProperty("keyPassword")
                }
            }
        }
    }

    buildTypes {
        debug {
            if (hasLocalSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
        release {
            if (hasCiSigning || hasLocalSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

// Include REQUEST_INSTALL_PACKAGES only for direct-distribution builds (--dart-define=FLAVOR=fdroid or FLAVOR=play omits it)
val dartDefinesRaw = project.findProperty("dart-defines")?.toString() ?: ""
val decodedDartDefines = dartDefinesRaw.split(",")
    .filter { it.isNotBlank() }
    .mapNotNull { encoded ->
        runCatching {
            String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
        }.getOrNull()
    }
val isFdroidFlavor = decodedDartDefines.any { it.equals("FLAVOR=fdroid", ignoreCase = true) } ||
    project.findProperty("fdroid")?.toString()?.toBoolean() == true
val isPlayFlavor = decodedDartDefines.any { it.equals("FLAVOR=play", ignoreCase = true) } ||
    project.findProperty("play")?.toString()?.toBoolean() == true
val usesStoreUpdates = isFdroidFlavor || isPlayFlavor

androidComponents {
    onVariants { variant ->
        if (!usesStoreUpdates) {
            variant.sources.manifests.addStaticManifestFile("src/updater/AndroidManifest.xml")
        }
    }
}

tasks.configureEach {
    if (name.endsWith("MainManifest") || name.endsWith("Manifest")) {
        inputs.property("usesStoreUpdates", usesStoreUpdates)
    }
}