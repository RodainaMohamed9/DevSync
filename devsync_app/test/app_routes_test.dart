import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/routes/app_router.dart';
import 'package:devsync/core/services/owned_repositories_service.dart';
import 'package:devsync/features/workspace/data/workspace_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('registered routes preserve names and result types', () {
    final names = <String>[
      AppRoutes.signUp,
      AppRoutes.resetPassword,
      AppRoutes.projects,
      AppRoutes.createProject,
      AppRoutes.editProject,
      AppRoutes.projectDetails,
      AppRoutes.growth,
      AppRoutes.learningSetup,
      AppRoutes.blueprint,
      AppRoutes.legacyGrowth,
      AppRoutes.roadmap,
      AppRoutes.repositories,
      AppRoutes.repositoryPicker,
      AppRoutes.collaboration,
      AppRoutes.workspace,
      AppRoutes.planEditor,
      AppRoutes.myTasks,
      AppRoutes.notifications,
      AppRoutes.saved,
      AppRoutes.recommendations,
      AppRoutes.requests,
    ];
    expect(names.toSet().length, names.length);
    for (final name in names) {
      expect(
        AppRouter.onGenerateRoute(RouteSettings(name: name))?.settings.name,
        name,
      );
    }
    expect(
      AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.createProject),
      ),
      isA<MaterialPageRoute<bool>>(),
    );
    expect(
      AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.notifications),
      ),
      isA<MaterialPageRoute<bool>>(),
    );
    expect(
      AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.repositoryPicker),
      ),
      isA<MaterialPageRoute<OwnedRepository>>(),
    );
    expect(
      AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.planEditor),
      ),
      isA<MaterialPageRoute<List<TaskData>>>(),
    );
    expect(
      AppRouter.onGenerateRoute(const RouteSettings(name: '/unknown')),
      isNull,
    );
  });

  testWidgets(
    'missing route arguments are handled without constructing a protected screen',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed<void>(AppRoutes.workspace),
                child: const Text('Open workspace'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open workspace'));
      await tester.pumpAndSettle();
      expect(
        find.text('This page needs more information. Open it from the app.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Back to main screen'));
      await tester.pumpAndSettle();
      expect(find.text('Open workspace'), findsOneWidget);
    },
  );

  testWidgets(
    'project creation helper uses its named route and returns the result',
    (tester) async {
      bool? result;
      String? opened;
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) {
            opened = settings.name;
            return MaterialPageRoute<bool>(
              settings: settings,
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Save'),
                ),
              ),
            );
          },
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await AppRoutes.openProjectForm(context);
                },
                child: const Text('Create'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(opened, AppRoutes.createProject);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    },
  );
}
