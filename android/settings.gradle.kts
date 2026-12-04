// Remove conflicting ANDROID_PREFS_ROOT environment variable to fix AndroidLocationsException
try {
    val pe = Class.forName("java.lang.ProcessEnvironment")
    val fie = pe.getDeclaredField("theCaseInsensitiveEnvironment")
    fie.isAccessible = true
    @Suppress("UNCHECKED_CAST")
    val map = fie.get(null) as MutableMap<String, String>
    map.remove("ANDROID_PREFS_ROOT")
} catch (_: Exception) {
    try {
        val pe = Class.forName("java.lang.ProcessEnvironment")
        val fie = pe.getDeclaredField("theEnvironment")
        fie.isAccessible = true
        @Suppress("UNCHECKED_CAST")
        val map = fie.get(null) as MutableMap<String, String>
        map.remove("ANDROID_PREFS_ROOT")
    } catch (_: Exception) {}
}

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
    id("com.google.gms.google-services") version "4.4.2" apply false
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

include(":app")
