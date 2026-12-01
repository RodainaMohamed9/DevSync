import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('desktop navigation requires sufficient width and height', () {
    expect(ResponsiveLayout.useRail(const Size(320, 640)), isFalse);
    expect(ResponsiveLayout.useRail(const Size(768, 1024)), isFalse);
    expect(ResponsiveLayout.useRail(const Size(900, 400)), isFalse);
    expect(ResponsiveLayout.useRail(const Size(1024, 768)), isTrue);
    expect(ResponsiveLayout.useExpandedRail(const Size(1440, 900)), isTrue);
  });

  test('legacy dimensions do not scale without limits', () {
    expect(
      ResponsiveLayout.metrics(const Size(1920, 1080)),
      const Size(420, 820),
    );
    expect(
      ResponsiveLayout.metrics(const Size(320, 568)),
      const Size(320, 600),
    );
  });

  testWidgets(
    'responsive frame limits content without changing window metrics',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1440, 900);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const key = ValueKey('content');
      Size? window;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResponsiveFrame(
              child: Builder(
                builder: (context) {
                  window = MediaQuery.sizeOf(context);
                  return const SizedBox.expand(key: key);
                },
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(key)).width, 960);
      expect(window, const Size(1440, 900));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'actions stack on small screens and sit side by side on large screens',
    (tester) async {
      const a = ValueKey('a');
      const b = ValueKey('b');
      Widget app(double width, {double textScale = 1}) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
                child: ResponsiveActions(
                  children: const [
                    SizedBox(key: a, height: 48),
                    SizedBox(key: b, height: 48),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app(280));
      expect(
        tester.getTopLeft(find.byKey(b)).dy,
        greaterThan(tester.getTopLeft(find.byKey(a)).dy),
      );
      await tester.pumpWidget(app(500));
      expect(
        tester.getTopLeft(find.byKey(b)).dy,
        tester.getTopLeft(find.byKey(a)).dy,
      );
      await tester.pumpWidget(app(500, textScale: 2));
      expect(
        tester.getTopLeft(find.byKey(b)).dy,
        greaterThan(tester.getTopLeft(find.byKey(a)).dy),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
