import 'package:devsync/features/projects/presentation/widgets/live_project_guard.dart';
import 'package:devsync/core/routes/app_routes.dart';

import 'recommendation_feedback.dart';

import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/projects/data/models/discovery_project.dart';
import 'package:devsync/features/recommendations/models/recommendation_model.dart';
import 'package:devsync/features/recommendations/models/recommendation_result.dart';
import 'package:devsync/features/saved/widgets/save_project_button.dart';
import 'package:devsync/core/localization/tr_material.dart';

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

  void _openDetails(BuildContext context) {
    final selectedProject = project;
    if (selectedProject == null) return;

    AppRoutes.openProjectDetails(
      context,
      selectedProject,
      recommendation: recommendation,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = project;
    final card = _buildCard(context);
    if (selected == null || selected.isExternal || selected.status == 'saved')
      return card;
    return LiveProjectGuard(
      key: ValueKey(selected.projectId),
      projectId: selected.projectId,
      child: card,
    );
  }

  Widget _buildCard(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final difficulty = (projectData['difficulty'] ?? 'Unknown')
        .toString()
        .toUpperCase();
    final unknown = difficulty == 'UNKNOWN';
    final skills = (projectData['skills'] as List? ?? [])
        .whereType<String>()
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top Row: Green Dot + Difficulty Badge & Bookmark Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: unknown
                                  ? colors.textSecondary
                                  : colors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            unknown
                                ? (project?.isExternal == true
                                      ? 'GITHUB PROJECT'
                                      : 'DIFFICULTY NOT SPECIFIED')
                                : difficulty,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      if (project != null)
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: colors.elevated.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: SaveProjectButton(project: project!),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Project Icon + Title + Description
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.code_rounded,
                          color: colors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              projectData['title'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textMain,
                                fontSize: 19,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              projectData['description'] ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textSecondary,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Skills Chips
                  if (skills.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: skills
                          .take(4)
                          .map(
                            (skill) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: colors.elevated,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                skill,
                                style: TextStyle(
                                  color: colors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],

                  // Match Ring + "Why it fits"
                  if (recommendation != null) ...[
                    const SizedBox(height: 16),
                    Divider(
                      color: colors.border.withValues(alpha: 0.5),
                      height: 1,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 46,
                              height: 46,
                              child: CircularProgressIndicator(
                                value: recommendation!.score / 100,
                                backgroundColor: colors.elevated,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colors.success,
                                ),
                                strokeWidth: 3.5,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${recommendation!.score}',
                                  style: TextStyle(
                                    color: colors.textMain,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    height: 1.0,
                                  ),
                                ),
                                Text(
                                  '%',
                                  style: TextStyle(
                                    color: colors.textSecondary,
                                    fontSize: 9,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Why it fits',
                                style: TextStyle(
                                  color: colors.textMain,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                recommendation!.reason,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colors.textSecondary,
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 14),

                  if (project != null &&
                      recommendation != null &&
                      result != null)
                    RecommendationFeedback(
                      project: project!,
                      recommendation: recommendation!,
                      result: result!,
                    ),
                  // Bottom Action Link: Explore project ->
                  InkWell(
                    onTap: project == null ? null : () => _openDetails(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Explore project',
                            style: TextStyle(
                              color: project == null
                                  ? colors.textSecondary
                                  : colors.primary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: project == null
                                ? colors.textSecondary
                                : colors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
