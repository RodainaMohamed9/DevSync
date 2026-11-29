import 'package:flutter/material.dart';

import 'profile_expandable_section.dart';
import 'repository_card.dart';

class ProfileRepositoriesSection extends StatelessWidget {
  final List<dynamic> repositories;
  const ProfileRepositoriesSection({super.key, required this.repositories});

  @override
  Widget build(BuildContext context) {
    return ProfileExpandableSection(
      title: 'Repositories',
      subtitle: '${repositories.length} selected public repositories',
      icon: Icons.code,
      children: [
        if (repositories.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('No public repositories found.'),
          )
        else
          ...repositories.map(
            (repo) => RepositoryCard(
              name: repo['name'] ?? 'Unknown',
              description: repo['description'] ?? 'No description',
              language: repo['language'] ?? 'Unknown',
            ),
          ),
      ],
    );
  }
}
