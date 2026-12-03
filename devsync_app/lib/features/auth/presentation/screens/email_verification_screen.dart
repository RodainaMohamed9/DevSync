import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devsync/core/theme/app_theme.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class EmailVerificationScreen extends StatelessWidget {
  final String email;

  const EmailVerificationScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final media = MediaQuery.of(context);

    final screenWidth = ResponsiveLayout.metricsOf(context).width;
    final screenHeight = media.size.height;

    final horizontalPadding = (screenWidth * 0.07).clamp(20.0, 36.0);
    final iconSize = (screenWidth * 0.16).clamp(48.0, 68.0);
    final circlePadding = (screenWidth * 0.06).clamp(18.0, 26.0);
    final verticalSpacing = (screenHeight * 0.025).clamp(12.0, 28.0);
    final isSmallScreen = screenHeight < 650;

    return Scaffold(
      backgroundColor: colors.background,
      body: BlocConsumer<AuthCubit, AuthStates>(
        listener: (context, state) {
          if (state is AuthErrorState || state is AuthSuccessState) {
            final message = state is AuthErrorState
                ? state.message
                : (state as AuthSuccessState).message;

            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoadingState;

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalSpacing,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(circlePadding),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.mark_email_unread_outlined,
                          size: iconSize,
                          color: colors.primary,
                        ),
                      ),
                      SizedBox(height: verticalSpacing * 1.2),
                      Text(
                        'Verify your email',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textMain,
                          fontSize: (screenWidth * 0.07).clamp(24.0, 32.0),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: verticalSpacing * 0.6),
                      Text(
                        'Open the verification link sent to:',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: (screenWidth * 0.038).clamp(13.0, 17.0),
                        ),
                      ),
                      SizedBox(height: verticalSpacing * 0.35),
                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.textMain,
                          fontWeight: FontWeight.w600,
                          fontSize: (screenWidth * 0.04).clamp(14.0, 18.0),
                        ),
                      ),
                      SizedBox(height: verticalSpacing * 1.2),
                      SizedBox(
                        width: double.infinity,
                        height:
                            (screenHeight * 0.075).clamp(50.0, 60.0) *
                            MediaQuery.textScalerOf(context)
                                .scale(1)
                                .clamp(1.0, 2.0),
                        child: ElevatedButton(
                          onPressed: loading
                              ? null
                              : () => context
                                    .read<AuthCubit>()
                                    .checkEmailVerification(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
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
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  "I've verified my email",
                                  style: TextStyle(
                                    fontSize: (screenWidth * 0.04).clamp(
                                      14.0,
                                      17.0,
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 8 : 16),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => context
                                  .read<AuthCubit>()
                                  .resendVerificationEmail(),
                        child: Text(
                          'Resend verification email',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: (screenWidth * 0.037).clamp(13.0, 16.0),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => context.read<AuthCubit>().signOut(),
                        child: Text(
                          'Back to sign in',
                          style: TextStyle(
                            fontSize: (screenWidth * 0.037).clamp(13.0, 16.0),
                          ),
                        ),
                      ),
                    ],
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
