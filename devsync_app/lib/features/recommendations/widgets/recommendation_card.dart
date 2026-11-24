import 'package:devsync/features/recommendations/models/recommendation_result.dart';
import 'package:devsync/features/recommendations/widgets/recommendation_feedback.dart';
import 'package:devsync/features/saved/widgets/save_project_button.dart';
import 'package:devsync/features/projects/data/models/discovery_project.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/recommendations/models/recommendation_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../projects/presentation/screens/project_details_screen.dart';

import '../../saved/cubit/saved_projects_cubit.dart';

class RecommendationCard extends StatelessWidget {
  final Recommendation? recommendation;
  final DiscoveryProject? project;
  final RecommendationResult? result;
  final Map<String, dynamic> projectData;

  const RecommendationCard({
    super.key,
    this.recommendation,
    this.project,
    this.result,
    required this.projectData,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      projectData['title'],
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${projectData['owner'] ?? ''} · ${projectData['source'] == 'github' ? 'GitHub' : 'DevSync'}',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (project != null) SaveProjectButton(project: project!),
              if (recommendation != null)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        value: recommendation!.score / 100,
                        backgroundColor: colors.elevated,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.primary,
                        ),
                        strokeWidth: 4,
                      ),
                    ),
                    Text(
                      '${recommendation!.score}%',
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            projectData['description'],
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          if (recommendation != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.elevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: colors.primary, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Why this matches you',
                        style: TextStyle(
                          color: colors.textMain,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recommendation!.reason,
                    style: TextStyle(color: colors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...(projectData['skills'] as List? ?? [])
                  .whereType<String>()
                  .map<Widget>(
                    (skill) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.elevated,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        skill,
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: colors.success.withOpacity(0.3)),
                ),
                child: Text(
                  projectData['difficulty'],
                  style: TextStyle(
                    color: colors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (project != null && recommendation != null && result != null)
            RecommendationFeedback(
              key: ValueKey(project!.uniqueKey),
              project: project!,
              recommendation: recommendation!,
              result: result!,
            ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: project == null
                ? null
                : () {
                    final selectedProject = project;

                    if (selectedProject == null) return;

                    final savedCubit = context.read<SavedProjectsCubit>();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: savedCubit,
                          child: ProjectDetailsScreen(project: selectedProject),
                        ),
                      ),
                    );
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              recommendation == null
                  ? 'View Project Details'
                  : 'View Match Details',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
