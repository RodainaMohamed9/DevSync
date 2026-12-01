import 'package:flutter/material.dart';

class AppColors {
  // --- DARK THEME COLORS ---
  static const Color darkBackground = Color(0xFF11161D);
  static const Color darkSurface = Color(0xFF191F28);
  static const Color darkElevated = Color(0xFF242B35);
  static const Color darkBorder = Color(0xFF303946);

  static const Color darkTextMain = Color(0xFFF1F4F8);
  static const Color darkTextSecondary = Color(0xFFA5ADBB);

  // --- LIGHT THEME COLORS ---
  static const Color lightBackground = Color(0xFFF5F6F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEFF2F6);
  static const Color lightBorder = Color(0xFFE1E5EB);

  static const Color lightTextMain = Color(0xFF172033);
  static const Color lightTextSecondary = Color(0xFF526174);

  // --- BRAND COLORS (legacy names retained for compatibility) ---
  static const Color primaryViolet = Color(0xFF829CFF);
  static const Color primaryVioletLight = Color(0xFF345DE7); // For light theme
  static const Color electricBlue = Color(0xFF48C7AB);
  static const Color electricBlueLight = Color(0xFF087B6C); // For light theme

  // --- STATUS COLORS (Shared) ---
  static const Color success = Color(0xFF48C7AB);
  static const Color successLight = Color(0xFF087B6C);
  static const Color warning = Color(0xFFFBBF24);
  static const Color warningLight = Color(0xFFB7791F);
  static const Color error = Color(0xFFF87171);
  static const Color errorLight = Color(0xFFDC4545);
}
