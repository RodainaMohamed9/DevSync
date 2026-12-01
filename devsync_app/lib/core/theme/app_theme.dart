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
  static ThemeData get lightTheme => _build(false);
  static ThemeData get darkTheme => _build(true);

  static ThemeData _build(bool dark) {
    final c = dark
        ? const DevSyncColors(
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
          )
        : const DevSyncColors(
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
          );
    final brightness = dark ? Brightness.dark : Brightness.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.primary,
          brightness: brightness,
        ).copyWith(
          primary: c.primary,
          onPrimary: dark ? AppColors.darkBackground : Colors.white,
          secondary: c.secondary,
          surface: c.surface,
          onSurface: c.textMain,
          onSurfaceVariant: c.textSecondary,
          outline: c.border,
          error: c.error,
          primaryContainer: c.elevated,
          onPrimaryContainer: c.textMain,
          surfaceContainerHighest: c.elevated,
        );
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c.border),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: _fontFamily,
    );
    return base.copyWith(
      scaffoldBackgroundColor: c.background,
      extensions: [c],
      textTheme: base.textTheme
          .apply(bodyColor: c.textMain, displayColor: c.textMain)
          .copyWith(
            headlineLarge: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
              color: c.textMain,
            ),
            headlineMedium: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 27,
              fontWeight: FontWeight.w700,
              letterSpacing: -.7,
              color: c.textMain,
            ),
            headlineSmall: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -.4,
              color: c.textMain,
            ),
            titleMedium: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: c.textMain,
            ),
            bodyMedium: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 14,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
      appBarTheme: AppBarThemeData(
        toolbarHeight: 56,
        titleTextStyle: TextStyle(
          fontFamily: _fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: c.textMain,
        ),
        backgroundColor: c.background,
        foregroundColor: c.textMain,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.border),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surface,
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: BorderSide(color: c.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          side: BorderSide(color: c.border),
          minimumSize: const Size(0, 48),
          foregroundColor: c.textMain,
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.success,
        linearTrackColor: c.elevated,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}
