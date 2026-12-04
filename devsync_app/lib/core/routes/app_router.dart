import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/owned_repositories_service.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/growth/growth_screen.dart';
import '../../features/growth/legacy_growth_screen.dart';
import '../../features/growth/presentation/screens/blueprint_screen.dart';
import '../../features/growth/presentation/screens/learning_setup_screen.dart';
import '../../features/growth/presentation/screens/roadmap_screen.dart';
import '../../features/notifications/data/inbox_repository.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/screens/github_repositories_screen.dart';
import '../../features/projects/data/models/project_model.dart';
import '../../features/projects/presentation/screens/create_project_screen.dart';
import '../../features/projects/presentation/screens/my_projects_screen.dart';
import '../../features/projects/presentation/screens/project_details_screen.dart';
import '../../features/recommendations/recommendations_screen.dart';
import '../../features/requests/data/models/request_model.dart';
import '../../features/requests/presention/screens/collaboration_detail_screen.dart';
import '../../features/requests/presention/screens/requests_screen.dart';
import '../../features/saved/cubit/saved_projects_cubit.dart';
import '../../features/saved/saved_screen.dart';
import '../../features/workspace/data/workspace_repository.dart';
import '../../features/workspace/presentation/my_tasks_screen.dart';
import '../../features/workspace/presentation/plan_editor.dart';
import '../../features/workspace/presentation/project_workspace_screen.dart';
import '../../features/chat/presentation/ui/chat_screen.dart';

import 'app_routes.dart';

abstract final class AppRouter {
  static bool isValidProjectId(String value) =>
      value.trim().isNotEmpty &&
      value.length <= 200 &&
      value != '.' &&
      value != '..' &&
      !RegExp(r'[/\x00-\x1F\x7F]').hasMatch(value);
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final a = settings.arguments;

