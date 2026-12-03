import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';

class ProfileAppearanceTile extends StatelessWidget {
  final String themeName;
  final VoidCallback onTap;

  const ProfileAppearanceTile({
    super.key,
    required this.themeName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenWidth = ResponsiveLayout.metricsOf(context).width;
    final screenHeight = ResponsiveLayout.metricsOf(context).height;

    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.015),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.04,
            vertical: screenHeight * 0.005,
          ),
          leading: Container(
            padding: EdgeInsets.all(screenWidth * 0.025),
            decoration: BoxDecoration(
              color: colors.elevated,
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
            ),
            child: Icon(
              Icons.color_lens_outlined,
              color: colors.textSecondary,
              size: screenWidth * 0.055,
            ),
          ),
          title: Text(
            'Appearance',
            style: TextStyle(
              color: colors.textMain,
              fontWeight: FontWeight.w600,
              fontSize: screenWidth * 0.038,
            ),
          ),
          subtitle: Text(
            themeName,
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: screenWidth * 0.03,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            color: colors.textSecondary,
            size: screenWidth * 0.04,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
