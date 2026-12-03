import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/project_model.dart';
import '../cubit/projects_cubit.dart';
import '../cubit/projects_state.dart';
import '../widgets/project_card.dart';

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectsCubit()..loadMyProjects(),
      child: const _MyProjectsBody(),
    );
  }
}

class _MyProjectsBody extends StatelessWidget {
  const _MyProjectsBody();

  bool _isOperating(ProjectsStates state) {
    if (state is ProjectsSuccessState) {
      return state.isOperating;
    }

    if (state is ProjectsEmptyState) {
      return state.isOperating;
    }

    return false;
  }

  ProjectOperationStatus _operationStatus(ProjectsStates state) {
    if (state is ProjectsSuccessState) {
      return state.operationStatus;
    }

    if (state is ProjectsEmptyState) {
      return state.operationStatus;
    }

    return ProjectOperationStatus.idle;
  }

  String? _operationMessage(ProjectsStates state) {
    if (state is ProjectsSuccessState) {
      return state.operationMessage;
    }

    if (state is ProjectsEmptyState) {
      return state.operationMessage;
    }

    return null;
  }

  Future<void> _openForm(BuildContext context, {ProjectModel? project}) async {
    final saved = await AppRoutes.openProjectForm(context, project: project);

    if (!context.mounted || saved != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          project == null
              ? 'Project published successfully.'
              : 'Project updated successfully.',
        ),
      ),
    );
  }

  Future<void> _changeStatus(BuildContext context, ProjectModel project) async {
    final isOpen = project.status == 'open';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isOpen ? 'Close project?' : 'Reopen project?'),
        content: Text(
          isOpen
              ? 'This project will stop accepting '
                    'new collaboration requests.'
              : 'This project will become available '
                    'for collaboration again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isOpen ? 'Close' : 'Reopen'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final cubit = context.read<ProjectsCubit>();

    if (_isOperating(cubit.state)) return;

    if (isOpen) {
      await cubit.closeProject(project.projectId);
    } else {
      await cubit.reopenProject(project.projectId);
    }
  }

  Future<void> _deleteProject(
    BuildContext context,
    ProjectModel project,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Permanently delete project?'),
        content: Text(
          'Delete "${project.title}" and its workspace, tasks, collaboration requests, saved entries and related notifications? This cannot be undone. The GitHub repository will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete permanently'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final cubit = context.read<ProjectsCubit>();
    if (_isOperating(cubit.state)) return;
    await cubit.deleteProject(project.projectId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocConsumer<ProjectsCubit, ProjectsStates>(
      listenWhen: (previous, current) =>
          _operationStatus(previous) != _operationStatus(current),
      listener: (context, state) {
        final status = _operationStatus(state);

        if (status == ProjectOperationStatus.success ||
            status == ProjectOperationStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _operationMessage(state) ?? 'Project operation completed.',
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final busy = _isOperating(state);

        return Scaffold(
          backgroundColor: colors.background,
          appBar: DevSyncAppBar(
            title: const Text('My Projects'),
            actions: [
              IconButton(
                tooltip: 'Refresh projects',
                onPressed: busy
                    ? null
                    : context.read<ProjectsCubit>().loadMyProjects,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: busy ? null : () => _openForm(context),
            icon: const Icon(Icons.add),
            label: const Text('New Project'),
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ProjectsStates state) {
    if (state is ProjectsInitialState || state is ProjectsLoadingState) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is ProjectsErrorState) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text(state.errorMessage, textAlign: TextAlign.center),
              TextButton(
                onPressed: context.read<ProjectsCubit>().retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is ProjectsEmptyState) {
      return _buildEmptyState(context);
    }

    if (state is ProjectsSuccessState) {
      return Column(
        children: [
          if (state.isOperating) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: state.projects.length,
              itemBuilder: (context, index) {
                final project = state.projects[index];

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: ProjectCard(
                      key: ValueKey(project.projectId),
                      project: project,
                      busy: state.isOperating,
                      onEdit: () => _openForm(context, project: project),
                      onChangeStatus: () => _changeStatus(context, project),
                      onDelete: () => _deleteProject(context, project),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.folder_open_outlined, size: 64),
            const SizedBox(height: 16),
            const Text(
              'No projects yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Publish your first project and '
              'find developers to collaborate with.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Create Project'),
            ),
          ],
        ),
      ),
    );
  }
}
