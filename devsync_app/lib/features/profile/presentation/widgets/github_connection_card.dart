import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class GithubConnectionCard extends StatelessWidget {
  final String githubUsername;
  final bool isConnected;

  const GithubConnectionCard({
    super.key,
    required this.githubUsername,
    required this.isConnected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = ResponsiveLayout.metricsOf(context).width;
    final screenHeight = ResponsiveLayout.metricsOf(context).height;

    return Container(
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
            child: FaIcon(
              FontAwesomeIcons.github,
              color: colors.textMain,
              size: screenWidth * 0.06,
            ),
          ),

          SizedBox(width: screenWidth * 0.04),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GitHub Connection',
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: screenWidth * 0.04,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: screenHeight * 0.005),

                Text(
                  isConnected ? '@$githubUsername' : 'Not connected yet',
                  style: TextStyle(
                    color: isConnected ? colors.success : colors.textSecondary,
                    fontSize: screenWidth * 0.0325,
                  ),
                ),
              ],
            ),
          ),

          if (isConnected)
            Icon(
              Icons.check_circle,
              color: colors.success,
              size: screenWidth * 0.06,
            ),
        ],
      ),
    );
  }
}
