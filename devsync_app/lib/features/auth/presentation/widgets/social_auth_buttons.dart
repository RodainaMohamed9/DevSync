
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:devsync/core/theme/app_theme.dart';

import '../cubit/auth_cubit.dart';

class SocialAuthButtons extends StatelessWidget {
  final bool isLoading;

  const SocialAuthButtons({super.key, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final cubit = context.read<AuthCubit>();

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: colors.border)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.04,
              ),
              child: Text(
                'OR CONTINUE WITH',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: screenWidth * 0.03,
                  fontWeight: FontWeight.w600,
                  letterSpacing: screenWidth * 0.003,
                ),
              ),
            ),
            Expanded(child: Divider(color: colors.border)),
          ],
        ),

        SizedBox(height: screenHeight * 0.03),

        Row(
          children: [
            Expanded(
              child: _SocialButton(
                label: 'Google',
                icon: FontAwesomeIcons.google,
                onPressed: isLoading ? null : () => cubit.signInWithGoogle(),
              ),
            ),
            SizedBox(width: screenWidth * 0.04),
            Expanded(
              child: _SocialButton(
                label: 'GitHub',
                icon: FontAwesomeIcons.github,
                onPressed: isLoading ? null : () => cubit.signInWithGithub(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final FaIconData icon;
  final VoidCallback? onPressed;

  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: FaIcon(
        icon,
        size: screenWidth * 0.05,
        color: colors.textMain,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: screenWidth * 0.037,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.textMain,
        disabledForegroundColor: colors.textSecondary,
        backgroundColor: colors.surface,
        minimumSize: Size(0, screenHeight * 0.068),
        side: BorderSide(color: colors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(screenWidth * 0.04),
        ),
      ),
    );
  }
}
