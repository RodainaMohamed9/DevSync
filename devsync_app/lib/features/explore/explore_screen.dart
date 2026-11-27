
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../recommendations/widgets/recommendation_card.dart';
import 'cubit/explore_cubit.dart';
import 'cubit/explore_state.dart';
import 'widgets/explore_header.dart';
import 'widgets/explore_search_filters.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ExploreCubit()..loadProjects(),
      child: const _ExploreBody(),
    );
  }
}

class _ExploreBody extends StatelessWidget {
  const _ExploreBody();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final cubit = context.read<ExploreCubit>();

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: BlocBuilder<ExploreCubit, ExploreStates>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExploreHeader(
                  onProjectCreated: () async {
                    await cubit.refresh();

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Project published. Manage it from My Projects.',
                        ),
                      ),
                    );
                  },
                ),

                if (state is ExploreSuccessState)
                  ExploreSearchFilters(state: state),

                const SizedBox(height: 8),

                if (state is ExploreInitialState ||
                    state is ExploreLoadingState)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (state is ExploreErrorState)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage,
                            style: TextStyle(
                              color: colors.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: cubit.refresh,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (state is ExploreSuccessState)
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: cubit.refresh,
                        child: ListView(
                          physics:
                          const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            20,
                            6,
                            20,
                            20,
                          ),
                          children: [
                            if (state.hasPartialFailure)
                              Padding(
                                padding:
                                const EdgeInsets.only(bottom: 10),
                                child: Center(
                                  child: Text(
                                    'Some project sources are unavailable.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),

                            if (state.filteredProjects.isEmpty)
                              Padding(
                                padding:
                                const EdgeInsets.only(top: 40),
                                child: Center(
                                  child: Text(
                                    'No projects found.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),

                            ...state.filteredProjects.map(
                                  (project) => Center(
                                child: ConstrainedBox(
                                  constraints:
                                  const BoxConstraints(
                                    maxWidth: 600,
                                  ),
                                  child: RecommendationCard(
                                    project: project,
                                    projectData: project.toCardMap(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
