# FastOrder

Flutter app scaffolded for:
- Android (Play Store)
- iOS (App Store)
- Web

## Run locally

```bash
flutter pub get
flutter run -d chrome
flutter run -d android
```

## Build release artifacts

```bash
# Android App Bundle (for Play Store)
flutter build appbundle --release

# iOS build (macOS + Xcode required)
flutter build ipa --release

# Web build
flutter build web --release
```

## Android release setup (Play Store)

1. Create upload keystore:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Place keystore in `android/app/`.
3. Create `android/key.properties`:
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
4. Use `flutter build appbundle --release`.
5. Upload the generated `.aab` from `build/app/outputs/bundle/release/` to Google Play Console.

## iOS release setup (App Store)

1. Use a macOS machine with Xcode installed.
2. Open `ios/Runner.xcworkspace` in Xcode.
3. Set:
   - Bundle Identifier (unique)
   - Team / Signing
   - App version and build number
4. Build and upload with:
   - Xcode Archive -> Distribute App, or
   - `flutter build ipa --release`
5. Complete metadata/screenshots in App Store Connect and submit for review.

## Web deploy

After `flutter build web --release`, deploy contents of `build/web/` to:
- Firebase Hosting
- Netlify
- Vercel
- Any static host

## Important app metadata to update

- `pubspec.yaml`: app name, description, version
- `android/app/build.gradle.kts`: application ID and min/target SDK
- `ios/Runner/Info.plist`: display name, permissions descriptions

## Notes

- Current package/org used while creating this project: `com.fluteree`.
- Before publishing, replace placeholder app name, icon, splash, and package IDs with your final branding.
