import 'package:devsync/features/onboarding/onboarding_screen.dart';
import 'package:devsync/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const destination = Scaffold(body: Center(child: Text('Auth destination')));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('first launch shows onboarding and skip persists completion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen(next: destination)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Find your people.'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Auth destination'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        OnboardingScreen.preferenceKey,
      ),
      isTrue,
    );
  });
  testWidgets('returning launch bypasses onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({
      OnboardingScreen.preferenceKey: true,
    });
    await tester.pumpWidget(
      const MaterialApp(home: SplashScreen(next: destination)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Auth destination'), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });
  testWidgets('continue reaches final page and Get started completes flow', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: OnboardingScreen(next: destination)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Build something real.'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Grow with purpose.'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Auth destination'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        OnboardingScreen.preferenceKey,
      ),
      isTrue,
    );
  });
}
