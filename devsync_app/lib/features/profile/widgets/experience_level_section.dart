import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/profile/widgets/section_title.dart';
import 'package:flutter/material.dart';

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Experience Level'),
        if (isEditing)
          DropdownButtonFormField<String>(
            value: selectedLevel,
            dropdownColor: colors.surface,
            style: TextStyle(color: colors.textMain, fontSize: 14),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
            items: ['Beginner', 'Mid-level', 'Senior'].map((String value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
            onChanged: onChanged,
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: colors.secondary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              selectedLevel,
              style: TextStyle(
                color: colors.secondary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
      ],
    );
  }
}
