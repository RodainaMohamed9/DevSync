import 'package:devsync/core/localization/tr_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/network/api_client.dart';
import '../../../../projects/data/models/github_project_model.dart';

class SkillPracticeProjects extends StatefulWidget {
  final String skill;
  const SkillPracticeProjects({super.key, required this.skill});
  @override
  State<SkillPracticeProjects> createState() => _SkillPracticeProjectsState();
}

class _SkillPracticeProjectsState extends State<SkillPracticeProjects> {
  Future<List<GithubProjectModel>>? _request;

  Future<List<GithubProjectModel>> _load() async {
    final skill = widget.skill.trim();
    final result = await ApiClient().post(
      '/api/github/discover',
      body: {
        'skills': [skill.length > 50 ? skill.substring(0, 50) : skill],
        'limit': 5,
      },
    );
    final projects = result['projects'];
    if (projects is! List) {
      throw const FormatException('Invalid project response');
    }
    return projects
        .whereType<Map>()
        .map(
          (item) =>
              GithubProjectModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .where((project) => project.isValid)
        .toList(growable: false);
  }

  void _search() => setState(() {
    _request = _load();
  });

  Future<void> _open(GithubProjectModel project) async {
    try {
      if (await launchUrl(
        Uri.parse(project.repositoryUrl),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open repository.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 16),
      Text('Learn by building', style: Theme.of(context).textTheme.titleMedium),
      const Text(
        'Explore public repositories related to this skill. Review their README and contribution guidelines.',
      ),
      if (_request == null)
        OutlinedButton.icon(
          onPressed: _search,
          icon: const Icon(Icons.code),
          label: const Text('Find practice projects'),
        )
      else
        FutureBuilder<List<GithubProjectModel>>(
          future: _request,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) {
              return TextButton(
                onPressed: _search,
                child: const Text('Could not load projects. Retry'),
              );
            }
            final projects = snapshot.data ?? const <GithubProjectModel>[];
            if (projects.isEmpty) {
              return const Text(
                'No matching public repositories found. Try GitHub search below.',
              );
            }
            return Column(
              children: [
                for (final project in projects)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(
                      project.fullName.isEmpty
                          ? project.title
                          : project.fullName,
                    ),
                    subtitle: Text(
                      '${project.language} · ${project.stars} stars · ${project.openIssues} open issues',
                    ),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () => _open(project),
                  ),
              ],
            );
          },
        ),
    ],
  );
}
