
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/profile/presentation/widgets/section_title.dart';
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

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Bio'),

        if (isEditing)
          TextField(
            controller: controller,
            maxLines: 4,
            style: TextStyle(
              color: colors.textMain,
              fontSize: screenWidth * 0.035,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: EdgeInsets.all(screenWidth * 0.04),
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
          )
        else
          Text(
            controller.text.isEmpty
                ? 'No bio added yet.'
                : controller.text,
            style: TextStyle(
              color: colors.textMain,
              fontSize: screenWidth * 0.035,
              height: 1.5,
            ),
          ),
      ],
    );
  }
}
