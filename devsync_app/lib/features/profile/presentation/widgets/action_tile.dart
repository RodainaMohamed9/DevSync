import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/localization/tr_material.dart';

class ActionTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final VoidCallback onTap;

  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = ResponsiveLayout.metricsOf(context).width;
    final screenHeight = ResponsiveLayout.metricsOf(context).height;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: screenHeight * 0.02),
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.018,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(screenWidth * 0.04),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(screenWidth * 0.025),
              decoration: BoxDecoration(
                color: colors.elevated,
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
              ),
              child: icon,
            ),

            SizedBox(width: screenWidth * 0.04),

            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: colors.textMain,
                  fontSize: screenWidth * 0.04,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Icon(
              Icons.arrow_forward_ios,
              color: colors.textSecondary,
              size: screenWidth * 0.04,
            ),
          ],
        ),
      ),
    );
  }
}
