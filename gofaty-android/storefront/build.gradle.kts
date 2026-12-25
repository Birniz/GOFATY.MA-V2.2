plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}

android {
    namespace = "ma.gofaty.store"
    compileSdk = 35
    defaultConfig {
        applicationId = "ma.gofaty.store"
        minSdk = 26
        targetSdk = 35
        versionCode = 220
        versionName = "2.2.0"
        buildConfigField("String", "GOFATY_API_BASE_URL", "\"https://api.gofaty.ma/\"")
    }
    buildTypes {
        getByName("debug") { buildConfigField("String", "GOFATY_API_BASE_URL", "\"http://192.168.0.200:8000/\"") }
        getByName("release") { buildConfigField("String", "GOFATY_API_BASE_URL", "\"https://api.gofaty.ma/\"") }
    }
    buildFeatures { compose = true; buildConfig = true }
    compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17 }
    kotlinOptions { jvmTarget = "17" }
}

dependencies {
    implementation(platform("androidx.compose:compose-bom:2024.12.01"))
    implementation("androidx.activity:activity-compose:1.9.3")
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.7")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.7")
    implementation("com.squareup.retrofit2:retrofit:2.11.0")
    implementation("com.squareup.retrofit2:converter-gson:2.11.0")
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation("io.coil-kt:coil-compose:2.7.0")
    debugImplementation("androidx.compose.ui:ui-tooling")
}
