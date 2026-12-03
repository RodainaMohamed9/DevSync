import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';

void showProfileAddSkillDialog(
  BuildContext context,
  ValueChanged<String> onAdd,
) {
  final controller = TextEditingController();

  final screenWidth = ResponsiveLayout.metricsOf(context).width;

  showDialog(
    context: context,
    builder: (context) {
      final colors = Theme.of(context).extension<DevSyncColors>()!;

      return AlertDialog(
        backgroundColor: colors.surface,
        title: Text(
          'Add New Skill',
          style: TextStyle(
            color: colors.textMain,
            fontSize: screenWidth * 0.045,
          ),
        ),
        content: TextField(
          controller: controller,
          style: TextStyle(
            color: colors.textMain,
            fontSize: screenWidth * 0.038,
          ),
          decoration: InputDecoration(
            hintText: 'e.g. React, Python...',
            hintStyle: TextStyle(
              color: colors.textSecondary,
              fontSize: screenWidth * 0.035,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: screenWidth * 0.035,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                onAdd(controller.text.trim());
              }

              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenWidth * 0.025,
              ),
            ),
            child: Text(
              'Add',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.035,
              ),
            ),
          ),
        ],
      );
    },
  );
}
