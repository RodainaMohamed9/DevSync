
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:devsync/features/recommendations/cubit/recommendation_state.dart';
import 'package:devsync/features/recommendations/widgets/recommendation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecommendationsScreen extends StatelessWidget {
  final Map<String, dynamic> userProfile;

  const RecommendationsScreen({
    super.key,
    this.userProfile = const {},
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocProvider(
      create: (context) => RecommendationCubit()
        ..fetchRecommendations(),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: const Text('Recommended Projects'),
          backgroundColor: colors.background,
          iconTheme: IconThemeData(color: colors.textMain),
          titleTextStyle: TextStyle(
            color: colors.textMain,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        body: BlocBuilder<RecommendationCubit, RecommendationStates>(
          builder: (context, state) {
            if (state is RecommendationLoadingState ||
                state is RecommendationInitialState) {
              return Center(
                child: CircularProgressIndicator(
                  color: colors.primary,
                ),
              );
            }

            if (state is RecommendationErrorState) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage,
                      style: TextStyle(color: colors.textMain),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: context
                          .read<RecommendationCubit>()
                          .retry,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is RecommendationEmptyState) {
              return Center(
                child: Text(
                  'No recommendations found.',
                  style: TextStyle(color: colors.textMain),
                ),
              );
            }

            if (state is RecommendationSuccessState) {
              return RefreshIndicator(
                onRefresh: context
                    .read<RecommendationCubit>()
                    .retry,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      state.result.sourceLabel,
                      style: TextStyle(color: colors.textMain),
                    ),
                    if (state.hasPartialFailure)
                      const Text(
                        'Some project sources are unavailable.',
                      ),
                    const SizedBox(height: 12),
                    ...state.matches.map(
                          (match) => Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 600,
                          ),
                          child: RecommendationCard(
                            project: match.project,
                            result: state.result,
                            recommendation: match.recommendation,
                            projectData: match.project.toCardMap(),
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
      ),
    );
  }
}
