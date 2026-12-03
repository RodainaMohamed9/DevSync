import '../../../recommendations/models/recommendation_model.dart';

import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/discovery_project.dart';

class ProjectDetailsHeaderSection extends StatelessWidget {
  final DiscoveryProject project;
  final Color accentBlue;

  const ProjectDetailsHeaderSection({
    super.key,
    required this.project,
    required this.accentBlue,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final skills = project.requiredSkills;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(radius: 3.5, backgroundColor: c.success),
            const SizedBox(width: 8),
            Text(
              project.isExternal
                  ? 'ACTIVELY LOOKING FOR CONTRIBUTORS'
                  : (project.status == 'open'
                        ? 'OPEN FOR COLLABORATION'
                        : 'STATUS: ${project.status.toUpperCase()}'),
              style: TextStyle(
                color: c.success,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.code, color: accentBlue, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    style: TextStyle(
                      color: c.textMain,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'by ${project.ownerName}',
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          project.description.isEmpty
              ? 'No description provided.'
              : project.description,
          style: TextStyle(color: c.textSecondary, fontSize: 14, height: 1.5),
        ),
        if (skills.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills
                .map(
                  (s) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        color: c.textMain,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}

class ProjectDetailsMatchCard extends StatelessWidget {
  final DiscoveryProject project;
  final Recommendation? recommendation;
  final Color accentBlue;

  const ProjectDetailsMatchCard({
    super.key,
    required this.project,
    this.recommendation,
    required this.accentBlue,
  });

  void _openBreakdownSheet(BuildContext context, DevSyncColors c) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Match breakdown',
              style: TextStyle(
                color: c.textMain,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              project.isExternal
                  ? 'GitHub learning resource · Difficulty not assessed'
                  : 'Difficulty: ${project.difficulty} · Contribution: ${project.contributionType}',
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (project.requiredSkills.isEmpty)
              Text(
                'Skill alignment details are based on available project metadata.',
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              )
            else
              ...project.requiredSkills.map(
                (s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s, style: TextStyle(color: c.textMain)),
                      Text(
                        recommendation?.matchedSkills.contains(s) == true
                            ? 'Matched'
                            : recommendation?.missingSkills.contains(s) == true
                            ? 'Missing'
                            : 'Not assessed',
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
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

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    value: (recommendation?.score ?? 0) / 100,
                    strokeWidth: 4.5,
                    strokeCap: StrokeCap.round,
                    color: accentBlue,
                    backgroundColor: accentBlue.withValues(alpha: 0.14),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      recommendation?.score.toString() ?? '—',
                      style: TextStyle(
                        color: c.textMain,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.05,
                      ),
                    ),
                    Text(
                      recommendation == null ? '' : '%',
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROJECT MATCH',
                  style: TextStyle(
                    color: accentBlue,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  recommendation == null
                      ? 'Match not calculated'
                      : 'Personalized match',
                  style: TextStyle(
                    color: c.textMain,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  recommendation?.reason ??
                      'Explore recommendations for a personalized score.',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => _openBreakdownSheet(context, c),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'See full match breakdown',
                        style: TextStyle(
                          color: accentBlue,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 14, color: accentBlue),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
