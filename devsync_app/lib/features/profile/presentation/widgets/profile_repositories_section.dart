import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'repository_card.dart';

class ProfileRepositoriesSection extends StatelessWidget {
  final List<dynamic> repositories;
  const ProfileRepositoriesSection({super.key, required this.repositories});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: colors.border),

        SizedBox(height: screenHeight * 0.02),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Selected repositories',
              style: TextStyle(
                color: colors.textMain,
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                Icon(
                  Icons.code,
                  size: screenWidth * 0.035,
                  color: colors.textSecondary,
                ),
                SizedBox(width: screenWidth * 0.01),
                Text(
                  'GITHUB',
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: screenWidth * 0.025,
                    letterSpacing: screenWidth * 0.003,
                  ),
                ),
              ],
            ),
          ],
        ),

        SizedBox(height: screenHeight * 0.015),

        if (repositories.isEmpty)
          Text(
            'No public repositories found or GitHub not connected.',
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: screenWidth * 0.033,
            ),
          )
        else
          ...repositories.map((repo) {
            return RepositoryCard(
              name: repo['name'] ?? 'Unknown',
              description: repo['description'] ?? 'No description',
              language: repo['language'] ?? 'Unknown',
            );
          }),

        SizedBox(height: screenHeight * 0.02),

        Divider(color: colors.border),

        SizedBox(height: screenHeight * 0.02),
      ],
    );
  }
}
