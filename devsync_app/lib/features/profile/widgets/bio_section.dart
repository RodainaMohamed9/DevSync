import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/profile/widgets/section_title.dart';
import 'package:flutter/material.dart';

class BioSection extends StatelessWidget {
  final bool isEditing;
  final TextEditingController controller;

  const BioSection({
    super.key,
    required this.isEditing,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Bio'),
        if (isEditing)
          TextField(
            controller: controller,
            maxLines: 4,
            style: TextStyle(color: colors.textMain, fontSize: 14),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.all(16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
          )
        else
          Text(
            controller.text.isEmpty ? 'No bio added yet.' : controller.text,
            style: TextStyle(color: colors.textMain, fontSize: 14, height: 1.5),
          ),
      ],
    );
  }
}
