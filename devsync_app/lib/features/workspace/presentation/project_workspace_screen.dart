import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/features/developers/presentation/widgets/public_profile_avatar.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/features/chat/presentation/ui/chat_button.dart';

import 'dart:async';

import 'package:devsync/core/localization/tr_material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/api_client.dart';
import '../../projects/domain/skill_readiness.dart';
import '../../developers/data/repositories/developer_repository.dart';
import '../data/workspace_repository.dart';
import 'workspace_graph.dart';

class ProjectWorkspaceScreen extends StatefulWidget {
  final String projectId;
  const ProjectWorkspaceScreen({super.key, required this.projectId});
  @override
  State<ProjectWorkspaceScreen> createState() => _ProjectWorkspaceScreenState();
}

class _ProjectWorkspaceScreenState extends State<ProjectWorkspaceScreen> {
  final repository = WorkspaceRepository();
  late final StreamSubscription<User?> session;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? stream;
  String? error;
  bool ended = false, busy = false, opening = true;
  int tab = 0;
  bool mine = false;

  @override
  void initState() {
    super.initState();
    session = FirebaseAuth.instance.userChanges().listen((u) {
      if (u?.uid != repository.uid || u?.emailVerified != true) {
        if (mounted) {
          setState(() {
            ended = true;
            stream = null;
          });
        }
      }
    });
    open();
  }

  @override
  void dispose() {
    session.cancel();
    super.dispose();
  }

