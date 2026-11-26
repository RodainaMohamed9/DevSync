import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class HomeBanner extends StatelessWidget {
  final int profileCompletion;
  final int skillsCount;
  final int matchesCount;
  final VoidCallback onExplorePressed;
  final String? githubUsername;

  const HomeBanner({
    super.key,
    required this.profileCompletion,
    required this.skillsCount,
    required this.matchesCount,
    required this.onExplorePressed,
    this.githubUsername,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cleanUsername = (githubUsername ?? '').trim();
    final isConnected = cleanUsername.isNotEmpty;
    final progress = (profileCompletion.clamp(0, 100)) / 100.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left: GitHub Status
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  Icon(Icons.code_rounded, color: colors.textMain, size: 22),
                  const SizedBox(width: 10),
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
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isConnected
                              ? '@$cleanUsername • synced'
                              : 'Link account in profile',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Vertical Divider
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.08),
            ),

            // Right: Profile Strength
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
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: colors.primary.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Profile strength',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}