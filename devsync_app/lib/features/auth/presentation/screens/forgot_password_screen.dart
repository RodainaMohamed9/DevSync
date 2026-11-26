import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devsync/core/theme/app_theme.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    context.read<AuthCubit>().sendPasswordResetEmail(
      _emailController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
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
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthPasswordResetSent) {
            setState(() {
              _emailSent = true;
            });
          }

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
                    const SizedBox(height: 24),

                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _emailSent
                                ? [
                                    colors.success.withValues(alpha: 0.14),
                                    colors.success.withValues(alpha: 0.08),
                                  ]
                                : [
                                    colors.primary.withValues(alpha: 0.12),
                                    colors.secondary.withValues(alpha: 0.12),
                                  ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _emailSent
                              ? Icons.mark_email_read_outlined
                              : Icons.lock_reset,
                          size: 60,
                          color: _emailSent ? colors.success : colors.secondary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    Text(
                      _emailSent ? 'Check your inbox' : 'Forgot Password?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      _emailSent
                          ? 'If an account exists with this '
                                'email, you will receive a '
                                'password reset link.'
                          : 'Enter your email address to '
                                'receive a password reset link.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 32),

                    if (!_emailSent) ...[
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
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 32),

                      Container(
                        height: 56,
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
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Send Reset Link',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ] else ...[
                      Text(
                        _emailController.text.trim(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textMain,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 24),

                      TextButton(
                        onPressed: loading
                            ? null
                            : () {
                                context
                                    .read<AuthCubit>()
                                    .sendPasswordResetEmail(
                                      _emailController.text.trim(),
                                    );
                              },
                        child: Text(
                          'Resend link',
                          style: TextStyle(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      TextButton(
                        onPressed: loading
                            ? null
                            : () {
                                setState(() {
                                  _emailSent = false;
                                });
                              },
                        child: Text(
                          'Use another email',
                          style: TextStyle(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: loading
                          ? null
                          : () {
                              context.read<AuthCubit>().resetState();

                              Navigator.pop(context);
                            },
                      child: Text(
                        'Back to sign in',
                        style: TextStyle(
                          color: colors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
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