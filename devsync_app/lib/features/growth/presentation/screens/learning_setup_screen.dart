import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/skill_graph_repository.dart';
import '../../models/learning_catalog.dart';
import '../../models/learning_preferences.dart';
import '../../models/skill_graph.dart';

class LearningSetupScreen extends StatefulWidget {
  final SavedSkillGraph? previous;
  final List<String> focusSkills;
  const LearningSetupScreen({
    super.key,
    this.previous,
    this.focusSkills = const [],
  });

  @override
  State<LearningSetupScreen> createState() => _LearningSetupScreenState();
}

class _LearningSetupScreenState extends State<LearningSetupScreen> {
  final _repository = SkillGraphRepository();
  final _topic = TextEditingController();
  final _language = TextEditingController();
  final _github = TextEditingController();
  String _mode = 'technology';
  String _field = 'Mobile Development';
  String? _choice;
  String _objective = LearningPreferences.objectives[1];
  bool _busy = false;
  String? _error;
  SkillGraph? _preview;
  String? _previewGoal;
  static const _custom = 'Other / custom topic';

  @override
  void initState() {
    super.initState();
    final old = widget.previous;
    final learning = old?.graph.learning;
    if (old != null && LearningCatalog.fields.containsKey(old.goal)) {
      _field = old.goal;
    }
    if (learning != null) {
      _mode = learning.mode;
      _objective = learning.objective;
      final choices = _mode == 'concept'
          ? LearningCatalog.concepts
          : LearningCatalog.fields[_field]!.keys;
      _choice = choices.contains(learning.topic) ? learning.topic : _custom;
      _topic.text = _choice == _custom ? learning.topic : '';
      _language.text = learning.language;
    }
  }

  @override
  void dispose() {
    _topic.dispose();
    _language.dispose();
    _github.dispose();
    super.dispose();
  }

  void _changeMode(String mode) {
    setState(() {
      _mode = mode;
      _choice = null;
      _topic.clear();
      _language.clear();
      _error = null;
    });
  }

  void _select(String choice) {
    setState(() {
      _choice = choice;
      _topic.clear();
      _language.text = _mode == 'technology'
          ? LearningCatalog.fields[_field]![choice] ?? ''
          : '';
      _error = null;
    });
  }

