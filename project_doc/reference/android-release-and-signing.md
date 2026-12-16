# Android Build, Signing & Play Store Release Reference

- **Verified Local Android Toolchain:**
  - Flutter `3.29.1` (`channel stable`), Dart `3.7.0`
  - Java `21.0.1` LTS, `keytool`
  - `compileSdk 36`, `targetSdk 36`, `minSdk 24`, `ndkVersion 27.0.12077973`

## Official Sources
- Flutter Android Build & Release: https://docs.flutter.dev/deployment/android
- Android App Signing & Play App Signing: https://developer.android.com/studio/publish/app-signing | https://support.google.com/googleplay/android-developer/answer/9842756
- Android App Bundles (AAB): https://developer.android.com/guide/app-bundle
- Android R8 Code Shrinking & ProGuard: https://developer.android.com/build/shrink-code

## Project Configuration Notes
- **Android Signing:** [android/app/build.gradle.kts](../../android/app/build.gradle.kts) reads `android/key.properties` and verifies `upload-keystore.jks` via `hasReleaseKeystore` (falling back to debug signing when absent; both files are ignored by [android/.gitignore](../../android/.gitignore)).
- **Android R8 Keep Rules:** [android/app/proguard-rules.pro](../../android/app/proguard-rules.pro) retains Flutter engine, `androidx.security.crypto.**`, `net.nfet.flutter.printing.**`, and suppresses `com.google.android.play.core.**` split-install warnings.
- **Intents & Queries:** [AndroidManifest.xml](../../android/app/src/main/AndroidManifest.xml) declares `INTERNET` plus `<queries>` for `upi`, `http`/`https`, `tel`, `SEND`, `com.whatsapp`, and `com.whatsapp.w4b`.
