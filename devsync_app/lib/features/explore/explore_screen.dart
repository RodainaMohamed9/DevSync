import 'package:devsync/core/constants/mock_data.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/recommendations/models/recommendation_model.dart';
import 'package:devsync/features/recommendations/widgets/recommendation_card.dart';
import 'package:flutter/material.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          'Explore Projects',
          style: TextStyle(color: colors.textMain),
        ),
        backgroundColor: colors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.textMain),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.tune)),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: MockData.projects.length,
        itemBuilder: (context, index) {
          final project = MockData.projects[index];
          return RecommendationCard(
            recommendation: Recommendation(
              projectId: project['projectId'],
              score: 75 + index,
              reason: 'Recommended based on your profile skills.',
            ),
            projectData: project,
          );
        },
      ),
    );
  }
}
