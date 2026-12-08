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

## Supabase

1. Create a project at [supabase.com](https://supabase.com).
2. Copy `app_apk_starter/env.json.example` → `app_apk_starter/env.json` and paste **Project URL** and **anon public** key from **Project Settings → API**.
3. In the [SQL Editor](https://supabase.com/dashboard/project/_/sql), run migrations in order:
   - `supabase/migrations/001_health_check.sql` (optional probe table)
   - `supabase/migrations/002_fast_order_schema.sql` (**required** — menu, orders, bills)
4. Run from `app_apk_starter` (VS Code launch configs pass `--dart-define-from-file=env.json`).

On first launch with an empty menu table, the app **seeds ~209 menu items** from the embedded catalog into Supabase.

### Architecture (clean)

| Layer | Location |
|-------|----------|
| Domain repositories | `lib/features/*/domain/repositories/` |
| Supabase data + mappers | `lib/features/*/data/` |
| Presentation controllers | `lib/features/*/presentation/state/` |
| DI | `lib/core/di/app_dependencies.dart` |

Menu, orders, and bills sync via **Supabase Realtime**. Owner menu edits persist to `menu_items` + `price_options`.

Alternatively:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

Or copy `.env.example` → `.env`, add `- .env` under `flutter.assets` in `pubspec.yaml`, and use `flutter_dotenv` (no `env.json` needed).

On the welcome screen, tap the Supabase status chip for the full message.

## Payments (Razorpay + fake dev mode)

This app supports two payment modes via `env.json`:

- `PAYMENT_MODE=fake` (default): no real payment, instantly returns “success” for development/demo.
- `PAYMENT_MODE=razorpay`: opens Razorpay Checkout on Android/iOS using your **test** key.

### Setup

1. Copy `app_apk_starter/env.json.example` → `app_apk_starter/env.json`
2. Set:
   - `PAYMENT_MODE`: `fake` or `razorpay`
   - `RAZORPAY_KEY_ID`: your Razorpay **Key ID** (use `rzp_test_...` for dev)
   - Optional: `PAYMENT_MERCHANT_NAME`, `PAYMENT_SUPPORT_EMAIL`, `PAYMENT_SUPPORT_PHONE`

### Notes

- Razorpay Checkout is mobile-only here; **web runs in fake mode** automatically.
- This integration is **client-side Checkout** for dev/demo; production should use a server to create Razorpay Orders and verify signatures before marking bills paid.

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
