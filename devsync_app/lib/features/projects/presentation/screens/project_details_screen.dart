import 'package:devsync/features/requests/presention/widgets/send_request_button.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

import '../../../saved/widgets/save_project_button.dart';

import '../../data/models/discovery_project.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final DiscoveryProject project;

  const ProjectDetailsScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Project Details'),
        actions: [SaveProjectButton(project: project)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    avatar: Icon(
                      project.isExternal ? Icons.code : Icons.groups_outlined,
                      size: 18,
                    ),
                    label: Text(
                      project.isExternal ? 'GitHub Project' : 'DevSync Project',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    project.title,
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    project.ownerName,
                    style: TextStyle(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('About the project'),
                  const SizedBox(height: 8),
                  Text(
                    project.description.isEmpty
                        ? 'No description provided.'
                        : project.description,
                    style: TextStyle(color: colors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                    project.isExternal
                        ? 'Repository languages & topics'
                        : 'Required skills',
                  ),
                  const SizedBox(height: 12),
                  if (project.requiredSkills.isEmpty)
                    const Text('No skills listed.')
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: project.requiredSkills
                          .map((skill) => Chip(label: Text(skill)))
                          .toList(),
                    ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Project information'),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Difficulty'),
                    subtitle: Text(project.difficulty),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Contribution type'),
                    subtitle: Text(project.contributionType),
                  ),
                  if (project.isExternal) ...[
                    if (project.stars != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.star_border),
                        title: const Text('Stars'),
                        trailing: Text('${project.stars}'),
                      ),
                    if (project.forks != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Forks'),
                        trailing: Text('${project.forks}'),
                      ),
                    if (project.license != null)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('License'),
                        subtitle: Text(project.license!),
                      ),
                  ],
                  if (project.repositoryUrl.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const _SectionTitle('Repository'),
                    const SizedBox(height: 8),
                    SelectableText(project.repositoryUrl),
                  ],
                  if (project.isExternal && project.issuesUrl != null) ...[
                    const SizedBox(height: 16),
                    const _SectionTitle('GitHub Issues'),
                    const SizedBox(height: 8),
                    SelectableText(project.issuesUrl!),
                  ],
                  const SizedBox(height: 32),
                  SendRequestButton(
                    key: ValueKey(project.uniqueKey),
                    project: project,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}
