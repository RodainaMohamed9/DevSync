import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';

class ProfileEditButton extends StatelessWidget {
  final bool isSaving;
  final bool isEditing;
  final VoidCallback onSave;

  const ProfileEditButton({
    super.key,
    required this.isSaving,
    required this.isEditing,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenWidth = ResponsiveLayout.metricsOf(context).width;
    final screenHeight = ResponsiveLayout.metricsOf(context).height;

    return Padding(
      padding: EdgeInsets.only(right: screenWidth * 0.04),
      child: OutlinedButton.icon(
        onPressed: isSaving ? null : onSave,
        icon: isSaving
            ? SizedBox(
                height: screenWidth * 0.04,
                width: screenWidth * 0.04,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.primary,
                ),
              )
            : Icon(
                isEditing ? Icons.check : Icons.edit_outlined,
                size: screenWidth * 0.04,
                color: colors.textSecondary,
              ),
        label: Text(
          isSaving ? 'Saving...' : (isEditing ? 'Save' : 'Edit'),
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: screenWidth * 0.033,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: colors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(screenWidth * 0.02),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.03,
            vertical: screenHeight * 0.005,
          ),
        ),
      ),
    );
  }
}
