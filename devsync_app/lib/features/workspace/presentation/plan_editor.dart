import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/workspace_repository.dart';
import '../../../core/network/api_client.dart';
import '../../developers/data/repositories/developer_repository.dart';
import '../../projects/domain/skill_readiness.dart';

class PlanEditor extends StatefulWidget {
  final List<TaskData> tasks, members;
  final TaskData? project;
  const PlanEditor({
    super.key,
    required this.tasks,
    required this.members,
    this.project,
  });
  @override
  State<PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends State<PlanEditor> {
  late List<TaskData> tasks = widget.tasks
      .map((t) => Map<String, dynamic>.from(t))
      .toList();
  bool busy = false;
  Future<void> edit([int? index]) async {
    final initial = index == null ? <String, dynamic>{} : tasks[index];
    final result = await showDialog<TaskData>(
      context: context,
      builder: (_) => _TaskEditor(
        initial: initial,
        members: widget.members,
        earlier: tasks.take(index ?? tasks.length).toList(),
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (index == null) {
        tasks.add(result);
      } else {
        tasks[index] = result;
      }
    });
  }

  Future<void> suggest() async {
    if (tasks.isNotEmpty) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Replace draft tasks?'),
          content: const Text(
            'Your draft will only change if a valid suggestion is returned.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Suggest'),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    setState(() => busy = true);
    try {
      final result = await WorkspaceRepository().suggest(widget.project!);
      if (mounted) setState(() => tasks = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ApiException ? e.message : 'Unable to generate a plan.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: DevSyncAppBar(title: const Text('Project plan')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Plan the work',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Create tasks in prerequisite order. Set a role now and assign an accepted collaborator when available.',
            ),
            const SizedBox(height: 16),
            if (widget.project != null &&
                tasks.every(
                  (t) => t['status'] == null || t['status'] == 'todo',
                ))
              OutlinedButton.icon(
                onPressed: busy ? null : suggest,
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Suggest tasks with AI'),
              ),
            if (busy) const LinearProgressIndicator(),
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No tasks yet. Add the first milestone.'),
              ),
            for (var i = 0; i < tasks.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('${i + 1}. ${taskText(tasks[i], "title")}'),
                  subtitle: Text(
                    '${taskText(tasks[i], "role")} · ${taskStrings(tasks[i]["dependencies"]).length} prerequisites',
                  ),
                  trailing:
                      tasks[i]['status'] != null && tasks[i]['status'] != 'todo'
                      ? const Icon(Icons.lock_outline)
                      : Wrap(
                          children: [
                            IconButton(
                              tooltip: 'Edit task',
                              onPressed: busy ? null : () => edit(i),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Remove task',
                              onPressed:
                                  busy ||
                                      tasks.any(
                                        (t) =>
                                            taskStrings(t['dependencies'])
                                                .contains(tasks[i]['id']),
                                      )
                                  ? null
                                  : () => setState(() => tasks.removeAt(i)),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: busy || tasks.length >= 40 ? null : () => edit(),
              icon: const Icon(Icons.add),
              label: const Text('Add task'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : () => Navigator.pop(context, tasks),
              child: const Text('Use this plan'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TaskEditor extends StatefulWidget {
  final TaskData initial;
  final List<TaskData> members, earlier;
  const _TaskEditor({
    required this.initial,
    required this.members,
    required this.earlier,
  });
  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  final _form = GlobalKey<FormState>();
  late final title = TextEditingController(
    text: taskText(widget.initial, 'title'),
  );
  late final role = TextEditingController(
    text: taskText(widget.initial, 'role'),
  );
  late final description = TextEditingController(
    text: taskText(widget.initial, 'description'),
  );
  late final acceptance = TextEditingController(
    text: taskText(widget.initial, 'acceptance'),
  );
  late final skills = TextEditingController(
    text: taskStrings(widget.initial['skills']).join(', '),
  );
  late String assignee = widget.initial['assigneeId']?.toString() ?? '';
  late final deps = taskStrings(widget.initial['dependencies']).toSet();
  bool comparing = false;
  List<String> suggestions = [];
  Future<void> compareSkills() async {
    final wanted = skills.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (wanted.isEmpty) {
      setState(() => suggestions = ['Enter required skills first.']);
      return;
    }
    setState(() => comparing = true);
    final results = <MapEntry<String, int>>[];
    final repo = DeveloperRepository();
    for (final member in widget.members.take(30)) {
      try {
        final p = await repo.getDeveloper(taskText(member, 'uid'));
        if (p == null) continue;
        final score = SkillReadiness.compare(wanted, p.skills).percent;
        if (score != null) {
          results.add(MapEntry(taskText(member, 'name'), score));
        }
      } catch (_) {
        /* Private or unavailable profiles are not scored. */
      }
      if (!mounted) return;
    }
    results.sort((a, b) => b.value.compareTo(a.value));
    if (mounted) {
      setState(() {
        comparing = false;
        suggestions = results.isEmpty
            ? ['No available public skills for comparison.']
            : results
                  .map((r) => '${r.key} · ${r.value}% listed skill coverage')
                  .toList();
      });
    }
  }

  @override
  void dispose() {
    for (final c in [title, role, description, acceptance, skills]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget field(
    TextEditingController c,
    String label,
    int max, {
    bool mandatory = true,
    int lines = 1,
  }) => TextFormField(
    controller: c,
    maxLength: max,
    maxLines: lines,
    decoration: InputDecoration(labelText: label),
    validator: (s) =>
        mandatory && (s == null || s.trim().isEmpty) ? 'Required' : null,
  );
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Task details'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              field(title, 'Task title', 100),
              field(role, 'Required role', 80),
              field(
                description,
                'Description',
                1000,
                mandatory: false,
                lines: 3,
              ),
              field(acceptance, 'Acceptance criteria', 500, lines: 3),
              field(
                skills,
                'Required skills (comma separated)',
                300,
                mandatory: false,
                lines: 2,
              ),
              DropdownButtonFormField<String>(
                initialValue: widget.members.any((m) => m['uid'] == assignee)
                    ? assignee
                    : '',
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Assignee'),
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Unassigned / role needed'),
                  ),
                  ...widget.members.map(
                    (m) => DropdownMenuItem(
                      value: taskText(m, 'uid'),
                      child: Text(
                        taskText(m, 'name'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => assignee = v ?? ''),
              ),
              TextButton.icon(
                onPressed: comparing ? null : compareSkills,
                icon: const Icon(Icons.compare_arrows),
                label: const Text('Compare team skills'),
              ),
              if (comparing) const LinearProgressIndicator(),
              for (final suggestion in suggestions) Text(suggestion),
              if (suggestions.isNotEmpty)
                const Text(
                  'Based on public self-reported skills only. Owner chooses the assignee.',
                ),
              const SizedBox(height: 16),
              Text(
                'Prerequisites',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (widget.earlier.isEmpty) const Text('No earlier tasks.'),
              for (final t in widget.earlier)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(taskText(t, 'title')),
                  value: deps.contains(t['id']),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      if (deps.length < 10) deps.add(taskText(t, 'id'));
                    } else {
                      deps.remove(t['id']);
                    }
                  }),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_form.currentState!.validate()) return;
          final values = skills.text
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toSet()
              .toList();
          if (values.length > 12 || values.any((s) => s.length > 50)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Use up to 12 skills, 50 characters each.'),
              ),
            );
            return;
          }
          Navigator.pop(context, {
            'id':
                widget.initial['id'] ??
                FirebaseFirestore.instance
                    .collection('projectWorkspaces')
                    .doc()
                    .id,
            'title': title.text.trim(),
            'role': role.text.trim(),
            'description': description.text.trim(),
            'acceptance': acceptance.text.trim(),
            'skills': values,
            'assigneeId': assignee.isEmpty ? null : assignee,
            'dependencies': deps.toList(),
            'status': 'todo',
          });
        },
        child: const Text('Save task'),
      ),
    ],
  );
}
