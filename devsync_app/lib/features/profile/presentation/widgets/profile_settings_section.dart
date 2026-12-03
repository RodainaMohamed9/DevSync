import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/features/auth/presentation/cubit/auth_cubit.dart';

import 'linked_accounts.dart';
import 'profile_expandable_section.dart';
import 'discoverable_profile_tile.dart';
import 'settings_toggle.dart';
import 'profile_appearance_tile.dart';
import 'github_connection_card.dart';

class ProfileSettingsSection extends StatelessWidget {
  final bool updatingNotifications;
  final bool pushNotifications;
  final ValueChanged<bool> onNotificationsChanged;
  final String themeName;
  final VoidCallback onThemeTap;
  final String github;
  final bool isSaving;
  const ProfileSettingsSection({
    super.key,
    required this.updatingNotifications,
    required this.pushNotifications,
    required this.onNotificationsChanged,
    required this.themeName,
    required this.onThemeTap,
    required this.github,
    required this.isSaving,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenWidth = ResponsiveLayout.metricsOf(context).width;
    final screenHeight = ResponsiveLayout.metricsOf(context).height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileExpandableSection(
          title: 'My workspace',
          subtitle: 'My projects and saved projects',
          icon: Icons.folder_outlined,
          children: [
            ListTile(
              leading: Icon(
                Icons.folder_outlined,
                color: colors.primary,
                size: screenWidth * 0.06,
              ),
              title: Text(
                'My Projects',
                style: TextStyle(fontSize: screenWidth * 0.038),
              ),
              subtitle: Text(
                'Create and manage your projects',
                style: TextStyle(fontSize: screenWidth * 0.032),
              ),
              trailing: Icon(Icons.chevron_right, size: screenWidth * 0.06),
              onTap: () {
                AppRoutes.openMyProjects(context);
              },
            ),

            const SizedBox(height: 6),

            ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
                vertical: screenHeight * 0.005,
              ),
              leading: Icon(Icons.bookmark_border, size: screenWidth * 0.06),
              title: Text(
                'Saved Projects',
                style: TextStyle(fontSize: screenWidth * 0.038),
              ),
              onTap: () {
                AppRoutes.openSaved(context);
              },
            ),
          ],
        ),
        ProfileExpandableSection(
          title: 'Preferences',
          subtitle: 'Appearance, visibility and notifications',
          icon: Icons.settings_outlined,
          children: [
            const DiscoverableProfileTile(),
            SettingsToggle(
              icon: Icons.notifications_none,
              title: 'Push Notifications',
              subtitle: updatingNotifications
                  ? 'Updating settings...'
                  : 'Collaboration requests and updates',
              value: pushNotifications,
              onChanged: onNotificationsChanged,
            ),

            ProfileAppearanceTile(themeName: themeName, onTap: onThemeTap),

            const SizedBox(height: 6),
          ],
        ),
        ProfileExpandableSection(
          title: 'Connected accounts',
          subtitle: 'Google and GitHub integrations',
          icon: Icons.link,
          children: [
            const LinkedAccounts(),
            GithubConnectionCard(
              githubUsername: github,
              isConnected: github.isNotEmpty,
            ),

            const SizedBox(height: 8),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () {
            AppRoutes.openRecommendations(context);
          },
          icon: Icon(
            Icons.auto_awesome,
            color: Colors.white,
            size: screenWidth * 0.055,
          ),
          label: Text(
            'Get AI Recommendations',
            style: TextStyle(
              color: Colors.white,
              fontSize: screenWidth * 0.037,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primary,
            minimumSize: Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
            ),
          ),
        ),

        const SizedBox(height: 6),

        Center(
          child: TextButton.icon(
            onPressed: isSaving
                ? null
                : () => context.read<AuthCubit>().signOut(),
            icon: Icon(
              Icons.logout,
              color: colors.error,
              size: screenWidth * 0.05,
            ),
            label: Text(
              'Log Out',
              style: TextStyle(
                color: colors.error,
                fontSize: screenWidth * 0.04,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),
      ],
    );
  }
}
