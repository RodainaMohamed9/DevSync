import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../projects/data/models/discovery_project.dart';
import '../cubit/saved_projects_cubit.dart';
import '../cubit/saved_projects_state.dart';

class SaveProjectButton extends StatelessWidget {
  final DiscoveryProject project;

  const SaveProjectButton({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final screenWidth = ResponsiveLayout.metricsOf(context).width;

    final iconSize = screenWidth * 0.06;
    final progressSize = screenWidth * 0.045;
    final buttonPadding = screenWidth * 0.025;

    return BlocBuilder<SavedProjectsCubit, SavedProjectsStates>(
      builder: (context, state) {
        final saved = state.isSaved(project.uniqueKey);

        final pending = state.isPending(project.uniqueKey);

        final ready =
            state is SavedProjectsSuccessState ||
            state is SavedProjectsEmptyState;

        return IconButton(
          padding: EdgeInsets.all(buttonPadding),
          constraints: BoxConstraints(
            minWidth: screenWidth * 0.11,
            minHeight: screenWidth * 0.11,
          ),
          tooltip: saved ? 'Remove from saved' : 'Save project',
          onPressed: !ready || pending
              ? null
              : () async {
                  final success = await context
                      .read<SavedProjectsCubit>()
                      .toggleProject(project);

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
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
              ? SizedBox(
                  width: progressSize,
                  height: progressSize,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  size: iconSize,
                  color: saved ? Theme.of(context).colorScheme.primary : null,
                ),
        );
      },
    );
  }
}
