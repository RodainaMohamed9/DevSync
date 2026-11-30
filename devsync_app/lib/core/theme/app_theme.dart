import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class DevSyncColors extends ThemeExtension<DevSyncColors> {
  final Color background;
  final Color surface;
  final Color elevated;
  final Color border;
  final Color textMain;
  final Color textSecondary;
  final Color primary;
  final Color secondary;
  final Color success;
  final Color warning;
  final Color error;

  const DevSyncColors({
    required this.background,
    required this.surface,
    required this.elevated,
    required this.border,
    required this.textMain,
    required this.textSecondary,
    required this.primary,
    required this.secondary,
    required this.success,
    required this.warning,
    required this.error,
  });

  @override
  ThemeExtension<DevSyncColors> copyWith({
    Color? background,
    Color? surface,
    Color? elevated,
    Color? border,
    Color? textMain,
    Color? textSecondary,
    Color? primary,
    Color? secondary,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return DevSyncColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      border: border ?? this.border,
      textMain: textMain ?? this.textMain,
      textSecondary: textSecondary ?? this.textSecondary,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  @override
  ThemeExtension<DevSyncColors> lerp(
    ThemeExtension<DevSyncColors>? other,
    double t,
  ) {
    if (other is! DevSyncColors) return this;
    return DevSyncColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textMain: Color.lerp(textMain, other.textMain, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

class AppTheme {
  static final String _fontFamily = GoogleFonts.inter().fontFamily!;

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.darkBackground,
      fontFamily: _fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryViolet,
        secondary: AppColors.electricBlue,
        surface: AppColors.darkSurface,
        error: AppColors.error,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.darkTextMain,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: AppColors.darkTextMain,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: AppColors.darkTextMain, fontSize: 16),
        bodyMedium: TextStyle(color: AppColors.darkTextSecondary, fontSize: 14),
      ),
      extensions: const [
        DevSyncColors(
          background: AppColors.darkBackground,
          surface: AppColors.darkSurface,
          elevated: AppColors.darkElevated,
          border: AppColors.darkBorder,
          textMain: AppColors.darkTextMain,
          textSecondary: AppColors.darkTextSecondary,
          primary: AppColors.primaryViolet,
          secondary: AppColors.electricBlue,
          success: AppColors.success,
          warning: AppColors.warning,
          error: AppColors.error,
        ),
      ],
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.lightBackground,
      fontFamily: _fontFamily,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryVioletLight,
        secondary: AppColors.electricBlueLight,
        surface: AppColors.lightSurface,
        error: AppColors.errorLight,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.lightTextMain,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: AppColors.lightTextMain,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: AppColors.lightTextMain, fontSize: 16),
        bodyMedium: TextStyle(
          color: AppColors.lightTextSecondary,
          fontSize: 14,
        ),
      ),
      extensions: const [
        DevSyncColors(
          background: AppColors.lightBackground,
          surface: AppColors.lightSurface,
          elevated: AppColors.lightElevated,
          border: AppColors.lightBorder,
          textMain: AppColors.lightTextMain,
          textSecondary: AppColors.lightTextSecondary,
          primary: AppColors.primaryVioletLight,
          secondary: AppColors.electricBlueLight,
          success: AppColors.successLight,
          warning: AppColors.warningLight,
          error: AppColors.errorLight,
        ),
      ],
    );
  }
}
