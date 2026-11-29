import '../../../recommendations/models/recommendation_model.dart';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/discovery_project.dart';

class ProjectDetailsContributionSkills extends StatelessWidget {
  final DiscoveryProject project;
  final Recommendation? recommendation;
  final Color accentPurple;

  const ProjectDetailsContributionSkills({
    super.key,
    required this.project,
    this.recommendation,
    required this.accentPurple,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final skills = project.requiredSkills;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          project.isExternal
              ? 'What you can learn'
              : 'Where you could contribute',
          style: TextStyle(
            color: c.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          project.isExternal
              ? 'Explore the repository as a learning resource based on available metadata.'
              : 'A suggested starting point based on the available project information—not a guaranteed assignment.',
          style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: accentPurple.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.code, size: 18, color: accentPurple),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.isExternal
                          ? 'Explore real-world code'
                          : project.contributionType,
                      style: TextStyle(
                        color: c.textMain,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.isExternal
                          ? 'Read the documentation and study the implementation to develop your skills.'
                          : 'Contribute on ${project.difficulty.toLowerCase()} tasks and collaborate with the project maintainers.',
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Skill alignment',
          style: TextStyle(
            color: c.textMain,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (skills.isEmpty)
          Text(
            'No skills listed.',
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          )
        else
          ...List.generate(skills.length, (i) {
            final strong =
                recommendation?.matchedSkills.contains(skills[i]) == true;
            final missing =
                recommendation?.missingSkills.contains(skills[i]) == true;
            final color = strong
                ? c.success
                : missing
                ? const Color(0xFFD97706)
                : c.textSecondary;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Icon(
                          strong
                              ? Icons.check
                              : missing
                              ? Icons.add
                              : Icons.help_outline,
                          size: 15,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          skills[i],
                          style: TextStyle(
                            color: c.textMain,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        strong
                            ? 'Matched'
                            : missing
                            ? 'Skill to develop'
                            : 'Not assessed',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < skills.length - 1)
                  Divider(height: 1, color: c.border.withValues(alpha: 0.7)),
              ],
            );
          }),
      ],
    );
  }
}

class ProjectDetailsStepsSection extends StatelessWidget {
  final DiscoveryProject project;
  final Color accentBlue;
  final Color accentPurple;
  final bool isStepDone;
  final VoidCallback onToggleStep;

  const ProjectDetailsStepsSection({
    super.key,
    required this.project,
    required this.accentBlue,
    required this.accentPurple,
    required this.isStepDone,
    required this.onToggleStep,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final stats = [
      if (project.stars != null) 'Stars: ${project.stars}',
      if (project.forks != null) 'Forks: ${project.forks}',
      if (project.license != null) 'License: ${project.license!}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          c,
          Row(
            children: [
              Text(
                '01',
                style: TextStyle(
                  color: accentPurple.withValues(alpha: 0.55),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A practical next step',
                      style: TextStyle(
                        color: c.textMain,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.isExternal
                          ? 'Read the README and explore the source code at your own pace.'
                          : 'Review the project requirements and repository before sending a request.',
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onToggleStep,
                child: Text(
                  isStepDone ? 'Done' : 'Mark done',
                  style: TextStyle(
                    color: isStepDone ? c.success : accentBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          c,
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 16, color: accentPurple),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Match scores are estimates based on your profile and available project data. They don\'t measure your worth or guarantee acceptance.',
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          pad: 12,
          radius: 12,
        ),
        if (project.isExternal && stats.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            stats.join('   '),
            style: TextStyle(color: c.textSecondary, fontSize: 12.5),
          ),
        ],
      ],
    );
  }
}

Widget _card(
  DevSyncColors c,
  Widget child, {
  double pad = 14,
  double radius = 14,
}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(pad),
    decoration: BoxDecoration(
      color: c.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: c.border),
    ),
    child: child,
  );
}
