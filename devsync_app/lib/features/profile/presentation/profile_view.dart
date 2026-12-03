import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/features/profile/presentation/widgets/profile_completion_card.dart';
import 'package:devsync/features/profile/presentation/widgets/profile_header.dart';

import 'dart:typed_data';

import 'package:devsync/core/services/notification_service.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/cubit/theme_cubit.dart';
import 'cubit/profile_cubit.dart';
import 'widgets/bio_section.dart';
import 'widgets/experience_level_section.dart';

import 'widgets/profile_edit_button.dart';

import 'widgets/profile_data_notice.dart';

import 'widgets/profile_skills_editor.dart';
import 'widgets/profile_repositories_section.dart';
import 'widgets/profile_settings_section.dart';
import 'widgets/profile_add_skill_dialog.dart';

part 'profile_theme_dialog.dart';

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
      if (mounted) {
        setState(() => _updatingNotifications = false);
      }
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
      if (mounted) {
        _showSaveError('Unable to select image.');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSaveError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showAddSkillDialog() {
    showProfileAddSkillDialog(context, (skill) {
      if (mounted) setState(() => _skills.add(skill));
    });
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

    final screenWidth = ResponsiveLayout.metricsOf(context).width;

    final name = widget.userData['displayName'] ?? 'Developer';
    final username = widget.userData['username']?.toString() ?? '';
    final github = widget.userData['githubUsername'] ?? '';
    final String? dbPhotoBase64 = widget.userData['photoBase64'];

    return Scaffold(
      backgroundColor: colors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(screenWidth * 0.06),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Your profile',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    ProfileEditButton(
                      isSaving: _isSaving,
                      isEditing: _isEditing,
                      onSave: _handleSave,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ProfileHeader(
                  name: name,
                  username: username,
                  githubUsername: github.isNotEmpty ? github : 'Not Connected',
                  bio: _isEditing ? '' : _bioController.text,
                  level: _selectedLevel,
                  imageBytes: _pickedImageBytes,
                  dbPhotoBase64: dbPhotoBase64,
                  onImageTap: _pickImage,
                  isEditing: _isEditing,
                  photoUrl: widget.userData['photoUrl']?.toString(),
                ),

                const SizedBox(height: 12),

                ProfileCompletionCard(
                  percentage: _calculateCompletion(),
                  hintText: _generateHintText(),
                ),

                const SizedBox(height: 10),

                if (_isEditing) const ProfileDataNotice(),

                if (_isEditing)
                  BioSection(isEditing: _isEditing, controller: _bioController),

                if (_isEditing)
                  ExperienceLevelSection(
                    isEditing: _isEditing,
                    selectedLevel: _selectedLevel,
                    onChanged: (val) {
                      setState(() => _selectedLevel = val!);
                    },
                  ),

                ProfileSkillsEditor(
                  isEditing: _isEditing,
                  githubController: _githubController,
                  skills: _skills,
                  onAddSkill: _showAddSkillDialog,
                  onRemoveSkill: (skill) =>
                      setState(() => _skills.remove(skill)),
                ),
                ProfileRepositoriesSection(githubUsername: github.toString()),
                ProfileSettingsSection(
                  updatingNotifications: _updatingNotifications,
                  pushNotifications: _pushNotifications,
                  onNotificationsChanged: _changePushNotifications,
                  themeName: _getThemeName(context),
                  onThemeTap: () => _showThemeDialog(context),
                  github: github,
                  isSaving: _isSaving,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
