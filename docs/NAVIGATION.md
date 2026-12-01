# Navigation and authentication layout

DevSync uses centralized Flutter named routes in `lib/core/routes/app_routes.dart` and `lib/core/routes/app_router.dart`. Screen callers use typed helpers instead of constructing `MaterialPageRoute` locally. The route factory checks arguments, creates the correct result type and hides a protected page if the Firebase session changes. Firestore rules and server authorization remain the security boundary.

```dart
await AppRoutes.openProjectForm(context);
await AppRoutes.openWorkspace(context, projectId);
final repository = await AppRoutes.pickRepository(context, username);
```

The root splash/onboarding/AuthGate flow and IndexedStack tabs are intentionally preserved; their lifecycle and intro motion are unchanged. Login, profile completion and verification use their own screen content; signup and reset password have a simple back-only header. Signed-in screens retain the existing DevSync brand header. Dialogs and returning typed results still use `Navigator.pop`.

This is named routing, not a migration to GoRouter/ShellRoute. Arguments are in-memory objects, not serializable URL state. The app starts through its normal auth gate; direct web deep links and restoration of argument-dependent pages after a full browser reload are not implemented. Existing backend, API contracts and rules are unchanged.

## Validation on Flutter SDK

Run `dart format lib test`, `dart fix --apply --code=curly_braces_in_flow_control_structures`, `flutter analyze --no-fatal-infos`, and `flutter test`. Verify sign-up, reset password, verification, profile completion, logout, main tabs, notification inbox return, project create/edit, saved project details, GitHub picker, learning preview, and workspace plan editor. Test switching between accounts while a protected route is open. The added tests check named route registration, return types, missing args, navigation helper and auth back bar. They do not cover live Firebase session changes.
