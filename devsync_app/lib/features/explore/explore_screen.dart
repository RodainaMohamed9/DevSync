import 'package:devsync/features/projects/presentation/screens/create_project_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../recommendations/widgets/recommendation_card.dart';
import 'cubit/explore_cubit.dart';
import 'cubit/explore_state.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ExploreCubit()..loadProjects(),
    child: const _ExploreBody(),
  );
}

class _ExploreBody extends StatelessWidget {
  const _ExploreBody();
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final cubit = context.read<ExploreCubit>();
    return Scaffold(
      backgroundColor: colors.background,

      appBar: AppBar(
        title: const Text('Explore Projects'),
        backgroundColor: colors.background,
        actions: [
          IconButton(
            tooltip: 'Create project',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () async {
              final created = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const CreateProjectScreen()),
              );

              if (!context.mounted) return;

              if (created == true) {
                await cubit.refresh();

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Project published. '
                      'Manage it from My Projects.',
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: BlocBuilder<ExploreCubit, ExploreState>(
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: cubit.search,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search loaded projects',
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              children: ExploreSourceFilter.values
                  .map(
                    (source) => ChoiceChip(
                      label: Text(source.name),
                      selected: state.sourceFilter == source,
                      onSelected: (_) => cubit.filterBySource(source),
                    ),
                  )
                  .toList(),
            ),
            DropdownButton<String>(
              value: state.difficulty ?? 'All',
              items: ['All', 'Beginner', 'Intermediate', 'Advanced', 'Unknown']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) =>
                  cubit.filterByDifficulty(value == 'All' ? null : value),
            ),
            if (state.status == ExploreStatus.loading ||
                state.status == ExploreStatus.initial)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (state.status == ExploreStatus.failure)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.errorMessage ?? 'Unable to load projects'),
                      TextButton(
                        onPressed: cubit.refresh,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: cubit.refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (state.hasPartialFailure)
                        const Text('Some project sources are unavailable.'),
                      if (state.filteredProjects.isEmpty)
                        const Text('No projects found.'),
                      ...state.filteredProjects.map(
                        (project) => Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 600),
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
        ),
      ),
    );
  }
}
