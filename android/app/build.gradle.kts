plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "ch.oevi.oevi"
    // flutter_local_notifications und androidx.core brauchen API 37 zum
    // Kompilieren (ändert nichts am Mindest- oder Ziel-Android).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Für flutter_local_notifications (java.time auf älteren Geräten).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "ch.oevi.oevi"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Android 10 (API 29), siehe docs/KONZEPT.md
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true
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

// Hinweis: Die Dateinamen gelten für Java 21 (wie in der CI).
// Robolectric lädt seine Android-Laufzeit sonst während der Tests selbst
// aus Maven Central (ohne Wiederholung; in der CI scheiterte das). So
// lädt Gradle sie wie jede Abhängigkeit, und Robolectric läuft offline.
// Je Version eine eigene Konfiguration: In einer gemeinsamen würde Gradle
// den Versionskonflikt auflösen und nur die neueste behalten.
val robolectricRuntimeVersions = listOf(
    // Android 14 (SDK 34, wie in WidgetRenderTest)
    "14-robolectric-10818077-i7",
    // Android 15 (braucht Robolectric 4.14.1 zusätzlich)
    "15-robolectric-12650502-i7",
)
val robolectricRuntimes = robolectricRuntimeVersions.map { version ->
    configurations.create("robolectricRuntime${version.substringBefore('-')}") {
        isTransitive = false
    }.also { config ->
        dependencies.add(config.name, "org.robolectric:android-all-instrumented:$version")
    }
}
val robolectricJars = layout.buildDirectory.dir("robolectric-jars")
val copyRobolectricRuntime by tasks.registering(Sync::class) {
    from(robolectricRuntimes)
    into(robolectricJars)
    doLast {
        val dir = robolectricJars.get().asFile
        println("Robolectric-Laufzeiten in $dir: " + (dir.list()?.sorted() ?: emptyList<String>()))
    }
}
tasks.withType<Test>().configureEach {
    dependsOn(copyRobolectricRuntime)
    systemProperty("robolectric.offline", "true")
    systemProperty("robolectric.dependency.dir", robolectricJars.get().asFile.absolutePath)
    // Vollständige Fehlermeldungen im CI-Log.
    testLogging {
        exceptionFormat = org.gradle.api.tasks.testing.logging.TestExceptionFormat.FULL
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Nur für die JUnit-Tests der Widget-Logik (org.json ist auf dem
    // Gerät eingebaut, auf der JVM aber nur ein Stub).
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20240303")
    // Zeichnet die echten Widget-Layouts ohne Gerät (Bilder für die Doku).
    testImplementation("org.robolectric:robolectric:4.14.1")
}
