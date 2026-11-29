import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:devsync/features/projects/presentation/screens/my_projects_screen.dart';
import 'package:devsync/features/saved/saved_screen.dart';
import 'package:devsync/features/saved/widgets/saved_navigation.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';

import 'linked_accounts.dart';
import 'section_title.dart';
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
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LinkedAccounts(),

        SizedBox(height: screenHeight * 0.03),

        const SectionTitle(title: 'Settings'),

        const DiscoverableProfileTile(),

        const SectionTitle(title: 'Projects'),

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
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyProjectsScreen()),
            );
          },
        ),

        SizedBox(height: screenHeight * 0.02),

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
            pushWithSavedProjects(context, const SavedScreen());
          },
        ),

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

        SizedBox(height: screenHeight * 0.02),

        GithubConnectionCard(
          githubUsername: github,
          isConnected: github.isNotEmpty,
        ),

        SizedBox(height: screenHeight * 0.03),

        ElevatedButton.icon(
          onPressed: () {
            pushWithSavedProjects(context, const RecommendationsScreen());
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
            minimumSize: Size(double.infinity, screenHeight * 0.068),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.03),
            ),
          ),
        ),

        SizedBox(height: screenHeight * 0.02),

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

        SizedBox(height: screenHeight * 0.05),
      ],
    );
  }
}
