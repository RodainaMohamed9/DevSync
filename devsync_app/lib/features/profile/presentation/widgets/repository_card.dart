
import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class RepositoryCard extends StatelessWidget {
  final String name;
  final String description;
  final String language;

  const RepositoryCard({
    super.key,
    required this.name,
    required this.description,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(
        bottom: screenHeight * 0.015,
      ),
      padding: EdgeInsets.all(screenWidth * 0.035),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(screenWidth * 0.03),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: screenWidth * 0.02,
                height: screenWidth * 0.02,
                decoration: BoxDecoration(
                  color: colors.secondary,
                  shape: BoxShape.circle,
                ),
              ),

              SizedBox(width: screenWidth * 0.02),

              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: screenWidth * 0.035,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Text(
                language,
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: screenWidth * 0.03,
                ),
              ),
            ],
          ),

          SizedBox(height: screenHeight * 0.007),

          Padding(
            padding: EdgeInsets.only(
              left: screenWidth * 0.04,
            ),
            child: Text(
              description,
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: screenWidth * 0.03,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