  Future<void> open() async {
    if (ended) return;
    setState(() {
      opening = true;
      error = null;
      stream = null;
    });
    try {
      await repository.open(widget.projectId);
      if (mounted && !ended) {
        setState(() => stream = repository.watch(widget.projectId));
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is ApiException
              ? e.message
              : 'Unable to open project workspace.',
        );
      }
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy || ended) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted && !ended) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is ApiException
                  ? e.message
                  : 'Unable to save. Refresh before retrying.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> edit(TaskData plan) async {
    if (busy || ended) return;
    final draft = await AppRoutes.openPlanEditor(
      context,
      tasks: taskMaps(plan['tasks']),
      members: taskMaps(plan['members']),
      project: plan['project'] is Map
          ? Map<String, dynamic>.from(plan['project'] as Map)
          : null,
    );
    if (draft == null || !mounted || ended) return;
    await run(
      () =>
          repository.save(widget.projectId, taskText(plan, 'revision'), draft),
    );
  }

  String memberName(TaskData plan, dynamic uid) {
    for (final m in taskMaps(plan['members'])) {
      if (m['uid'] == uid) return taskText(m, 'name');
    }
    return 'Unassigned';
  }

  bool available(TaskData task, List<TaskData> tasks) => taskStrings(
    task['dependencies'],
  ).every((id) => tasks.any((t) => t['id'] == id && t['status'] == 'done'));

  Future<String?> ask(
    String title,
    String label, {
    bool mandatory = false,
  }) async => showDialog<String>(
    context: context,
    builder: (_) =>
        _TextDialog(title: title, label: label, requiredValue: mandatory),
  );

  Future<void> details(TaskData plan, TaskData task) async {
    if (ended || busy) return;
    final tasks = taskMaps(plan['tasks']);
    final owner = plan['ownerId'] == repository.uid;
    final assigned = task['assigneeId'] == repository.uid;
    final status = taskText(task, 'status');
    final unlocked = available(task, tasks);
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                taskText(task, 'title'),
                style: Theme.of(c).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                '${taskText(task, "role")} · ${memberName(plan, task["assigneeId"])}',
              ),
              const SizedBox(height: 12),
              Text(taskText(task, 'description')),
              const SizedBox(height: 16),
              Text(
                'Acceptance criteria',
                style: Theme.of(c).textTheme.titleMedium,
              ),
              Text(taskText(task, 'acceptance')),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: taskStrings(task['skills'])
                    .map((s) => Chip(label: Text(s)))
                    .toList(),
              ),
              if (!unlocked)
                Text(
                  'Blocked by: ${tasks.where((t) => taskStrings(task['dependencies']).contains(t['id']) && t['status'] != 'done').map((t) => t['title']).join(', ')}',
                ),
              if (taskText(task, 'evidence').isNotEmpty)
                SelectableText('Evidence: ${taskText(task, "evidence")}'),
              if (taskText(task, 'reviewNote').isNotEmpty)
                Text('Review: ${taskText(task, "reviewNote")}'),
              const SizedBox(height: 16),
              if (assigned && status == 'todo' && unlocked)
                FilledButton(
                  onPressed: () => Navigator.pop(c, 'start'),
                  child: const Text('Start task'),
                ),
              if (assigned && status == 'in_progress' && unlocked)
                FilledButton(
                  onPressed: () => Navigator.pop(c, 'submit'),
                  child: const Text('Submit for review'),
                ),
              if (owner && status == 'submitted')
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => Navigator.pop(c, 'approve'),
                      child: const Text('Approve'),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(c, 'changes'),
                      child: const Text('Request changes'),
                    ),
                  ],
                ),
              if (assigned && taskStrings(task['skills']).isNotEmpty)
                TextButton.icon(
                  onPressed: () => Navigator.pop(c, 'learn'),
                  icon: const Icon(Icons.school_outlined),
                  label: const Text('Learn to complete this task'),
                ),
            ],
          ),
        ),
      ),
    );
    if (action == null || !mounted || ended) return;
    if (action == 'learn') {
      await learn(task);
      return;
    }
    String evidence = '', note = '';
    if (action == 'submit') {
      final value = await ask(
        'Submit task',
        'Optional public GitHub PR or commit URL',
      );
      if (value == null) return;
      evidence = value;
    }
    if (action == 'changes') {
      final value = await ask(
        'Request changes',
        'What needs to change?',
        mandatory: true,
      );
      if (value == null) return;
      note = value;
    }
    if (!mounted || ended) return;
    await run(
      () => repository.action(
        widget.projectId,
        taskText(plan, 'revision'),
        taskText(task, 'id'),
        action,
        evidence: evidence,
        note: note,
      ),
    );
  }

  Future<void> learn(TaskData task) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(repository.uid)
          .get();
      repository.check();
      if (!mounted || ended) return;
      final skills = taskStrings(doc.data()?['skills']);
      final missing = SkillReadiness.compare(
        taskStrings(task['skills']),
        skills,
      ).missing;
      if (missing.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All listed skills are already in your profile.'),
          ),
        );
        return;
      }
      await AppRoutes.openGrowth(context, skills: skills, focusSkills: missing);
    } catch (_) {
      if (mounted && !ended) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to load skill gaps.')),
        );
      }
    }
  }

  Future<void> profile(TaskData member) async {
    try {
      final p = await DeveloperRepository().getDeveloper(
        taskText(member, 'uid'),
      );
      repository.check();
      if (!mounted || ended) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(p?.displayName ?? taskText(member, 'name')),
          content: SingleChildScrollView(
            child: p == null
                ? const Text(
                    'This member has not enabled public profile discovery. Their private data remains hidden.',
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PublicProfileAvatar(
                        uid: p.uid,
                        name: p.displayName,
                        photoUrl: p.photoUrl,
                      ),
                      const SizedBox(height: 12),
                      Text('@${p.username} · ${p.level}'),
                      const SizedBox(height: 10),
                      Text(p.bio),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 5,
                        children: p.skills
                            .map((s) => Chip(label: Text(s)))
                            .toList(),
                      ),
                      if (p.githubUsername.isNotEmpty)
                        TextButton(
                          onPressed: () => AppRoutes.openRepositories(
                            c,
                            p.githubUsername,
                            publicOnly: true,
                          ),
                          child: const Text('Public GitHub repositories'),
                        ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted && !ended) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Public profile unavailable.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: DevSyncAppBar(
      title: const Text('Project workspace'),
      actions: [
        if (stream != null && !ended) ChatButton(projectId: widget.projectId),
        IconButton(
          onPressed: opening || busy || ended ? null : open,
          tooltip: 'Refresh workspace',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: ended
        ? const Center(child: Text('Session ended.'))
        : opening
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  TextButton(onPressed: open, child: const Text('Retry')),
                ],
              ),
            ),
          )
        : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Workspace unavailable. Verify access and published Firestore rules.',
                      ),
                      TextButton(onPressed: open, child: const Text('Retry')),
                    ],
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final plan = snapshot.data?.data();
              if (plan == null) {
                return const Center(child: Text('Workspace not found.'));
              }
              final tasks = taskMaps(plan['tasks']),
                  members = taskMaps(plan['members']);
              final done = tasks.where((t) => t['status'] == 'done').length;
              final owner = plan['ownerId'] == repository.uid;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        'SHARED PROJECT',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        taskText(plan, 'projectTitle'),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${members.length} team members · ${owner ? "Project owner" : "Contributor"}',
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Project progress',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text('$done / ${tasks.length} tasks approved'),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: tasks.isEmpty ? 0 : done / tasks.length,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${tasks.where((t) => t["status"] == "in_progress").length} in progress · ${tasks.where((t) => t["status"] == "submitted").length} in review · ${tasks.where((t) => t["status"] == "todo" && !available(t, tasks)).length} blocked',
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (owner)
                        OutlinedButton.icon(
                          onPressed: busy ? null : () => edit(plan),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit plan & assignments'),
                        ),
                      if (busy) const LinearProgressIndicator(),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (var i = 0; i < 4; i++)
                            ChoiceChip(
                              label: Text(
                                ['Roadmap', 'Tasks', 'Team', 'Activity'][i],
                              ),
                              selected: tab == i,
                              onSelected: (_) => setState(() => tab = i),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (tab == 0) ...[
                        if (tasks.isEmpty)
                          const Text(
                            'No plan yet. The project owner can add tasks.',
                          )
                        else
                          WorkspaceGraph(
                            tasks: tasks,
                            members: members,
                            onSelect: (t) => details(plan, t),
                          ),
                      ],
                      if (tab == 1) ...[
                        FilterChip(
                          label: const Text('My tasks'),
                          selected: mine,
                          onSelected: (v) => setState(() => mine = v),
                        ),
                        const SizedBox(height: 8),
                        for (final t in tasks.where(
                          (t) => !mine || t['assigneeId'] == repository.uid,
                        ))
                          Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              onTap: busy ? null : () => details(plan, t),
                              title: Text(taskText(t, 'title')),
                              subtitle: Text(
                                '${memberName(plan, t["assigneeId"])} · ${t["status"] == "todo" && !available(t, tasks) ? "Blocked" : taskText(t, "status").replaceAll("_", " ")}',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                            ),
                          ),
                      ],
                      if (tab == 2)
                        for (final m in members)
                          Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              onTap: () => profile(m),
                              leading: const Icon(Icons.person_outline),
                              title: Text(taskText(m, 'name')),
                              subtitle: Text(
                                '${m["owner"] == true ? "Owner" : "Contributor"} · ${tasks.where((t) => t["assigneeId"] == m["uid"]).length} tasks',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                            ),
                          ),
                      if (tab == 3)
                        for (final a in taskMaps(plan['activity']).reversed)
                          ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(
                              '${memberName(plan, a["uid"])} · ${taskText(a, "action")}',
                            ),
                            subtitle: Text(
                              '${a["taskId"] == null ? "Project plan" : tasks.where((t) => t["id"] == a["taskId"]).map((t) => t["title"]).join()}\n${taskText(a, "at")}',
                            ),
                          ),
                    ],
                  ),
                ),
              );
            },
          ),
  );
}

class _TextDialog extends StatefulWidget {
  final String title, label;
  final bool requiredValue;
  const _TextDialog({
    required this.title,
    required this.label,
    required this.requiredValue,
  });
  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: controller,
      maxLength: 500,
      maxLines: 3,
      decoration: InputDecoration(labelText: widget.label),
      onChanged: (_) => setState(() {}),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: widget.requiredValue && controller.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, controller.text.trim()),
        child: const Text('Continue'),
      ),
    ],
  );
}
