import 'package:flutter/material.dart';
import 'package:devsync/core/theme/app_theme.dart';

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: screenWidth * 0.03,
            fontWeight: FontWeight.w700,
            letterSpacing: screenWidth * 0.004,
          ),
        ),

        SizedBox(height: screenHeight * 0.01),

        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(
            color: colors.textMain,
            fontSize: screenWidth * 0.04,
            fontWeight: FontWeight.w500,
          ),
          cursorColor: colors.primary,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: colors.textSecondary.withValues(alpha: 0.4),
              fontSize: screenWidth * 0.037,
            ),
            prefixIcon: Icon(
              icon,
              color: colors.textSecondary,
              size: screenWidth * 0.058,
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: colors.surface,
            contentPadding: EdgeInsets.symmetric(
              vertical: screenHeight * 0.023,
              horizontal: screenWidth * 0.04,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.04),
              borderSide: BorderSide(color: colors.border, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.04),
              borderSide: BorderSide(color: colors.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.04),
              borderSide: BorderSide(color: colors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.04),
              borderSide: BorderSide(color: colors.error, width: 1),
            ),
          ),
        ),
      ],
    );
  }
}
