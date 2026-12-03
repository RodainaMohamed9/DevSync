import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/skill_graph_repository.dart';
import '../../models/skill_graph.dart';

class BlueprintScreen extends StatefulWidget {
  final String repositoryName;
  final bool returnOnSave;
  const BlueprintScreen({
    super.key,
    required this.repositoryName,
    this.returnOnSave = false,
  });

  @override
  State<BlueprintScreen> createState() => _BlueprintScreenState();
}

class _BlueprintScreenState extends State<BlueprintScreen> {
  final _repository = SkillGraphRepository();
  SkillGraph? _preview;
  List<String> _skills = const [];
  String? _expectedRevision;
  String? _error;
  bool _busy = false;

  Future<void> _generate() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final current = await _repository.load();
      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(_repository.uid)
          .get();
      if (FirebaseAuth.instance.currentUser?.uid != _repository.uid) {
        throw StateError('Session changed.');
      }
      final rawSkills = profile.data()?['skills'];
      final skills = rawSkills is List
          ? rawSkills.whereType<String>().toList()
          : <String>[];
      final generated = await _repository.generateBlueprint(
        widget.repositoryName,
      );
      if (!mounted) return;
      setState(() {
        _preview = generated;
        _expectedRevision = current?.revision;
        _skills = skills;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final graph = _preview;
    if (_busy || graph == null) return;
    if (_expectedRevision != null) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replace your active roadmap?'),
          content: const Text(
            'This saves the project blueprint as your active roadmap. Progress on the current skill graph will be reset.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep current'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (!mounted || yes != true || _busy) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _repository.save(
        graph,
        'Explore my potential',
        expectedRevision: _expectedRevision,
      );
      if (!mounted) return;
      if (widget.returnOnSave) {
        Navigator.of(context).pop(true);
        return;
      }
      AppRoutes.replaceWithGrowth(context, skills: _skills);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final preview = _preview;
    return Scaffold(
      appBar: DevSyncAppBar(title: const Text('Project Blueprint')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'LEARN BY BUILDING',
                  style: TextStyle(
                    color: c.success,
                    letterSpacing: 1.6,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.repositoryName,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Generate a personal learning path to build an original project inspired by this public repository. We use available repository evidence and your recorded skills, not a copy of its code.',
                ),
                const SizedBox(height: 20),
                if (_busy) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    preview == null
                        ? 'Analyzing repository and generating milestones…'
                        : 'Working on your blueprint…',
                  ),
                ],
                if (_error != null) ...[
                  Text(_error!, style: TextStyle(color: c.error)),
                  const SizedBox(height: 12),
                ],
                if (preview == null) ...[
                  FilledButton.icon(
                    onPressed: _busy ? null : _generate,
                    icon: const Icon(Icons.route_outlined),
                    label: const Text('Generate blueprint'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your existing roadmap stays unchanged until you choose to save a new one.',
                  ),
                ] else ...[
                  Text(
                    preview.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(preview.insight),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Repository evidence',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Revision: ${preview.blueprint!.commit.substring(0, 7)}',
                          ),
                          Text(preview.blueprint!.evidence.join(' · ')),
                          const SizedBox(height: 8),
                          const Text(
                            'Partial analysis; generated learning requirements can include inferences.',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final (index, node) in preview.nodes.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: ExpansionTile(
                          leading: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: c.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          title: Text(node.skill),
                          subtitle: Text(node.reason),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16,
                          ),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(node.task),
                            ),
                            if (node.dependencies.isNotEmpty)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Prerequisites: ${node.dependencies.map((id) => preview.nodes.firstWhere((n) => n.id == id).skill).join(', ')}',
                                ),
                              ),
                            for (final objective in node.objectives)
                              ListTile(
                                dense: true,
                                leading: const Icon(
                                  Icons.radio_button_unchecked,
                                  size: 18,
                                ),
                                title: Text(objective),
                              ),
                          ],
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: Text(
                      _expectedRevision == null
                          ? 'Save as active roadmap'
                          : 'Replace active roadmap',
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _generate,
                    child: const Text('Generate another version'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
