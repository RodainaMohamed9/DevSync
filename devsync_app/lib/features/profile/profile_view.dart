import 'package:devsync/features/projects/presentation/screens/my_projects_screen.dart';
import 'package:devsync/features/saved/saved_screen.dart';
import 'package:devsync/features/saved/widgets/saved_navigation.dart';
import 'package:devsync/features/profile/widgets/discoverable_profile_tile.dart';

import 'dart:typed_data';

import 'package:devsync/core/services/notification_service.dart';

import 'widgets/linked_accounts.dart';

import 'package:devsync/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/theme/cubit/theme_cubit.dart';
import 'package:devsync/features/profile/cubit/profile_cubit.dart';
import 'package:devsync/features/profile/widgets/bio_section.dart';
import 'package:devsync/features/profile/widgets/experience_level_section.dart';
import 'package:devsync/features/profile/widgets/github_connection_card.dart';
import 'package:devsync/features/profile/widgets/profile_completion_card.dart';
import 'package:devsync/features/profile/widgets/profile_header.dart';
import 'package:devsync/features/profile/widgets/repository_card.dart';
import 'package:devsync/features/profile/widgets/section_title.dart';
import 'package:devsync/core/widgets/skills_section.dart';
import 'package:devsync/features/profile/widgets/settings_toggle.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class ProfileView extends StatefulWidget {
  final Map<String, dynamic> userData;
  const ProfileView({super.key, required this.userData});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _updatingNotifications = false;

  bool get _pushNotifications {
    final preferences = widget.userData['notificationPreferences'];
    return preferences is! Map || preferences['pushEnabled'] != false;
  }

  Future<void> _changePushNotifications(bool enabled) async {
    if (_updatingNotifications) return;
    setState(() => _updatingNotifications = true);
    try {
      final registered = await NotificationService.instance.setPushEnabled(
        enabled,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled
                ? (registered
                      ? 'Push notifications enabled.'
                      : 'Preference saved. Check notification permissions or device setup.')
                : 'Push notifications disabled.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to finish updating notifications. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _updatingNotifications = false);
    }
  }

  bool _isEditing = false;
  bool _isSaving = false;

  late TextEditingController _bioController;
  late TextEditingController _githubController;

  String _selectedLevel = 'Beginner';
  List<String> _skills = [];
  Uint8List? _pickedImageBytes;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.userData['bio'] ?? '');
    _githubController = TextEditingController(
      text: widget.userData['githubUsername'] ?? '',
    );
    _selectedLevel = widget.userData['level'] ?? 'Beginner';

    if (widget.userData['skills'] != null &&
        (widget.userData['skills'] as List).isNotEmpty) {
      _skills = List<String>.from(widget.userData['skills']);
    }
  }

  @override
  void didUpdateWidget(covariant ProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isEditing || _isSaving) return;
    _bioController.text = widget.userData['bio']?.toString() ?? '';
    _githubController.text =
        widget.userData['githubUsername']?.toString() ?? '';
    _selectedLevel = widget.userData['level']?.toString() ?? 'Beginner';
    _skills = (widget.userData['skills'] as List? ?? [])
        .whereType<String>()
        .toList();
  }

  @override
  void dispose() {
    _bioController.dispose();
    _githubController.dispose();
    super.dispose();
  }

  bool _hasValue(String key) =>
      (widget.userData[key]?.toString().trim() ?? '').isNotEmpty;

  List<String> _missingProfileFields() => [
    if (!_hasValue('displayName')) 'name',
    if (!_hasValue('photoBase64') && !_hasValue('photoUrl')) 'profile photo',
    if (!_hasValue('bio')) 'bio',
    if ((widget.userData['skills'] as List? ?? []).isEmpty) 'skills',
    if (!_hasValue('githubUsername')) 'GitHub username',
  ];

  double _calculateCompletion() => (5 - _missingProfileFields().length) / 5;

  String _generateHintText() {
    final missing = _missingProfileFields();
    return missing.isEmpty
        ? 'Your profile is completely set up!'
        : 'Add ${missing.join(', ')} to reach 100%';
  }

  String _getThemeName(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state.themeMode;
    if (themeMode == ThemeMode.system) return 'System default';
    if (themeMode == ThemeMode.light) return 'Light';
    return 'Dark';
  }

  void _showThemeDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).extension<DevSyncColors>()!.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final colors = Theme.of(context).extension<DevSyncColors>()!;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Choose Theme',
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SectionTitle(title: 'Projects'),

              ListTile(
                leading: Icon(Icons.folder_outlined, color: colors.primary),
                title: const Text('My Projects'),
                subtitle: const Text('Create and manage your projects'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyProjectsScreen()),
                  );
                },
              ),

              const SizedBox(height: 16),

              ListTile(
                leading: Icon(Icons.settings_suggest, color: colors.textMain),
                title: Text(
                  'System Default',
                  style: TextStyle(color: colors.textMain),
                ),
                onTap: () {
                  context.read<ThemeCubit>().changeTheme(ThemeMode.system);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.light_mode, color: colors.textMain),
                title: Text('Light', style: TextStyle(color: colors.textMain)),
                onTap: () {
                  context.read<ThemeCubit>().changeTheme(ThemeMode.light);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.dark_mode, color: colors.textMain),
                title: Text('Dark', style: TextStyle(color: colors.textMain)),
                onTap: () {
                  context.read<ThemeCubit>().changeTheme(ThemeMode.dark);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage() async {
    if (_isSaving) return;
    final cubit = context.read<ProfileCubit>();
    setState(() => _isSaving = true);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
        maxWidth: 500,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      final saved = await cubit.uploadProfileImage(bytes);
      if (!mounted) return;
      if (saved) {
        setState(() => _pickedImageBytes = bytes);
      } else {
        _showSaveError('Unable to save image. Try a smaller image.');
      }
    } catch (_) {
      if (mounted) _showSaveError('Unable to select image.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSaveError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showAddSkillDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).extension<DevSyncColors>()!;
        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(
            'Add New Skill',
            style: TextStyle(color: colors.textMain),
          ),
          content: TextField(
            controller: controller,
            style: TextStyle(color: colors.textMain),
            decoration: InputDecoration(
              hintText: 'e.g. React, Python...',
              hintStyle: TextStyle(color: colors.textSecondary),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  setState(() {
                    _skills.add(controller.text.trim());
                  });
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: colors.primary),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (!_isEditing) {
      setState(() => _isEditing = true);
      return;
    }
    final username = _githubController.text.trim();
    if (username.isEmpty) {
      _showSaveError('GitHub username is required.');
      return;
    }
    final cubit = context.read<ProfileCubit>();
    setState(() => _isSaving = true);
    final saved = await cubit.saveProfileData(
      bio: _bioController.text.trim(),
      level: _selectedLevel,
      skills: List<String>.of(_skills),
      githubUsername: username,
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      if (saved) _isEditing = false;
    });
    if (!saved) {
      _showSaveError(
        'Unable to save profile. Check your GitHub username and connection.',
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final name = widget.userData['displayName'] ?? 'Developer';
    final username = widget.userData['username']?.toString() ?? '';
    final github = widget.userData['githubUsername'] ?? '';
    final String? dbPhotoBase64 = widget.userData['photoBase64'];
    final List<dynamic> repositories = widget.userData['repositories'] ?? [];

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          'Your profile',
          style: TextStyle(color: colors.textMain, fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.background,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: OutlinedButton.icon(
              onPressed: _isSaving ? null : _handleSave,
              icon: _isSaving
                  ? SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    )
                  : Icon(
                      _isEditing ? Icons.check : Icons.edit_outlined,
                      size: 16,
                      color: colors.textSecondary,
                    ),
              label: Text(
                _isSaving ? 'Saving...' : (_isEditing ? 'Save' : 'Edit'),
                style: TextStyle(color: colors.textSecondary, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 0,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileHeader(
                  name: name,
                  username: username,
                  githubUsername: github.isNotEmpty ? github : 'Not Connected',
                  bio: _bioController.text,
                  imageBytes: _pickedImageBytes,
                  dbPhotoBase64: dbPhotoBase64,
                  onImageTap: _pickImage,
                  isEditing: _isEditing,
                  photoUrl: widget.userData['photoUrl']?.toString(),
                ),
                const SizedBox(height: 24),

                ProfileCompletionCard(
                  percentage: _calculateCompletion(),
                  hintText: _generateHintText(),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: colors.primary, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Profile details are separate from public GitHub data.',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                BioSection(isEditing: _isEditing, controller: _bioController),

                ExperienceLevelSection(
                  isEditing: _isEditing,
                  selectedLevel: _selectedLevel,
                  onChanged: (val) => setState(() => _selectedLevel = val!),
                ),

                if (_isEditing) ...[
                  const SectionTitle(title: 'GitHub Username'),
                  TextField(
                    controller: _githubController,
                    style: TextStyle(color: colors.textMain, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'e.g. torvalds',
                      hintStyle: TextStyle(color: colors.textSecondary),
                      prefixIcon: Icon(Icons.code, color: colors.textSecondary),
                      filled: true,
                      fillColor: Colors.transparent,
                      contentPadding: const EdgeInsets.all(16),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: colors.primary, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: colors.primary, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saving a new username will fetch public GitHub data and merge your skills.',
                    style: TextStyle(color: colors.textSecondary, fontSize: 12),
                  ),
                ],

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Primary skills',
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'DECLARED',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SkillsSection(
                  isEditing: _isEditing,
                  skills: _skills,
                  onAddSkill: _showAddSkillDialog,
                  onRemoveSkill: (skillToRemove) {
                    setState(() {
                      _skills.remove(skillToRemove);
                    });
                  },
                ),

                const SizedBox(height: 16),
                Divider(color: colors.border),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Selected repositories',
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.code, size: 14, color: colors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'GITHUB',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 10,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (repositories.isEmpty)
                  Text(
                    'No public repositories found or GitHub not connected.',
                    style: TextStyle(color: colors.textSecondary, fontSize: 13),
                  )
                else
                  ...repositories.map((repo) {
                    return RepositoryCard(
                      name: repo['name'] ?? 'Unknown',
                      description: repo['description'] ?? 'No description',
                      language: repo['language'] ?? 'Unknown',
                    );
                  }),

                const SizedBox(height: 16),
                Divider(color: colors.border),
                const SizedBox(height: 16),

                const LinkedAccounts(),
                const SizedBox(height: 24),
                const SectionTitle(title: 'Settings'),
                const DiscoverableProfileTile(),
                ListTile(
                  leading: const Icon(Icons.bookmark_border),
                  title: const Text('Saved Projects'),
                  onTap: () =>
                      pushWithSavedProjects(context, const SavedScreen()),
                ),
                SettingsToggle(
                  icon: Icons.notifications_none,
                  title: 'Push Notifications',
                  subtitle: _updatingNotifications
                      ? 'Updating settings...'
                      : 'Collaboration requests and updates',
                  value: _pushNotifications,
                  onChanged: _changePushNotifications,
                ),

                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.elevated,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.color_lens_outlined,
                          color: colors.textSecondary,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        'Appearance',
                        style: TextStyle(
                          color: colors.textMain,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        _getThemeName(context),
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        color: colors.textSecondary,
                        size: 16,
                      ),
                      onTap: () {
                        _showThemeDialog(context);
                      },
                    ),
                  ),
                ),
                // ---------------------------

                const SizedBox(height: 16),

                GithubConnectionCard(
                  githubUsername: github,
                  isConnected: github.isNotEmpty,
                ),

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: () {
                    pushWithSavedProjects(
                      context,
                      const RecommendationsScreen(),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome, color: Colors.white),
                  label: const Text(
                    'Get AI Recommendations',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    minimumSize: const Size(double.infinity, 55),
                  ),
                ),

                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: _isSaving
                        ? null
                        : () => context.read<AuthCubit>().signOut(),
                    icon: Icon(Icons.logout, color: colors.error, size: 20),
                    label: Text(
                      'Log Out',
                      style: TextStyle(color: colors.error, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
