
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devsync/core/theme/app_theme.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/social_auth_buttons.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _githubController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _githubController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    context.read<AuthCubit>().signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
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

    final horizontalPadding = (screenWidth * 0.07).clamp(20.0, 36.0);
    final verticalPadding = (screenHeight * 0.02).clamp(12.0, 24.0);
    final verticalSpacing = (screenHeight * 0.025).clamp(12.0, 24.0);
    final isSmallScreen = screenHeight < 700;

    final brandGradient = LinearGradient(
      colors: [colors.primary, colors.secondary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: colors.textMain),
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

          final authenticated = FirebaseAuth.instance.currentUser != null;

          if (authenticated &&
              (state is AuthSuccessState ||
                  state is AuthProfileIncompleteState ||
                  state is AuthVerificationRequiredState)) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoadingState;

          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: (screenWidth * 0.16).clamp(54.0, 68.0),
                          height: (screenWidth * 0.16).clamp(54.0, 68.0),
                          decoration: BoxDecoration(
                            gradient: brandGradient,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            Icons.code,
                            color: Colors.white,
                            size: (screenWidth * 0.08).clamp(26.0, 34.0),
                          ),
                        ),
                        SizedBox(height: verticalSpacing),
                        Text(
                          'Create account.',
                          style: TextStyle(
                            color: colors.textMain,
                            fontSize: (screenWidth * 0.08).clamp(27.0, 36.0),
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 0.5),
                        Text(
                          'Join DevSync and find your '
                              'next collaboration.',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: (screenWidth * 0.04).clamp(14.0, 17.0),
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 1.3),
                        AuthTextField(
                          controller: _nameController,
                          label: 'FULL NAME',
                          hint: 'John Doe',
                          icon: Icons.person_outline,
                          validator: _required,
                        ),
                        SizedBox(height: verticalSpacing * 0.8),
                        AuthTextField(
                          controller: _usernameController,
                          label: 'USERNAME',
                          hint: 'johndoe',
                          icon: Icons.alternate_email,
                          validator: (value) {
                            final username = value?.trim() ?? '';

                            if (!RegExp(r'^[a-zA-Z0-9_.-]{3,30}$')
                                .hasMatch(username)) {
                              return 'Enter a valid username '
                                  '(3-30 characters)';
                            }

                            return null;
                          },
                        ),
                        SizedBox(height: verticalSpacing * 0.8),
                        AuthTextField(
                          controller: _githubController,
                          label: 'GITHUB USERNAME',
                          hint: 'Your GitHub username',
                          icon: Icons.code,
                          validator: _required,
                        ),
                        SizedBox(height: verticalSpacing * 0.8),
                        AuthTextField(
                          controller: _emailController,
                          label: 'EMAIL ADDRESS',
                          hint: 'you@example.com',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            final email = value?.trim() ?? '';

                            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)) {
                              return 'Invalid email address';
                            }

                            return null;
                          },
                        ),
                        SizedBox(height: verticalSpacing * 0.8),
                        AuthTextField(
                          controller: _passwordController,
                          label: 'PASSWORD',
                          hint: 'At least 8 characters',
                          icon: Icons.lock_outline,
                          isPassword: _obscurePassword,
                          validator: (value) {
                            if ((value ?? '').length < 8) {
                              return 'Use at least 8 characters';
                            }

                            return null;
                          },
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: colors.textSecondary,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 0.8),
                        AuthTextField(
                          controller: _confirmPasswordController,
                          label: 'CONFIRM PASSWORD',
                          hint: 'Repeat your password',
                          icon: Icons.lock_outline,
                          isPassword: _obscureConfirmPassword,
                          validator: (value) {
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }

                            return null;
                          },
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: colors.textSecondary,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                !_obscureConfirmPassword;
                              });
                            },
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 1.3),
                        Container(
                          width: double.infinity,
                          height: (screenHeight * 0.075).clamp(50.0, 60.0),
                          decoration: BoxDecoration(
                            gradient: loading ? null : brandGradient,
                            color: loading
                                ? colors.primary.withValues(alpha: 0.5)
                                : null,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ElevatedButton(
                            onPressed: loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              elevation: 0,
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
                              'Create Account',
                              style: TextStyle(
                                fontSize: (screenWidth * 0.04)
                                    .clamp(14.0, 18.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 1.2),
                        SocialAuthButtons(isLoading: loading),
                        SizedBox(height: isSmallScreen ? 12 : 24),
                        Center(
                          child: TextButton(
                            onPressed: loading
                                ? null
                                : () => Navigator.pop(context),
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  color: colors.textSecondary,
                                  fontSize: (screenWidth * 0.035)
                                      .clamp(12.0, 15.0),
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Already have an account? ',
                                  ),
                                  TextSpan(
                                    text: 'Sign in',
                                    style: TextStyle(
                                      color: colors.secondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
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