  Future<void> _generate() async {
    if (_busy || _choice == null) return;
    final goal = _mode == 'concept' ? 'Explore my potential' : _field;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final preferences = LearningPreferences.fromJson({
        'mode': _mode,
        'topic': _choice == _custom ? _topic.text.trim() : _choice,
        'language': _mode == 'technology' ? _language.text.trim() : '',
        'objective': _objective,
      });
      final graph = await _repository.generate(
        goal,
        focusSkills: widget.focusSkills,
        learning: preferences,
      );
      if (!mounted) return;
      setState(() {
        _preview = graph;
        _previewGoal = goal;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final graph = _preview;
    final goal = _previewGoal;
    if (_busy || graph == null || goal == null) return;
    if (widget.previous != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replace your active roadmap?'),
          content: const Text(
            'Saving this path replaces your current skill graph and resets its progress.',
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
      if (!mounted || confirmed != true || _busy) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _repository.save(
        graph,
        goal,
        expectedRevision: widget.previous?.revision,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openBlueprint() async {
    final input = _github.text.trim();
    final uri = Uri.tryParse(input);
    final name =
        uri != null &&
            uri.scheme == 'https' &&
            uri.host == 'github.com' &&
            !uri.hasPort &&
            uri.userInfo.isEmpty &&
            !uri.hasQuery &&
            !uri.hasFragment &&
            uri.pathSegments.length == 2
        ? uri.pathSegments.join('/')
        : input;
    if (!RegExp(r'^[A-Za-z0-9-]{1,39}/[A-Za-z0-9_.-]{1,100}$').hasMatch(name) ||
        name.split('/').any((part) => part == '.' || part == '..')) {
      setState(
        () => _error =
            'Enter a public GitHub repository URL or owner/repository.',
      );
      return;
    }
    final saved = await AppRoutes.openBlueprint(
      context,
      name,
      returnOnSave: true,
    );
    if (mounted && saved == true) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final preview = _preview;
    return Scaffold(
      appBar: DevSyncAppBar(
        title: Text(
          preview == null ? 'Shape your path' : 'Review your roadmap',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (_busy) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  const Text('Working on your roadmap…'),
                  const SizedBox(height: 12),
                ],
                if (_error != null) ...[
                  Text(_error!, style: TextStyle(color: c.error)),
                  const SizedBox(height: 12),
                ],
                if (preview != null)
                  ..._previewWidgets(preview, c)
                else
                  ..._setupWidgets(c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _setupWidgets(DevSyncColors c) {
    final theme = Theme.of(context);
    final choices = _mode == 'concept'
        ? LearningCatalog.concepts
        : LearningCatalog.fields[_field]!.keys;
    return [
      Text(
        'GROWTH STUDIO / NEW PATH',
        style: TextStyle(
          color: c.success,
          fontSize: 11,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 10),
      Text('What do you want to learn?', style: theme.textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text(
        'Choose a direction. Your roadmap will use your recorded skills and experience.',
        style: TextStyle(color: c.textSecondary),
      ),
      const SizedBox(height: 20),
      _modeCard(
        c,
        'technology',
        Icons.layers_outlined,
        'Technology path',
        'A language, framework or technology stack.',
      ),
      _modeCard(
        c,
        'concept',
        Icons.psychology_outlined,
        'Concept mastery',
        'Go deeper into a software engineering concept.',
      ),
      _modeCard(
        c,
        'blueprint',
        Icons.account_tree_outlined,
        'Project blueprint',
        'Learn to build a project inspired by GitHub.',
      ),
      const SizedBox(height: 16),
      if (_mode == 'blueprint') ...[
        TextField(
          controller: _github,
          enabled: !_busy,
          decoration: const InputDecoration(
            labelText: 'Public GitHub repository',
            hintText: 'owner/repository',
          ),
          autocorrect: false,
          maxLength: 200,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : _openBlueprint,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Open project blueprint'),
        ),
      ] else ...[
        if (_mode == 'technology') ...[
          Text('01 / FIELD', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            key: ValueKey(_field),
            initialValue: _field,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Development field'),
            items: LearningCatalog.fields.keys
                .map(
                  (field) => DropdownMenuItem(
                    value: field,
                    child: Text(field, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: _busy
                ? null
                : (value) {
                    if (value != null) {
                      setState(() {
                        _field = value;
                        _choice = null;
                        _topic.clear();
                        _language.clear();
                      });
                    }
                  },
          ),
          const SizedBox(height: 18),
        ],
        Text(
          _mode == 'concept' ? '01 / CONCEPT' : '02 / TECHNOLOGY',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final choice in [...choices, _custom])
              ChoiceChip(
                label: Text(choice),
                selected: choice == _choice,
                onSelected: _busy ? null : (_) => _select(choice),
              ),
          ],
        ),
        if (_choice == _custom) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _topic,
            enabled: !_busy,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: _mode == 'concept'
                  ? 'Concept name'
                  : 'Technology name',
              hintText: _mode == 'concept'
                  ? 'e.g. Dependency Injection'
                  : 'e.g. Svelte',
            ),
          ),
        ],
        if (_mode == 'technology' && _choice != null) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _language,
            enabled: !_busy,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'Language (optional)',
              helperText: 'Keep the suggested language or choose your own.',
            ),
          ),
        ],
        const SizedBox(height: 18),
        Text(
          _mode == 'concept' ? '02 / OBJECTIVE' : '03 / OBJECTIVE',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        for (final objective in LearningPreferences.objectives)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.all(14),
                side: BorderSide(
                  color: _objective == objective ? c.primary : c.border,
                ),
              ),
              onPressed: _busy
                  ? null
                  : () => setState(() => _objective = objective),
              icon: Icon(
                _objective == objective
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: _objective == objective ? c.primary : c.textSecondary,
              ),
              label: Text(objective),
            ),
          ),
        if (widget.focusSkills.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Suggested skill gaps: ${widget.focusSkills.join(', ')}',
            style: TextStyle(color: c.textSecondary),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _busy || _choice == null ? null : _generate,
          icon: const Icon(Icons.route_outlined),
          label: const Text('Generate my roadmap'),
        ),
      ],
      const SizedBox(height: 12),
      Text(
        'Your current roadmap stays unchanged until you save a new one.',
        style: TextStyle(color: c.textSecondary, fontSize: 12),
      ),
    ];
  }

  Widget _modeCard(
    DevSyncColors c,
    String mode,
    IconData icon,
    String title,
    String subtitle,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: _mode == mode ? c.primary : c.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _busy ? null : () => _changeMode(mode),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: _mode == mode ? c.primary : c.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: c.textMain,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: c.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(
                _mode == mode
                    ? Icons.check_circle_outline
                    : Icons.radio_button_unchecked,
                color: _mode == mode ? c.primary : c.border,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  List<Widget> _previewWidgets(SkillGraph graph, DevSyncColors c) => [
    Text(
      graph.learning!.label,
      style: TextStyle(color: c.success, fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 8),
    Text(graph.title, style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 8),
    Text(graph.insight),
    const SizedBox(height: 12),
    Text(
      '${graph.nodes.length} milestones · ${graph.learning!.objective}',
      style: TextStyle(color: c.textSecondary),
    ),
    const SizedBox(height: 14),
    for (final (index, node) in graph.nodes.indexed)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ExpansionTile(
            leading: Text(
              '${index + 1}',
              style: TextStyle(color: c.primary, fontWeight: FontWeight.w700),
            ),
            title: Text(node.skill),
            subtitle: Text(node.reason),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Align(alignment: Alignment.centerLeft, child: Text(node.task)),
              if (node.dependencies.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Prerequisites: ${node.dependencies.map((id) => graph.nodes.firstWhere((n) => n.id == id).skill).join(', ')}',
                  ),
                ),
              for (final objective in node.objectives)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.radio_button_unchecked, size: 18),
                  title: Text(objective),
                ),
            ],
          ),
        ),
      ),
    FilledButton(
      onPressed: _busy ? null : _save,
      child: Text(
        widget.previous == null
            ? 'Save as active roadmap'
            : 'Replace active roadmap',
      ),
    ),
    TextButton(
      onPressed: _busy
          ? null
          : () => setState(() {
              _preview = null;
              _previewGoal = null;
              _error = null;
            }),
      child: const Text('Change learning choices'),
    ),
    TextButton(
      onPressed: _busy ? null : () => Navigator.of(context).pop(false),
      child: const Text('Cancel without saving'),
    ),
  ];
}
