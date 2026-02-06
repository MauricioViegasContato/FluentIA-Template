pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.9.1" apply false
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

include(":app")

// Workaround: some pub packages (e.g. older plugin modules) may lack a
// `namespace` in their Android build files which causes AGP configuration
// to fail. Set a fallback namespace for those subprojects at configuration
// time to allow local builds to proceed. This only applies to local
// development and avoids editing files in the pub cache.
gradle.projectsLoaded {
    rootProject.subprojects.forEach { proj ->
        try {
            if (proj.name.contains("record", ignoreCase = true)) {
                val androidExt = proj.extensions.findByName("android")
                if (androidExt != null) {
                    // Use a safe fallback namespace for the library module.
                    // Use Java reflection on the extension object to call
                    // `setNamespace(String)` if it exists. This avoids using
                    // Kotlin reflection APIs that may not be available here.
                    try {
                        val extObj = androidExt
                        val method = extObj.javaClass.methods.firstOrNull { it.name == "setNamespace" && it.parameterCount == 1 }
                        method?.invoke(extObj, "com.example.record")
                    } catch (_: Exception) {
                        // best-effort only
                    }
                }
            }
        } catch (_: Exception) {
            // ignore; keep configuration resilient
        }
    }
}
