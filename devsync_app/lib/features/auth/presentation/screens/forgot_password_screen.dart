import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';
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
    final media = MediaQuery.of(context);

    final screenWidth = ResponsiveLayout.metricsOf(context).width;
    final screenHeight = media.size.height;

    final horizontalPadding = (screenWidth * 0.07).clamp(20.0, 36.0);
    final verticalSpacing = (screenHeight * 0.025).clamp(12.0, 28.0);
    final iconSize = (screenWidth * 0.15).clamp(48.0, 64.0);
    final circlePadding = (screenWidth * 0.06).clamp(18.0, 26.0);
    final isSmallScreen = screenHeight < 650;

    final brandGradient = LinearGradient(
      colors: [colors.primary, colors.secondary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: colors.background,

      body: BlocConsumer<AuthCubit, AuthStates>(
        listener: (context, state) {
          if (state is AuthPasswordResetSentState) {
            setState(() {
              _emailSent = true;
            });
          }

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
                horizontal: horizontalPadding,
                vertical: verticalSpacing,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: isSmallScreen ? 8 : 16),
                        Center(
                          child: Container(
                            padding: EdgeInsets.all(circlePadding),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _emailSent
                                    ? [
                                        colors.success.withValues(alpha: 0.14),
                                        colors.success.withValues(alpha: 0.08),
                                      ]
                                    : [
                                        colors.primary.withValues(alpha: 0.12),
                                        colors.secondary.withValues(
                                          alpha: 0.12,
                                        ),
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
                              size: iconSize,
                              color: _emailSent
                                  ? colors.success
                                  : colors.secondary,
                            ),
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 1.2),
                        Text(
                          _emailSent ? 'Check your inbox' : 'Forgot Password?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.textMain,
                            fontSize: (screenWidth * 0.07).clamp(23.0, 32.0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 0.5),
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
                            fontSize: (screenWidth * 0.038).clamp(13.0, 17.0),
                          ),
                        ),
                        SizedBox(height: verticalSpacing * 1.2),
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
                          SizedBox(height: verticalSpacing * 1.2),
                          Container(
                            height:
                                (screenHeight * 0.075).clamp(50.0, 60.0) *
                                MediaQuery.textScalerOf(context)
                                    .scale(1)
                                    .clamp(1.0, 2.0),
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
                                      'Send Reset Link',
                                      style: TextStyle(
                                        fontSize: (screenWidth * 0.04).clamp(
                                          14.0,
                                          18.0,
                                        ),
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
                              fontSize: (screenWidth * 0.04).clamp(14.0, 18.0),
                            ),
                          ),
                          SizedBox(height: verticalSpacing),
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
                                fontSize: (screenWidth * 0.037).clamp(
                                  13.0,
                                  16.0,
                                ),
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
                                fontSize: (screenWidth * 0.037).clamp(
                                  13.0,
                                  16.0,
                                ),
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: verticalSpacing * 0.6),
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
                              fontSize: (screenWidth * 0.037).clamp(13.0, 16.0),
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
