
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/owned_repositories_service.dart';
import '../../features/growth/data/roadmap_repository.dart';
import '../../features/growth/models/growth_plan.dart';
import '../../features/growth/models/skill_graph.dart';
import '../../features/notifications/data/inbox_repository.dart';
import '../../features/projects/data/models/discovery_project.dart';
import '../../features/projects/data/models/project_model.dart';
import '../../features/recommendations/models/recommendation_model.dart';
import '../../features/requests/data/models/request_model.dart';
import '../../features/saved/cubit/saved_projects_cubit.dart';
import '../../features/workspace/data/workspace_repository.dart';

typedef GrowthArgs = ({
List<String> skills,
List<String> focusSkills,
VoidCallback? onHome,
});

typedef LearningArgs = ({
SavedSkillGraph? previous,
List<String> focusSkills,
});

typedef BlueprintArgs = ({
String repository,
bool returnOnSave,
});

typedef RoadmapArgs = ({
GrowthPlan plan,
RoadmapRepository repository,
VoidCallback? onHome,
});

typedef RepositoryArgs = ({
String username,
bool picker,
bool publicOnly,
});

typedef PlanArgs = ({
List<TaskData> tasks,
List<TaskData> members,
TaskData? project,
});

typedef DetailsArgs = ({
DiscoveryProject project,
Recommendation? recommendation,
SavedProjectsCubit saved,
});

abstract final class AppRoutes {
  static const signUp = '/auth/sign-up';
  static const resetPassword = '/auth/reset-password';
  static const projects = '/projects/mine';
  static const createProject = '/projects/create';
  static const editProject = '/projects/edit';
  static const projectDetails = '/projects/details';
  static const growth = '/growth';
  static const learningSetup = '/growth/setup';
  static const blueprint = '/growth/blueprint';
  static const legacyGrowth = '/growth/legacy';
  static const roadmap = '/growth/legacy/roadmap';
  static const repositories = '/github/repositories';
  static const repositoryPicker = '/github/picker';
  static const collaboration = '/collaboration';
  static const workspace = '/workspace';
  static const chat = '/workspace/chat';
  static const planEditor = '/workspace/plan';
  static const myTasks = '/workspace/my-tasks';
  static const notifications = '/notifications';
  static const saved = '/saved';
  static const recommendations = '/recommendations';
  static const requests = '/requests';

  static Future<void> openSignUp(BuildContext c) =>
      Navigator.of(c).pushNamed<void>(signUp);

  static Future<void> openResetPassword(BuildContext c) =>
      Navigator.of(c).pushNamed<void>(resetPassword);

  static Future<void> openMyProjects(BuildContext c) =>
      Navigator.of(c).pushNamed<void>(projects);

  static Future<bool?> openProjectForm(
      BuildContext c, {
        ProjectModel? project,
      }) =>
      Navigator.of(c).pushNamed<bool>(
        project == null ? createProject : editProject,
        arguments: project,
      );

  static Future<void> openProjectDetails(
      BuildContext c,
      DiscoveryProject project, {
        Recommendation? recommendation,
      }) =>
      Navigator.of(c).pushNamed<void>(
        projectDetails,
        arguments: (
        project: project,
        recommendation: recommendation,
        saved: c.read<SavedProjectsCubit>(),
        ),
      );

  static GrowthArgs _growthArgs(
      List<String> skills,
      List<String> focusSkills,
      VoidCallback? onHome,
      ) =>
      (
      skills: List<String>.unmodifiable(skills),
      focusSkills: List<String>.unmodifiable(focusSkills),
      onHome: onHome,
      );

  static Future<void> openGrowth(
      BuildContext c, {
        required List<String> skills,
        List<String> focusSkills = const [],
        VoidCallback? onHome,
      }) =>
      Navigator.of(c).pushNamed<void>(
        growth,
        arguments: _growthArgs(skills, focusSkills, onHome),
      );

