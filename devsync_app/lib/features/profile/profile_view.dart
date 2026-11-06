import 'dart:typed_data';

import 'package:devsync/core/services/auth_service.dart';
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
  bool _pushNotifications = true;
  bool _emailNotifications = false;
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
    if (widget.userData['skills'] != null) {
      final newSkills = List<String>.from(widget.userData['skills']);
      if (newSkills.length != _skills.length) {
        setState(() {
          _skills = newSkills;
        });
      }
    }
    if (widget.userData['bio'] != null &&
        _bioController.text != widget.userData['bio']) {
      setState(() {
        _bioController.text = widget.userData['bio'];
      });
    }
  }

  @override
  void dispose() {
    _bioController.dispose();
    _githubController.dispose();
    super.dispose();
  }

  double _calculateCompletion() {
    double completion = 0.0;
    if (widget.userData['displayName'] != null &&
        widget.userData['displayName'].toString().isNotEmpty)
      completion += 0.2;
    if (widget.userData['photoBase64'] != null &&
        widget.userData['photoBase64'].toString().isNotEmpty)
      completion += 0.2;
    if (widget.userData['bio'] != null &&
        widget.userData['bio'].toString().isNotEmpty)
      completion += 0.2;
    if (widget.userData['skills'] != null &&
        (widget.userData['skills'] as List).isNotEmpty)
      completion += 0.2;
    if (widget.userData['githubUsername'] != null &&
        widget.userData['githubUsername'].toString().isNotEmpty)
      completion += 0.2;
    return completion;
  }

  String _generateHintText() {
    List<String> missing = [];
    if (widget.userData['photoBase64'] == null ||
        widget.userData['photoBase64'].toString().isEmpty)
      missing.add('profile photo');
    if (widget.userData['bio'] == null ||
        widget.userData['bio'].toString().isEmpty)
      missing.add('bio');
    if (widget.userData['skills'] == null ||
        (widget.userData['skills'] as List).isEmpty)
      missing.add('skills');
    if (widget.userData['githubUsername'] == null ||
        widget.userData['githubUsername'].toString().isEmpty)
      missing.add('GitHub connection');

    if (missing.isEmpty) return 'Your profile is completely set up!';
    return 'Add ${missing.join(', ')} to reach 100%';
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
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
        maxWidth: 500,
      );
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _pickedImageBytes = bytes;
          _isSaving = true;
        });
        await context.read<ProfileCubit>().uploadProfileImage(bytes);
        setState(() {
          _isSaving = false;
        });
      }
    } catch (e) {
      setState(() => _isSaving = false);
    }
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
    if (_isEditing) {
      setState(() => _isSaving = true);

      String newGithubUsername = _githubController.text.trim();
      String oldGithubUsername = widget.userData['githubUsername'] ?? '';

      // 1. Save current UI state to Firestore (this preserves manual additions/deletions)
      await context.read<ProfileCubit>().saveProfileData(
        bio: _bioController.text.trim(),
        level: _selectedLevel,
        skills: _skills,
      );

      // 2. ONLY fetch from GitHub if the username actually changed
      if (newGithubUsername.isNotEmpty &&
          newGithubUsername != oldGithubUsername) {
        await context.read<ProfileCubit>().fetchAndSaveGithubSkills(
          newGithubUsername,
        );
      }

      setState(() {
        _isEditing = false;
        _isSaving = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully!'),
          backgroundColor: Theme.of(context)
              .extension<DevSyncColors>()!
              .success,
        ),
      );
    } else {
      setState(() => _isEditing = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final name = widget.userData['displayName'] ?? 'Developer';
    final email = widget.userData['email'] ?? 'email@example.com';
    final username = email.split('@')[0];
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
                    'Saving a new username will automatically fetch and update your skills from GitHub.',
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
                  }).toList(),

                const SizedBox(height: 16),
                Divider(color: colors.border),
                const SizedBox(height: 16),

                const SectionTitle(title: 'Settings'),
                SettingsToggle(
                  icon: Icons.notifications_none,
                  title: 'Push Notifications',
                  subtitle: 'Collaboration requests and updates',
                  value: _pushNotifications,
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
                SettingsToggle(
                  icon: Icons.email_outlined,
                  title: 'Email Notifications',
                  subtitle: 'Weekly digest and important alerts',
                  value: _emailNotifications,
                  onChanged: (val) => setState(() => _emailNotifications = val),
                ),

                // --- Theme Selection Tile ---
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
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
                // ---------------------------

                const SizedBox(height: 16),

                GithubConnectionCard(
                  githubUsername: github,
                  isConnected: github.isNotEmpty,
                ),

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RecommendationsScreen(
                          userProfile: {
                            'skills': _skills,
                            'level': _selectedLevel,
                          },
                        ),
                      ),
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
                    onPressed: () => AuthService().signOut(),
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
