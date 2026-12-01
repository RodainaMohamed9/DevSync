import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('main header has a single brand and no Home title', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: DevSyncAppBar(automaticallyImplyLeading: false)),
      ),
    );
    expect(find.text('DevSync'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('nested header preserves title, actions and back navigation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: DevSyncAppBar(
                      title: const Text('Project workspace'),
                      actions: [
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Refresh',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              child: const Text('Open workspace'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open workspace'));
    await tester.pumpAndSettle();
    expect(find.text('DevSync'), findsOneWidget);
    expect(find.text('Project workspace'), findsOneWidget);
    expect(find.byTooltip('Refresh'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Open workspace'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
