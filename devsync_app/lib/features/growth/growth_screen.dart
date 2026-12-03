import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';

import 'data/skill_graph_repository.dart';
import 'data/roadmap_repository.dart';
import 'models/skill_graph.dart';
import 'presentation/widgets/graph/graph_canvas.dart';
import 'presentation/widgets/graph/milestones_list.dart';
import '../../core/theme/app_theme.dart';
import 'presentation/widgets/graph/skill_details.dart';

class GrowthScreen extends StatefulWidget {
  final List<String> skills;
  final VoidCallback? onHome;
  final List<String> focusSkills;
  const GrowthScreen({
    super.key,
    required this.skills,
    this.onHome,
    this.focusSkills = const [],
  });
  @override
  State<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends State<GrowthScreen> {
  final repository = SkillGraphRepository();
  late Stream<SavedSkillGraph?> stream = repository.watch();
  bool busy = false;
  bool milestones = false;
  Future<void> generate(SavedSkillGraph? previous) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await AppRoutes.openLearningSetup(
        context,
        previous: previous,
        focusSkills: widget.focusSkills,
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> delete(SavedSkillGraph saved) async {
    if (busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete roadmap?'),
        content: const Text(
          'This permanently removes this skill graph and its progress. Your previous legacy roadmap is not affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || busy) return;
    setState(() => busy = true);
    try {
      await repository.delete(saved);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void details(SkillNode node, String revision) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _DetailsSheet(
        repository: repository,
        nodeId: node.id,
        revision: revision,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: DevSyncAppBar(title: const Text('Growth Studio')),
    body: StreamBuilder<SavedSkillGraph?>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Unable to load skill graph.'),
                TextButton(
                  onPressed: () => setState(() => stream = repository.watch()),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final saved = snapshot.data;
        return LayoutBuilder(
          builder: (context, bounds) => ListView(
            children: [
              if (busy) const LinearProgressIndicator(),
              if (widget.focusSkills.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Skill gaps: ${widget.focusSkills.join(', ')}. Generate or replace a roadmap to focus on these skills.',
                  ),
                ),
              if (saved != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        saved.graph.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      if (saved.graph.blueprint != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'PROJECT BLUEPRINT · ${saved.graph.blueprint!.repository}',
                          style: TextStyle(
                            color: Theme.of(context)
                                .extension<DevSyncColors>()!
                                .success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        '${saved.graph.nodes.where(saved.isComplete).length}/${saved.graph.nodes.length} milestones · ${(saved.progress * 100).round()}% objectives',
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: saved.progress),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              saved.graph.learning?.label ?? saved.goal,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: busy ? null : () => generate(saved),
                            child: const Text('New path'),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              milestones
                                  ? 'Tap a milestone to see objectives'
                                  : 'Drag to explore · Tap a skill',
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete roadmap',
                            onPressed: busy ? null : () => delete(saved),
                            icon: Icon(
                              Icons.delete_outline,
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (saved != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Skill graph'),
                        avatar: const Icon(
                          Icons.account_tree_outlined,
                          size: 18,
                        ),
                        selected: !milestones,
                        onSelected: (_) => setState(() => milestones = false),
                      ),
                      ChoiceChip(
                        label: const Text('Milestones'),
                        avatar: const Icon(Icons.list_alt_outlined, size: 18),
                        selected: milestones,
                        onSelected: (_) => setState(() => milestones = true),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: (bounds.maxHeight * .72)
                      .clamp(320.0, 680.0)
                      .toDouble(),
                  child: milestones
                      ? MilestonesList(
                          saved: saved,
                          onSelect: (node) => details(node, saved.revision),
                        )
                      : GraphCanvas(
                          saved: saved,
                          onSelect: (node) => details(node, saved.revision),
                        ),
                ),
              ] else
                SizedBox(
                  height: bounds.maxHeight.clamp(440.0, 800.0).toDouble(),
                  child: _emptyState(),
                ),
              FutureBuilder<SavedRoadmap?>(
                future: _legacy,
                builder: (context, old) => old.data == null
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: () => AppRoutes.openLegacyGrowth(
                          context,
                          skills: widget.skills,
                          onHome: widget.onHome,
                        ),
                        child: const Text('View previous roadmap'),
                      ),
              ),
            ],
          ),
        );
      },
    ),
  );
  Widget _emptyState() {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          elevation: 0,
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.route_outlined,
                  size: 44,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(height: 20),
                Text(
                  'Build your next skill.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'A personalized learning journey with connected milestones, practical tasks and learning resources.',
                  style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: busy ? null : () => generate(null),
          icon: const Icon(Icons.route_outlined),
          label: const Text('Choose your learning path'),
        ),
        const SizedBox(height: 12),
        const Text('Technology paths · Concept mastery · Project blueprints'),
      ],
    );
  }

  late final Future<SavedRoadmap?> _legacy = RoadmapRepository().load();
}

class _DetailsSheet extends StatefulWidget {
  final SkillGraphRepository repository;
  final String nodeId, revision;
  const _DetailsSheet({
    required this.repository,
    required this.nodeId,
    required this.revision,
  });
  @override
  State<_DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<_DetailsSheet> {
  late final stream = widget.repository.watch();
  bool busy = false;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .72,
      child: StreamBuilder<SavedSkillGraph?>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load skill.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final saved = snapshot.data;
          if (saved == null ||
              saved.revision != widget.revision ||
              !saved.graph.nodes.any((n) => n.id == widget.nodeId)) {
            return const Center(
              child: Text('Skill graph changed. Reopen this skill.'),
            );
          }
          final node = saved.graph.nodes.firstWhere(
            (n) => n.id == widget.nodeId,
          );
          return SkillDetails(
            saved: saved,
            node: node,
            busy: busy,
            onToggle: (i) async {
              if (busy) return;
              setState(() => busy = true);
              try {
                await widget.repository.setObjective(
                  saved,
                  node.id,
                  i,
                  !(saved.completed[node.id]?.contains(i) ?? false),
                );
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(e.toString())));
                }
              } finally {
                if (mounted) setState(() => busy = false);
              }
            },
          );
        },
      ),
    ),
  );
}
