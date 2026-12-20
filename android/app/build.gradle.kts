import java.util.Properties
import java.io.FileInputStream
import org.gradle.api.tasks.compile.JavaCompile

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.yoon.flutter_todo_app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    // Read the key.properties file (prefer android/key.properties, fallback to repo root ../key.properties)
    val androidKeyPropertiesFile = rootProject.file("key.properties")
    val rootKeyPropertiesFile = rootProject.file("../key.properties")
    val keyPropertiesFile = if (androidKeyPropertiesFile.exists()) {
        androidKeyPropertiesFile
    } else {
        rootKeyPropertiesFile
    }
    val keyProperties = Properties()
    if (keyPropertiesFile.exists()) {
        keyProperties.load(FileInputStream(keyPropertiesFile))
    }
    // Configure signing configurations
    signingConfigs {
        create("release") {
            keyAlias = keyProperties["keyAlias"] as String?
            keyPassword = keyProperties["keyPassword"] as String?
            val storeFilePath = keyProperties["storeFile"] as String?
            storeFile = if (storeFilePath != null) {
                if (keyPropertiesFile == androidKeyPropertiesFile) {
                    rootProject.file(storeFilePath)
                } else {
                    rootProject.file("../$storeFilePath")
                }
            } else {
                null
            }
            storePassword = keyProperties["storePassword"] as String?
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.yoon.flutter_todo_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Configure build types
            buildTypes {
                release {
                    signingConfig = signingConfigs.getByName("release")
                }
            }
        
            tasks.withType<JavaCompile> {
                options.compilerArgs.add("-Xlint:deprecation")
            }
        
            tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                kotlinOptions {
                    freeCompilerArgs += "-Xlint:deprecation"
                }
            }
        }
flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
