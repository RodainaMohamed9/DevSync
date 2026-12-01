import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../recommendations/widgets/recommendation_card.dart';
import 'cubit/saved_projects_cubit.dart';
import 'cubit/saved_projects_state.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final horizontalPadding = screenWidth * 0.04;
    final verticalPadding = screenHeight * 0.02;
    final maxCardWidth = screenWidth * 0.9;
    final emptySpace = screenHeight * 0.3;

    return Scaffold(
      appBar: DevSyncAppBar(title: const Text('Saved Projects')),
      body: BlocBuilder<SavedProjectsCubit, SavedProjectsStates>(
        builder: (context, state) {
          if (state is SavedProjectsInitialState ||
              state is SavedProjectsLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SavedProjectsErrorState) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  TextButton(
                    onPressed: context
                        .read<SavedProjectsCubit>()
                        .loadSavedProjects,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is SavedProjectsEmptyState) {
            return RefreshIndicator(
              onRefresh: context.read<SavedProjectsCubit>().loadSavedProjects,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: emptySpace),
                  const Center(child: Text('No saved projects yet.')),
                ],
              ),
            );
          }

          if (state is SavedProjectsSuccessState) {
            return RefreshIndicator(
              onRefresh: context.read<SavedProjectsCubit>().loadSavedProjects,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                children: [
                  ...state.projects.map(
                    (item) => Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: maxCardWidth.clamp(0, 600),
                        ),
                        child: RecommendationCard(
                          key: ValueKey(item.id),
                          project: item.project,
                          projectData: item.project.toCardMap(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
