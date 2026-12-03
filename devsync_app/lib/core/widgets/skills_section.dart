import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/widgets/skill_chip.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../features/profile/presentation/widgets/section_title.dart';

class SkillsSection extends StatelessWidget {
  final bool isEditing;
  final List<String> skills;
  final VoidCallback onAddSkill;
  final Function(String) onRemoveSkill;

  const SkillsSection({
    super.key,
    required this.isEditing,
    required this.skills,
    required this.onAddSkill,
    required this.onRemoveSkill,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Skills'),
        Wrap(
          children: [
            ...skills.map(
              (skill) => Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SkillChip(label: skill),
                    if (isEditing)
                      Positioned(
                        top: -6,
                        right: -6,
                        child: GestureDetector(
                          onTap: () => onRemoveSkill(skill),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: colors.error,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            if (isEditing)
              GestureDetector(
                onTap: onAddSkill,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  margin: const EdgeInsets.only(right: 8, bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colors.textSecondary.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 16, color: colors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        'Add',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
