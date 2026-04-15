plugins {
    id("com.android.application")
    id("com.google.gms.google-services") // Firebase ke liye zaroori
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    // ⚠️ Namespace tumhare package name se match hona chahiye
    namespace = "com.example.sampark"
    
    // 🔥 Latest SDK support for your plugins
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Purane phones (Android 5, 6, 7) par naye Java features enable karta hai
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.sampark"
        
        // 🔥 CRITICAL FIX: Zego aur modern plugins ke liye 21 se kam nahi hona chahiye
        minSdk = flutter.minSdkVersion 
        
        // 🔥 Latest Android support
        targetSdk = 36 
        
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Bahut saare plugins (Zego, Firebase, GetX) ke liye zaroori hai
        multiDexEnabled = true
    }

    buildTypes {
        getByName("release") {
            // Abhi debug key hai, baad me release key se replace karna
            signingConfig = signingConfigs.getByName("debug")
            
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // 🔥 Desugaring library for backward compatibility
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    
    // MultiDex support
    implementation("androidx.multidex:multidex:2.0.1")
    
    // Firebase BOM (clash-free versioning)
    implementation(platform("com.google.firebase:firebase-bom:33.1.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-messaging")
}
