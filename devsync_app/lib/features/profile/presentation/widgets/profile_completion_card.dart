
import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class ProfileCompletionCard extends StatelessWidget {
  final double percentage;
  final String hintText;

  const ProfileCompletionCard({
    super.key,
    required this.percentage,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile Completion',
                style: TextStyle(
                  color: colors.textMain,
                  fontWeight: FontWeight.bold,
                  fontSize: screenWidth * 0.0375,
                ),
              ),
              Text(
                '${(percentage * 100).toInt()}%',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: screenWidth * 0.0375,
                ),
              ),
            ],
          ),

          SizedBox(height: screenHeight * 0.015),

          ClipRRect(
            borderRadius: BorderRadius.circular(screenWidth * 0.02),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: colors.elevated,
              minHeight: screenHeight * 0.01,
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),

          SizedBox(height: screenHeight * 0.015),

          Text(
            hintText,
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: screenWidth * 0.0325,
            ),
          ),
        ],
      ),
    );
  }
}
