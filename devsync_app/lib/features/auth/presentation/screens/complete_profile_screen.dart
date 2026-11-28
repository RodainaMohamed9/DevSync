
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';

import '../../data/models/user_model.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_text_field.dart';

class CompleteProfileScreen extends StatefulWidget {
  final UserModel user;

  const CompleteProfileScreen({super.key, required this.user});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _githubController;

  bool get _needsName => widget.user.name.trim().isEmpty;
  bool get _needsUsername => widget.user.username.trim().isEmpty;
  bool get _needsGithub => widget.user.githubUsername.trim().isEmpty;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _usernameController = TextEditingController(text: widget.user.username);
    _githubController = TextEditingController(text: widget.user.githubUsername);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _githubController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    context.read<AuthCubit>().completeProfile(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      githubUsername: _githubController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final screenHeight = media.size.height;

    final horizontalPadding = screenWidth * 0.07;
    final verticalSpacing = screenHeight * 0.025;
    final avatarRadius = screenWidth * 0.12;
    final isSmallScreen = screenHeight < 700;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: colors.background,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: screenWidth * 0.09,
              height: screenWidth * 0.09,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(screenWidth * 0.025),
                gradient: LinearGradient(
                  colors: [colors.primary, colors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                Icons.code,
                color: Colors.white,
                size: screenWidth * 0.05,
              ),
            ),
            SizedBox(width: screenWidth * 0.03),
            Text(
              'Complete Profile',
              style: TextStyle(
                color: colors.textMain,
                fontWeight: FontWeight.bold,
                fontSize: (screenWidth * 0.05).clamp(17.0, 21.0),
              ),
            ),
          ],
        ),
      ),
      body: BlocConsumer<AuthCubit, AuthStates>(
        listener: (context, state) {
          if (state is AuthErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoadingState;

          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding.clamp(20.0, 36.0),
                vertical: verticalSpacing.clamp(12.0, 24.0),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: isSmallScreen ? 8 : 16),
                        Center(
                          child: Container(
                            padding: EdgeInsets.all(screenWidth * 0.008),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [colors.primary, colors.secondary],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: avatarRadius.clamp(38.0, 54.0),
                              backgroundColor: colors.surface,
                              foregroundImage: widget.user.photoUrl.isNotEmpty
                                  ? NetworkImage(widget.user.photoUrl)
                                  : null,
                              child: Icon(
                                Icons.person_outline,
                                color: colors.primary,
                                size: (avatarRadius * 0.85).clamp(30.0, 46.0),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: verticalSpacing),
                        Text(
                          widget.user.name.isNotEmpty
                              ? 'Welcome, ${widget.user.name}!'
                              : 'Welcome to DevSync!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.textMain,
                            fontSize: (screenWidth * 0.065).clamp(22.0, 30.0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.012),
                        Text(
                          'Complete your profile to start '
                              'your developer journey.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: (screenWidth * 0.038).clamp(13.0, 17.0),
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 1.3),
                        if (widget.user.email.isNotEmpty) ...[
                          Container(
                            padding: EdgeInsets.all(
                              (screenWidth * 0.04).clamp(12.0, 20.0),
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: colors.border),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  color: colors.secondary,
                                  size: screenWidth * 0.055,
                                ),
                                SizedBox(width: screenWidth * 0.03),
                                Expanded(
                                  child: Text(
                                    widget.user.email,
                                    style: TextStyle(
                                      color: colors.textMain,
                                      fontWeight: FontWeight.w500,
                                      fontSize: (screenWidth * 0.037)
                                          .clamp(13.0, 16.0),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: verticalSpacing),
                        ],
                        if (_needsName) ...[
                          AuthTextField(
                            controller: _nameController,
                            label: 'FULL NAME',
                            hint: 'John Doe',
                            icon: Icons.person_outline,
                            validator: _validateRequired,
                          ),
                          SizedBox(height: verticalSpacing * 0.85),
                        ],
                        if (_needsUsername) ...[
                          AuthTextField(
                            controller: _usernameController,
                            label: 'USERNAME',
                            hint: 'johndoe',
                            icon: Icons.alternate_email,
                            validator: _validateRequired,
                          ),
                          SizedBox(height: verticalSpacing * 0.85),
                        ],
                        if (_needsGithub) ...[
                          AuthTextField(
                            controller: _githubController,
                            label: 'GITHUB USERNAME',
                            hint: 'Your GitHub username',
                            icon: Icons.code,
                            validator: _validateRequired,
                          ),
                          SizedBox(height: verticalSpacing * 0.85),
                        ],
                        SizedBox(height: verticalSpacing * 0.7),
                        Container(
                          height: (screenHeight * 0.075).clamp(50.0, 60.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [colors.primary, colors.secondary],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: loading
                                ? SizedBox(
                              width: screenWidth * 0.06,
                              height: screenWidth * 0.06,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                                : Text(
                              'Finish Setup',
                              style: TextStyle(
                                fontSize: (screenWidth * 0.04)
                                    .clamp(14.0, 18.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 0.7),
                        TextButton(
                          onPressed: loading
                              ? null
                              : () => context.read<AuthCubit>().signOut(),
                          child: Text(
                            'Back to sign in',
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: (screenWidth * 0.037)
                                  .clamp(13.0, 16.0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
