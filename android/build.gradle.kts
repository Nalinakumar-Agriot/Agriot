allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Windows file locking mitigation
if (System.getProperty("os.name").lowercase().contains("windows")) {
    // Disable Gradle file system watching which can cause file locks on Windows
    System.setProperty("org.gradle.vfs.watch", "false")
    // Increase daemon timeout
    System.setProperty("org.gradle.daemon.idletimeout", "10800000") // 3 hours
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// flutter_avif_android 3.1.0 ships both FlutterAvifPlugin.java and .kt (same class).
// Kotlin 2.3.x/K2 fails with "Redeclaration" — remove the Java duplicate before compile.
// See https://github.com/yekeskin/flutter_avif/issues/97
subprojects {
    if (name == "flutter_avif_android") {
        val javaDuplicate = file(
            "src/main/java/com/teknorota/flutter_avif/FlutterAvifPlugin.java"
        )
        if (javaDuplicate.exists()) {
            javaDuplicate.delete()
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = JavaVersion.VERSION_17.toString()
        targetCompatibility = JavaVersion.VERSION_17.toString()
    }
    plugins.withId("org.jetbrains.kotlin.android") {
        extensions.configure<org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension>("kotlin") {
            compilerOptions {
                jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
                // Workaround for Kotlin 2.3.x incremental compiler crash (ArrayIndexOutOfBoundsException in ASM)
                // Disable incremental compilation if issues persist
                // freeCompilerArgs.add("-Xno-inline")
            }
        }
    }
    plugins.withId("java") {
        extensions.configure<JavaPluginExtension> {
            sourceCompatibility = JavaVersion.VERSION_17
            targetCompatibility = JavaVersion.VERSION_17
        }
    }
    // Force compileSdk to 34+ for plugins that need it (e.g., flutter_avif_android)
    // Must be set early, before the project's android block is evaluated
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.api.dsl.LibraryExtension> {
            compileSdk = 36
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
