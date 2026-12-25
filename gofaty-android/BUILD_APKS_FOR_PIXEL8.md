# Build Gofaty APKs for Google Pixel 8

This source package does not contain precompiled APKs. Use Android Studio or the included GitHub Actions workflow to compile them.

## Option A — Android Studio (Mac)
1. Install the current stable Android Studio.
2. Extract this package and open the `gofaty-android` folder (the folder containing `settings.gradle.kts`).
3. Accept the Gradle and Android SDK prompts. Install Android SDK Platform 35 and Build Tools 35.0.0 if prompted.
4. Wait for Gradle sync to finish.
5. In the Android Studio terminal, run:
   `gradle :storefront:assembleDebug :adminpanel:assembleDebug`
6. APK outputs:
   - `storefront/build/outputs/apk/debug/storefront-debug.apk`
   - `adminpanel/build/outputs/apk/debug/adminpanel-debug.apk`

## Option B — GitHub Actions
1. Create a private GitHub repository and upload the contents of this `gofaty-android` folder to its root.
2. Open Actions → Build Gofaty Android APKs → Run workflow.
3. When the workflow succeeds, download the `gofaty-phase69-debug-apks` artifact.

## Install on Pixel 8
1. Transfer `storefront-debug.apk` to the Pixel 8.
2. Open it and allow installation from that source when Android prompts you.
3. Install the storefront app. Install `adminpanel-debug.apk` separately only for administrator testing.

## Important preview limitation
The app's configured API base URL is `https://api.gofaty.ma/`. That production API has not been deployed because the domain and VPS have not been purchased. Therefore the APK can be installed, but live catalogue, login, orders and admin operations will not work against a cloud backend yet. Do not use it for real customer orders. A local/demo experience must be explicitly implemented and tested separately.
