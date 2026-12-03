import 'package:devsync/core/layout/responsive_layout.dart';

import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/profile/presentation/widgets/section_title.dart';
import 'package:devsync/core/localization/tr_material.dart';

class ExperienceLevelSection extends StatelessWidget {
  final bool isEditing;
  final String selectedLevel;
  final ValueChanged<String?> onChanged;

  const ExperienceLevelSection({
    super.key,
    required this.isEditing,
    required this.selectedLevel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = ResponsiveLayout.metricsOf(context).width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Experience Level'),

        if (isEditing)
          DropdownButtonFormField<String>(
            value: selectedLevel,
            dropdownColor: colors.surface,
            style: TextStyle(
              color: colors.textMain,
              fontSize: screenWidth * 0.035,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.03,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: screenWidth * 0.0025,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: screenWidth * 0.005,
                ),
              ),
            ),
            items: ['Beginner', 'Mid-level', 'Senior'].map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: onChanged,
          )
        else
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.04,
              vertical: screenWidth * 0.015,
            ),
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(screenWidth * 0.05),
            ),
            child: Text(
              selectedLevel,
              style: TextStyle(
                color: colors.secondary,
                fontWeight: FontWeight.bold,
                fontSize: screenWidth * 0.035,
              ),
            ),
          ),
      ],
    );
  }
}
