# Local release checklist

1. Back up working tree including untracked files. Extract release overlay into repository root.
2. From devsync_backend run `node --check routes/growth_routes.js`, `node --check services/growth_service.js`, `node --test tests/growth_graph.test.js`.
3. From devsync_app run `dart format lib test`, `flutter analyze --no-fatal-infos`, `flutter test`.
4. Review `git status --short` and `git diff --check`. Stage only intended source, rules, tests, launcher resources and docs; exclude secrets and unrelated generated files.
5. Deploy backend to Vercel, verify Ready; publish reviewed Firestore rules. Run authenticated end-to-end checks in FINAL_RELEASE.md.
6. Run `flutter build apk --release --dart-define=BACKEND_URL=https://devsync-backend-eight.vercel.app` after validation. APK is under build/app/outputs/flutter-apk/app-release.apk.
