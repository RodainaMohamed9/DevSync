import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../growth/data/skill_graph_repository.dart';
import '../../../growth/models/skill_graph.dart';
import '../../../growth/growth_screen.dart';

class HomeRoadmapCard extends StatefulWidget {
  final List<String> skills;
  const HomeRoadmapCard({super.key, required this.skills});

  @override
  State<HomeRoadmapCard> createState() => _HomeRoadmapCardState();
}

class _HomeRoadmapCardState extends State<HomeRoadmapCard> {
  late final SkillGraphRepository _repository;
  late Stream<SavedSkillGraph?> _stream;

  @override
  void initState() {
    super.initState();
    _repository = SkillGraphRepository();
    _stream = _repository.watch();
  }

  void _open() {
    final navigator = Navigator.of(context);
    final homeRoute = ModalRoute.of(context);
    void goHome() {
      if (navigator.mounted && homeRoute != null && homeRoute.isActive) {
        navigator.popUntil((route) => identical(route, homeRoute));
      }
    }

    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => GrowthScreen(skills: widget.skills, onHome: goHome),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return StreamBuilder<SavedSkillGraph?>(
      stream: _stream,
      builder: (context, snapshot) {
        final saved = snapshot.data;
        final steps = saved?.graph.nodes ?? <SkillNode>[];
        final completed = steps.where((node) => saved!.isComplete(node)).length;
        final progress = saved?.progress ?? 0.0;
        final next = steps.where(
          (node) => saved!.isAvailable(node) && !saved.isComplete(node),
        );
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border.all(color: c.border),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.route_outlined, color: c.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your learning journey',
                      style: TextStyle(
                        color: c.textMain,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (snapshot.hasError) ...[
                Text(
                  'Could not load your roadmap.',
                  style: TextStyle(color: c.textSecondary),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _stream = _repository.watch()),
                  child: const Text('Retry'),
                ),
              ] else if (snapshot.connectionState ==
                  ConnectionState.waiting) ...[
                const LinearProgressIndicator(),
              ] else if (saved == null) ...[
                Text(
                  'Build your next skill.',
                  style: TextStyle(
                    color: c.textMain,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create a personalized learning path based on your skills and goals.',
                  style: TextStyle(color: c.textSecondary),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _open(),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('Open Growth Studio'),
                ),
              ] else ...[
                Text(
                  saved.graph.title,
                  style: TextStyle(
                    color: c.textMain,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$completed of ${steps.length} milestones',
                        style: TextStyle(color: c.textSecondary),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        color: c.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  color: c.primary,
                  backgroundColor: c.border,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 16),
                Text(
                  next.isEmpty
                      ? 'All milestones completed'
                      : 'Up next: ${next.first.skill}',
                  style: TextStyle(color: c.textMain),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _open(),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Continue learning'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
