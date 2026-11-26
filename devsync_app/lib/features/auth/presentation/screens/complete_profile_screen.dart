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
    if (!_formKey.currentState!.validate()) {
      return;
    }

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

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: colors.background,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                gradient: LinearGradient(
                  colors: [colors.primary, colors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(Icons.code, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              'Complete Profile',
              style: TextStyle(
                color: colors.textMain,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoading;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),

                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [colors.primary, colors.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 46,
                          backgroundColor: colors.surface,
                          foregroundImage: widget.user.photoUrl.isNotEmpty
                              ? NetworkImage(widget.user.photoUrl)
                              : null,
                          child: Icon(
                            Icons.person_outline,
                            color: colors.primary,
                            size: 40,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      widget.user.name.isNotEmpty
                          ? 'Welcome, ${widget.user.name}!'
                          : 'Welcome to DevSync!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Complete your profile to start '
                      'your developer journey.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 32),

                    if (widget.user.email.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.email_outlined, color: colors.secondary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.user.email,
                                style: TextStyle(
                                  color: colors.textMain,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    if (_needsName) ...[
                      AuthTextField(
                        controller: _nameController,
                        label: 'FULL NAME',
                        hint: 'John Doe',
                        icon: Icons.person_outline,
                        validator: _validateRequired,
                      ),
                      const SizedBox(height: 20),
                    ],

                    if (_needsUsername) ...[
                      AuthTextField(
                        controller: _usernameController,
                        label: 'USERNAME',
                        hint: 'johndoe',
                        icon: Icons.alternate_email,
                        validator: _validateRequired,
                      ),
                      const SizedBox(height: 20),
                    ],

                    if (_needsGithub) ...[
                      AuthTextField(
                        controller: _githubController,
                        label: 'GITHUB USERNAME',
                        hint: 'Your GitHub username',
                        icon: Icons.code,
                        validator: _validateRequired,
                      ),
                      const SizedBox(height: 20),
                    ],

                    const SizedBox(height: 16),

                    Container(
                      height: 56,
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
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Finish Setup',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: loading
                          ? null
                          : () => context.read<AuthCubit>().signOut(),
                      child: Text(
                        'Back to sign in',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}