# Installation and deployment

[Documentation index](INDEX.md) · Source baseline: `799cd7f`

## Prerequisites
Flutter 3.50.1 / Dart 3.14.0 were used in recorded tests; pubspec requires Dart ^3.13.4. Node 24.x, npm, Android SDK and a Firebase project configured for target platforms. GitHub access required for the repository.

## Backend locally
```powershell
cd D:\DevSync\devsync_backend
npm ci
Copy-Item .env.example .env  # only if .env does not exist
node server.js
```
Configure `.env` first: `GEMINI_API_KEY`, optional `GITHUB_TOKEN`, `PORT` (3000). Use private `service-account.json` locally or `FIREBASE_SERVICE_ACCOUNT_JSON` in the hosting environment. Never overwrite a configured .env with an empty example. Backend Firebase project configuration must match the client.

## Firebase
Enable the required authentication providers and configure authorized web domains, Android app ID and signing fingerprints as needed. Use the correct platform Firebase configuration files; do not replace a working configuration blindly. Deploy the checked-in rules and indexes through the correct Firebase project. With Firebase CLI installed/authenticated, from `devsync_app`:
```powershell
firebase deploy --only firestore:rules,firestore:indexes --project <your-firebase-project-id>
```
Verify the selected project first. Push requires platform-specific Firebase Messaging configuration and permissions. iOS/APNs and web push are not certified by the recorded Android smoke test.

## Vercel
Set repository root `devsync_backend`, use Node 24.x and server-side environment variables. Verify the deployment commit and Ready status, then call `/health`. The checked-in backend uses `app.listen`; use the existing working hosting configuration. Git push alone does not deploy Firestore rules.

## Flutter
```powershell
cd D:\DevSync\devsync_app
flutter pub get
flutter devices
flutter run -d chrome --web-port=8080
# Android (use actual device ID)
flutter run -d <device-id>
```
Default backend: `https://devsync-backend-eight.vercel.app`. For local Android emulator testing, override `--dart-define=BACKEND_URL=http://10.0.2.2:3000` if debug network configuration permits cleartext. For Chrome use localhost; for physical devices use a reachable server. Prefer HTTPS for production.

## Release candidate
```powershell
flutter analyze --no-fatal-infos
flutter test --coverage
flutter build apk --release --dart-define=BACKEND_URL=https://devsync-backend-eight.vercel.app
```
Output `build/app/outputs/flutter-apk/app-release.apk`. Review signing configuration before distributing; a release-mode build does not prove production signing. Install on a physical phone, use mobile data with development PC off, and record smoke tests. Publish a tag/release only after acceptance gates are met.

Sources: `devsync_app/pubspec.yaml`, `firebase.json`, `lib/core/config/backend_config.dart`, `devsync_backend/.env.example`, `server.js`.
