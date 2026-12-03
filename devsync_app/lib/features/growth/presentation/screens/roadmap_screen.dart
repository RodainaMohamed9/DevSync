import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/growth_plan.dart';
import '../../data/roadmap_repository.dart';
import '../widgets/roadmap_node.dart';

class RoadmapScreen extends StatefulWidget {
  final GrowthPlan plan;
  final RoadmapRepository repository;
  final VoidCallback? onHome;
  const RoadmapScreen({
    super.key,
    required this.plan,
    required this.repository,
    this.onHome,
  });
  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  final Set<int> _completed = {};
  int? _expanded = 0;
  bool _loading = true, _saving = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final saved = await widget.repository.load();
      if (saved == null) throw StateError('No saved roadmap');
      if (mounted) {
        setState(() {
          _completed
            ..clear()
            ..addAll(saved.completed);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Could not restore progress.';
        });
      }
    }
  }

  Future<void> _toggle(int i) async {
    if (_saving) return;
    final next = {..._completed};
    if (!next.add(i)) next.remove(i);
    setState(() => _saving = true);
    try {
      await widget.repository.progress(widget.plan, next);
      if (mounted) {
        setState(() {
          _completed
            ..clear()
            ..addAll(next);
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save progress. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final steps = widget.plan.steps;
    final progress = steps.isEmpty ? 0.0 : _completed.length / steps.length;
    return Scaffold(
      backgroundColor: c.background,
      appBar: DevSyncAppBar(
        title: const Text('My roadmap'),
        backgroundColor: c.background,
      ),
      bottomNavigationBar: widget.onHome == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : widget.onHome,
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Back to Home'),
                ),
              ),
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(onPressed: _load, child: const Text('Retry')),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: steps.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: c.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR LEARNING JOURNEY',
                            style: TextStyle(
                              color: c.primary,
                              fontSize: 11,
                              letterSpacing: 1.4,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.plan.title,
                            style: TextStyle(
                              color: c.textMain,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${_completed.length} / ${steps.length} milestones',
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
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: progress,
                            color: c.primary,
                            backgroundColor: c.border,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _saving
                                ? 'Saving progress...'
                                : 'Progress saved to your account.',
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final i = index - 1;
                return RoadmapNode(
                  step: steps[i],
                  index: i,
                  completed: _completed.contains(i),
                  expanded: _expanded == i,
                  last: i == steps.length - 1,
                  onExpand: () => setState(() {
                    _expanded = _expanded == i ? null : i;
                  }),
                  onComplete: () => _toggle(i),
                );
              },
            ),
    );
  }
}