    switch (settings.name) {
      case AppRoutes.signUp:
        return _page<void>(
          settings,
          () => const SignUpScreen(),
          authenticated: false,
        );

      case AppRoutes.resetPassword:
        return _page<void>(
          settings,
          () => const ForgotPasswordScreen(),
          authenticated: false,
        );

      case AppRoutes.projects:
        return _page<void>(settings, () => const MyProjectsScreen());

      case AppRoutes.createProject:
        return _page<bool>(settings, () => const CreateProjectScreen());

      case AppRoutes.editProject:
        return _page<bool>(
          settings,
          a is ProjectModel ? () => CreateProjectScreen(project: a) : null,
        );

      case AppRoutes.projectDetails:
        return _page<void>(
          settings,
          a is DetailsArgs
              ? () => BlocProvider.value(
                  value: a.saved,
                  child: ProjectDetailsScreen(
                    project: a.project,
                    recommendation: a.recommendation,
                  ),
                )
              : null,
        );

      case AppRoutes.growth:
        return _page<void>(
          settings,
          a is GrowthArgs
              ? () => GrowthScreen(
                  skills: a.skills,
                  focusSkills: a.focusSkills,
                  onHome: a.onHome,
                )
              : null,
        );

      case AppRoutes.legacyGrowth:
        return _page<void>(
          settings,
          a is GrowthArgs
              ? () => LegacyGrowthScreen(skills: a.skills, onHome: a.onHome)
              : null,
        );

      case AppRoutes.learningSetup:
        return _page<bool>(
          settings,
          a is LearningArgs
              ? () => LearningSetupScreen(
                  previous: a.previous,
                  focusSkills: a.focusSkills,
                )
              : null,
        );

      case AppRoutes.blueprint:
        return _page<bool>(
          settings,
          a is BlueprintArgs
              ? () => BlueprintScreen(
                  repositoryName: a.repository,
                  returnOnSave: a.returnOnSave,
                )
              : null,
        );

      case AppRoutes.roadmap:
        return _page<void>(
          settings,
          a is RoadmapArgs
              ? () => RoadmapScreen(
                  plan: a.plan,
                  repository: a.repository,
                  onHome: a.onHome,
                )
              : null,
        );

      case AppRoutes.repositories:
        return _page<void>(
          settings,
          a is RepositoryArgs
              ? () => GithubRepositoriesScreen(
                  username: a.username,
                  publicOnly: a.publicOnly,
                )
              : null,
        );

      case AppRoutes.repositoryPicker:
        return _page<OwnedRepository>(
          settings,
          a is RepositoryArgs
              ? () =>
                    GithubRepositoriesScreen(username: a.username, picker: true)
              : null,
        );

      case AppRoutes.collaboration:
        return _page<void>(
          settings,
          a is CollaborationRequest
              ? () => CollaborationDetailScreen(request: a)
              : null,
        );

      case AppRoutes.workspace:
        return _page<void>(
          settings,
          a is String && isValidProjectId(a)
              ? () => ProjectWorkspaceScreen(projectId: a)
              : null,
        );

      case AppRoutes.chat:
        return _page<void>(
          settings,
          a is String && isValidProjectId(a)
              ? () => ChatScreen(projectId: a)
              : null,
        );

      case AppRoutes.planEditor:
        return _page<List<TaskData>>(
          settings,
          a is PlanArgs
              ? () => PlanEditor(
                  tasks: a.tasks,
                  members: a.members,
                  project: a.project,
                )
              : null,
        );

      case AppRoutes.myTasks:
        return _page<void>(settings, () => const MyTasksScreen());

      case AppRoutes.notifications:
        return _page<bool>(
          settings,
          a is InboxRepository
              ? () => NotificationsScreen(repository: a)
              : null,
        );

      case AppRoutes.saved:
        return _page<void>(
          settings,
          a is SavedProjectsCubit
              ? () => BlocProvider.value(value: a, child: const SavedScreen())
              : null,
        );

      case AppRoutes.recommendations:
        return _page<void>(
          settings,
          a is SavedProjectsCubit
              ? () => BlocProvider.value(
                  value: a,
                  child: const RecommendationsScreen(),
                )
              : null,
        );

      case AppRoutes.requests:
        return _page<void>(settings, () => const RequestsScreen());

      default:
        return null;
    }
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) =>
      MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const _RouteUnavailable(message: 'Page not found.'),
      );

  static Route<T> _page<T>(
    RouteSettings settings,
    Widget Function()? create, {
    bool authenticated = true,
  }) {
    return MaterialPageRoute<T>(
      settings: settings,
      builder: (_) {
        if (create == null) {
          return const _RouteUnavailable(
            message: 'This page needs more information. Open it from the app.',
          );
        }

        if (!authenticated) {
          return ResponsiveFrame(
            maxWidth: ResponsiveLayout.authMaxWidth,
            child: create(),
          );
        }

        final user = FirebaseAuth.instance.currentUser;

        if (user == null || !user.emailVerified) {
          return const _RouteUnavailable(
            message: 'Sign in with a verified account first.',
          );
        }

        return _SessionPage(uid: user.uid, create: create);
      },
    );
  }
}

class _SessionPage extends StatefulWidget {
  const _SessionPage({required this.uid, required this.create});

  final String uid;
  final Widget Function() create;

  @override
  State<_SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<_SessionPage> {
  late final Stream<User?> _session = FirebaseAuth.instance.userChanges();

  late final String _expectedUid = widget.uid;
  late final Widget _content = widget.create();

  bool _ended = false;

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: _session,
    initialData: FirebaseAuth.instance.currentUser,
    builder: (context, snapshot) {
      final user = snapshot.data;
      final current = FirebaseAuth.instance.currentUser;

      if (snapshot.hasError ||
          user?.uid != _expectedUid ||
          user?.emailVerified != true ||
          current?.uid != _expectedUid ||
          current?.emailVerified != true ||
          widget.uid != _expectedUid) {
        _ended = true;
      }

      if (_ended) {
        return const _RouteUnavailable(
          message: 'Your session changed. Return to the main screen.',
        );
      }

      return ResponsiveFrame(child: _content);
    },
  );
}

class _RouteUnavailable extends StatelessWidget {
  const _RouteUnavailable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline, size: 36),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              if (Navigator.of(context).canPop())
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Back to main screen'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