  static Future<void> replaceWithGrowth(
      BuildContext c, {
        required List<String> skills,
      }) =>
      Navigator.of(c).pushReplacementNamed<void, bool>(
        growth,
        arguments: _growthArgs(skills, const [], null),
      );

  static Future<void> openLegacyGrowth(
      BuildContext c, {
        required List<String> skills,
        VoidCallback? onHome,
      }) =>
      Navigator.of(c).pushNamed<void>(
        legacyGrowth,
        arguments: _growthArgs(skills, const [], onHome),
      );

  static Future<bool?> openLearningSetup(
      BuildContext c, {
        SavedSkillGraph? previous,
        List<String> focusSkills = const [],
      }) =>
      Navigator.of(c).pushNamed<bool>(
        learningSetup,
        arguments: (
        previous: previous,
        focusSkills: List<String>.unmodifiable(focusSkills),
        ),
      );

  static Future<bool?> openBlueprint(
      BuildContext c,
      String repository, {
        bool returnOnSave = false,
      }) =>
      Navigator.of(c).pushNamed<bool>(
        blueprint,
        arguments: (
        repository: repository,
        returnOnSave: returnOnSave,
        ),
      );

  static Future<void> openRoadmap(
      BuildContext c, {
        required GrowthPlan plan,
        required RoadmapRepository repository,
        VoidCallback? onHome,
      }) =>
      Navigator.of(c).pushNamed<void>(
        roadmap,
        arguments: (
        plan: plan,
        repository: repository,
        onHome: onHome,
        ),
      );

  static Future<void> openRepositories(
      BuildContext c,
      String username, {
        bool publicOnly = false,
      }) =>
      Navigator.of(c).pushNamed<void>(
        repositories,
        arguments: (
        username: username,
        picker: false,
        publicOnly: publicOnly,
        ),
      );

  static Future<OwnedRepository?> pickRepository(
      BuildContext c,
      String username,
      ) =>
      Navigator.of(c).pushNamed<OwnedRepository>(
        repositoryPicker,
        arguments: (
        username: username,
        picker: true,
        publicOnly: false,
        ),
      );

  static Future<void> openCollaboration(
      BuildContext c,
      CollaborationRequest request,
      ) =>
      Navigator.of(c).pushNamed<void>(
        collaboration,
        arguments: request,
      );

  static Future<void> openWorkspace(
      BuildContext c,
      String projectId,
      ) =>
      Navigator.of(c).pushNamed<void>(
        workspace,
        arguments: projectId,
      );

  static Future<void> openChat(
      BuildContext c,
      String projectId,
      ) =>
      Navigator.of(c).pushNamed<void>(
        chat,
        arguments: projectId,
      );

  static Future<List<TaskData>?> openPlanEditor(
      BuildContext c, {
        required List<TaskData> tasks,
        required List<TaskData> members,
        TaskData? project,
      }) =>
      Navigator.of(c).pushNamed<List<TaskData>>(
        planEditor,
        arguments: (
        tasks: tasks,
        members: members,
        project: project,
        ),
      );

  static Future<void> openMyTasks(BuildContext c) =>
      Navigator.of(c).pushNamed<void>(myTasks);

  static Future<bool?> openNotifications(
      BuildContext c,
      InboxRepository repository,
      ) =>
      Navigator.of(c).pushNamed<bool>(
        notifications,
        arguments: repository,
      );

  static Future<void> openSaved(BuildContext c) =>
      Navigator.of(c).pushNamed<void>(
        saved,
        arguments: c.read<SavedProjectsCubit>(),
      );

  static Future<void> openRecommendations(BuildContext c) =>
      Navigator.of(c).pushNamed<void>(
        recommendations,
        arguments: c.read<SavedProjectsCubit>(),
      );

  static Future<void> openRequests(BuildContext c) =>
      Navigator.of(c).pushNamed<void>(requests);
}
