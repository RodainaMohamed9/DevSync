import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/skills_section.dart';
import 'section_title.dart';

class ProfileSkillsEditor extends StatelessWidget {
  final bool isEditing;
  final TextEditingController githubController;
  final List<String> skills;
  final VoidCallback onAddSkill;
  final ValueChanged<String> onRemoveSkill;
  const ProfileSkillsEditor({
    super.key,
    required this.isEditing,
    required this.githubController,
    required this.skills,
    required this.onAddSkill,
    required this.onRemoveSkill,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isEditing) ...[
          const SectionTitle(title: 'GitHub Username'),

          TextField(
            controller: githubController,
            style: TextStyle(
              color: colors.textMain,
              fontSize: screenWidth * 0.035,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. torvalds',
              hintStyle: TextStyle(
                color: colors.textSecondary,
                fontSize: screenWidth * 0.035,
              ),
              prefixIcon: Icon(
                Icons.code,
                color: colors.textSecondary,
                size: screenWidth * 0.055,
              ),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: EdgeInsets.all(screenWidth * 0.04),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                borderSide: BorderSide(color: colors.primary, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
          ),

          SizedBox(height: screenHeight * 0.01),

          Text(
            'Saving a new username will fetch public GitHub data and merge your skills.',
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: screenWidth * 0.03,
            ),
          ),
        ],

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Primary skills',
              style: TextStyle(
                color: colors.textMain,
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'DECLARED',
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: screenWidth * 0.025,
                letterSpacing: screenWidth * 0.003,
              ),
            ),
          ],
        ),

        SizedBox(height: screenHeight * 0.015),

        SkillsSection(
          isEditing: isEditing,
          skills: skills,
          onAddSkill: onAddSkill,
          onRemoveSkill: onRemoveSkill,
        ),

        SizedBox(height: screenHeight * 0.02),
      ],
    );
  }
}
