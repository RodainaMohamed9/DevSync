
import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.only(
        bottom: screenHeight * 0.015,
        top: screenHeight * 0.03,
      ),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: colors.textSecondary,
          fontSize: screenWidth * 0.03,
          fontWeight: FontWeight.bold,
          letterSpacing: screenWidth * 0.003,
        ),
      ),
    );
  }
}
