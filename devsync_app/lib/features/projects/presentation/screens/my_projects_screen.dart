
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';

import '../../data/models/project_model.dart';

import '../cubit/projects_cubit.dart';
import '../cubit/projects_state.dart';
import '../widgets/project_card.dart';

import 'create_project_screen.dart';

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProjectsCubit()..loadMyProjects(),
      child: const _MyProjectsBody(),
    );
  }
}

class _MyProjectsBody extends StatelessWidget {
  const _MyProjectsBody();

  Future<void> _openForm(
    BuildContext context, {
    ProjectModel? project,
  }) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateProjectScreen(
          project: project,
        ),
      ),
    );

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

  Future<void> _changeStatus(
    BuildContext context,
    ProjectModel project,
  ) async {
    final isOpen = project.status == 'open';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isOpen
              ? 'Close project?'
              : 'Reopen project?',
        ),
        content: Text(
          isOpen
              ? 'This project will stop accepting '
                  'new collaboration requests.'
              : 'This project will become available '
                  'for collaboration again.',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: Text(
              isOpen ? 'Close' : 'Reopen',
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final cubit = context.read<ProjectsCubit>();

    if (cubit.state.isOperating) return;

    if (isOpen) {
      await cubit.closeProject(project.projectId);
    } else {
      await cubit.reopenProject(project.projectId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<DevSyncColors>()!;

    return BlocConsumer<ProjectsCubit, ProjectsState>(
      listenWhen: (previous, current) =>
          previous.operationStatus !=
          current.operationStatus,
      listener: (context, state) {
        if (state.operationStatus ==
                ProjectOperationStatus.success ||
            state.operationStatus ==
                ProjectOperationStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.operationMessage ??
                    'Project operation completed.',
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            title: const Text('My Projects'),
            actions: [
              IconButton(
                tooltip: 'Refresh projects',
                onPressed: state.isOperating
                    ? null
                    : context
                        .read<ProjectsCubit>()
                        .loadMyProjects,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton:
              FloatingActionButton.extended(
            onPressed: state.isOperating
                ? null
                : () => _openForm(context),
            icon: const Icon(Icons.add),
            label: const Text('New Project'),
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ProjectsState state,
  ) {
    if (state.status == ProjectsStatus.initial ||
        state.status == ProjectsStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (state.status == ProjectsStatus.failure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                state.errorMessage ??
                    'Unable to load projects.',
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: context
                    .read<ProjectsCubit>()
                    .retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state.projects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.folder_open_outlined,
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'No projects yet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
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

    return Column(
      children: [
        if (state.isOperating)
          const LinearProgressIndicator(),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              16, 16, 16, 100,
            ),
            itemCount: state.projects.length,
            itemBuilder: (context, index) {
              final project = state.projects[index];

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 600,
                  ),
                  child: ProjectCard(
                    key: ValueKey(project.projectId),
                    project: project,
                    busy: state.isOperating,
                    onEdit: () => _openForm(
                      context,
                      project: project,
                    ),
                    onChangeStatus: () =>
                        _changeStatus(
                      context,
                      project,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
