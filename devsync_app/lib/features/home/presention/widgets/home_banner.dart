import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class HomeBanner extends StatelessWidget {
  final int profileCompletion;
  final String? githubUsername;

  const HomeBanner({
    super.key,
    required this.profileCompletion,
    this.githubUsername,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;
    final textScale = screenWidth / 390;

    final cleanUsername = (githubUsername ?? '').trim();
    final isConnected = cleanUsername.isNotEmpty;
    final progress = profileCompletion.clamp(0, 100) / 100;

    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth * 0.04,
        vertical: screenSize.height * 0.018,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        border: Border.all(
          color: dividerColor,
        ),
        boxShadow: isDark
            ? null
            : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: screenWidth * 0.03,
            offset: Offset(0, screenSize.height * 0.005),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Icon(
                  Icons.code_rounded,
                  color: colors.textMain,
                  size: screenWidth * 0.056,
                ),
                SizedBox(width: screenWidth * 0.025),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isConnected ? 'GitHub connected' : 'Connect GitHub',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textMain,
                          fontSize: 13 * textScale,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: screenSize.height * 0.003),
                      Text(
                        isConnected
                            ? '@$cleanUsername • synced'
                            : 'Link account in profile',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 11 * textScale,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: screenWidth * 0.0025,
            height: screenSize.height * 0.065,
            margin: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
            ),
            color: dividerColor,
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '$profileCompletion%',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 12 * textScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: screenSize.height * 0.005),
                ClipRRect(
                  borderRadius: BorderRadius.circular(screenWidth * 0.01),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: screenSize.height * 0.005,
                    backgroundColor:
                    colors.primary.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colors.primary,
                    ),
                  ),
                ),
                SizedBox(height: screenSize.height * 0.006),
                Text(
                  'Profile strength',
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 11 * textScale,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}