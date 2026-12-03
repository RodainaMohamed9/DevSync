import 'package:devsync/core/localization/tr_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/skill_graph.dart';
import '../growth_resources.dart';
import 'skill_practice_projects.dart';

class SkillDetails extends StatelessWidget {
  final SavedSkillGraph saved;
  final SkillNode node;
  final bool busy;
  final ValueChanged<int> onToggle;
  const SkillDetails({
    super.key,
    required this.saved,
    required this.node,
    required this.busy,
    required this.onToggle,
  });
  @override
  Widget build(BuildContext context) {
    final available = saved.isAvailable(node);
    final completed = saved.completed[node.id] ?? <int>{};
    Future<void> open(Uri uri) async {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {}
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open resource.')),
        );
      }
    }

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(24),
      children: [
        Text(node.skill, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(node.reason),
        if (!available) ...[
          const SizedBox(height: 12),
          const Text('Complete prerequisites first:'),
          for (final id in node.dependencies)
            Text(saved.graph.nodes.firstWhere((n) => n.id == id).skill),
        ],
        const SizedBox(height: 20),
        Text(
          'Learning objectives',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (var i = 0; i < node.objectives.length; i++)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(node.objectives[i]),
            value: completed.contains(i),
            onChanged: busy || !available ? null : (_) => onToggle(i),
          ),
        const Divider(),
        Text(
          'Hands-on challenge',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(node.task),
        const SizedBox(height: 20),
        Text(
          'Learning resources',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.menu_book_outlined),
          title: const Text('Documentation or search'),
          trailing: const Icon(Icons.open_in_new),
          onTap: () => open(GrowthResources.learning(node.skill)),
        ),
        SkillPracticeProjects(key: ValueKey(node.skill), skill: node.skill),
        TextButton(
          onPressed: () => open(GrowthResources.practice(node.skill)),
          child: const Text('Search more on GitHub'),
        ),
      ],
    );
  }
}
