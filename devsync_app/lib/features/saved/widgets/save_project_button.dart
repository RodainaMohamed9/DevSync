
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../projects/data/models/discovery_project.dart';
import '../cubit/saved_projects_cubit.dart';
import '../cubit/saved_projects_state.dart';

class SaveProjectButton extends StatelessWidget {
  final DiscoveryProject project;

  const SaveProjectButton({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
        SavedProjectsCubit,
        SavedProjectsState>(
      builder: (context, state) {
        final saved = state.isSaved(project.uniqueKey);

        final pending =
            state.isPending(project.uniqueKey);

        final ready =
            state.status == SavedProjectsStatus.success;

        return IconButton(
          tooltip: saved
              ? 'Remove from saved'
              : 'Save project',
          onPressed: !ready || pending
              ? null
              : () async {
                  final success = await context
                      .read<SavedProjectsCubit>()
                      .toggleProject(project);

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    SnackBar(
                      content: Text(
                        !success
                            ? 'Unable to update saved projects.'
                            : saved
                                ? 'Project removed.'
                                : 'Project saved.',
                      ),
                    ),
                  );
                },
          icon: pending
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : Icon(
                  saved
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  color: saved
                      ? Theme.of(context)
                          .colorScheme.primary
                      : null,
                ),
        );
      },
    );
  }
}
