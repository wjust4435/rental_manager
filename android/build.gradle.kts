allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// --- Safely fix missing namespaces and align Java/Kotlin JVM 17 target for plugins ---
subprojects {
    fun configurePluginDefaults(proj: Project) {
        proj.extensions.findByName("android")?.let { androidExt ->
            try {
                val namespaceProp = androidExt.javaClass.getMethod("getNamespace").invoke(androidExt)
                if (namespaceProp == null) {
                    androidExt.javaClass.getMethod("setNamespace", String::class.java).invoke(androidExt, proj.group.toString())
                }
            } catch (_: Exception) {
                // Safely ignore if the plugin structure doesn't match
            }
            try {
                val compileOptions = androidExt.javaClass.getMethod("getCompileOptions").invoke(androidExt)
                compileOptions.javaClass.getMethod("setSourceCompatibility", JavaVersion::class.java)
                    .invoke(compileOptions, JavaVersion.VERSION_17)
                compileOptions.javaClass.getMethod("setTargetCompatibility", JavaVersion::class.java)
                    .invoke(compileOptions, JavaVersion.VERSION_17)
            } catch (_: Exception) {
                // Safely ignore if the plugin structure doesn't match
            }
        }
        // Align JavaCompile & KotlinCompile tasks after plugin scripts evaluate so
        // plugins declaring Java 1.8 (e.g. workmanager_android) stay consistent on
        // both JDK 17 (GitHub Actions) and JDK 21 / newer Flutter (GitLab CI).
        proj.tasks.withType<org.gradle.api.tasks.compile.JavaCompile>().configureEach {
            sourceCompatibility = "17"
            targetCompatibility = "17"
        }
        proj.tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
            }
        }
    }

    // Check if the project is already evaluated to prevent Gradle crashes
    if (state.executed) {
        configurePluginDefaults(this)
    } else {
        afterEvaluate { configurePluginDefaults(this) }
    }
}