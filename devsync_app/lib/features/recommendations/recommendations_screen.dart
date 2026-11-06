import 'package:devsync/core/constants/mock_data.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/recommendations/cubit/recommendation_cubit.dart';
import 'package:devsync/features/recommendations/cubit/recommendation_state.dart';
import 'package:devsync/features/recommendations/widgets/recommendation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecommendationsScreen extends StatelessWidget {
  final Map<String, dynamic> userProfile;

  const RecommendationsScreen({super.key, required this.userProfile});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocProvider(
      create: (context) =>
          RecommendationCubit()..fetchRecommendations(userProfile),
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
        body: BlocBuilder<RecommendationCubit, RecommendationState>(
          builder: (context, state) {
            if (state is RecommendationLoading ||
                state is RecommendationInitial) {
              return Center(
                child: CircularProgressIndicator(color: colors.primary),
              );
            }
            if (state is RecommendationError) {
              return Center(
                child: Text(
                  state.message,
                  style: TextStyle(color: colors.error),
                ),
              );
            }
            if (state is RecommendationLoaded) {
              if (state.recommendations.isEmpty) {
                return Center(
                  child: Text(
                    'No recommendations found.',
                    style: TextStyle(color: colors.textMain),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.recommendations.length,
                itemBuilder: (context, index) {
                  final rec = state.recommendations[index];
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: RecommendationCard(
                        recommendation: rec,
                        projectData: MockData.getProjectById(rec.projectId),
                      ),
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
