import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';

import 'dart:async';

import 'package:devsync/core/localization/tr_material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/api_client.dart';
import '../data/workspace_repository.dart';

class MyTasksScreen extends StatefulWidget {
  const MyTasksScreen({super.key});
  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  final repository = WorkspaceRepository();
  late final StreamSubscription<User?> session;
  List<TaskData> tasks = [];
  final _workspaceSubscriptions =
      <String, StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>{};
  bool busy = true, ended = false, truncated = false, includeDone = false;
  String? error;
  @override
  void initState() {
    super.initState();
    session = FirebaseAuth.instance.userChanges().listen((u) {
      if (u?.uid != repository.uid || u?.emailVerified != true) {
        if (mounted)
          setState(() {
            ended = true;
            tasks = [];
          });
      }
    });
    load();
  }

  @override
  void dispose() {
    session.cancel();
    for (final subscription in _workspaceSubscriptions.values) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _watchWorkspaces() {
    final ids = tasks
        .map((t) => taskText(t, 'projectId'))
        .where((id) => id.isNotEmpty)
        .toSet();
    for (final id in _workspaceSubscriptions.keys.toList()) {
      if (!ids.contains(id)) {
        _workspaceSubscriptions.remove(id)?.cancel();
      }
    }
    for (final id in ids) {
      _workspaceSubscriptions.putIfAbsent(
        id,
        () => repository
            .watch(id)
            .listen(
              (snapshot) {
                if (!snapshot.exists && mounted && !ended) {
                  setState(
                    () => tasks = tasks
                        .where((t) => taskText(t, 'projectId') != id)
                        .toList(),
                  );
                }
              },
              onError: (Object error) {
                if (mounted && !ended) {
                  setState(
                    () => tasks = tasks
                        .where((t) => taskText(t, 'projectId') != id)
                        .toList(),
                  );
                }
              },
            ),
      );
    }
  }

  Future<void> load() async {
    if (ended || !mounted) return;
    for (final subscription in _workspaceSubscriptions.values) {
      subscription.cancel();
    }
    _workspaceSubscriptions.clear();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final response = await repository.call('mine', {});
      if (mounted && !ended) {
        setState(() {
          tasks = taskMaps(response['tasks']);
          truncated = response['truncated'] == true;
        });
        _watchWorkspaces();
      }
    } catch (e) {
      if (mounted && !ended)
        setState(
          () => error = e is ApiException ? e.message : 'Unable to load tasks.',
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: DevSyncAppBar(
      title: const Text('My tasks'),
      actions: [
        IconButton(
          onPressed: busy || ended ? null : load,
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh tasks',
        ),
      ],
    ),
    body: ended
        ? const Center(child: Text('Session ended.'))
        : busy
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  TextButton(onPressed: load, child: const Text('Retry')),
                ],
              ),
            ),
          )
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: RefreshIndicator(
                onRefresh: load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Your work, in one place.',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${tasks.where((t) => t['status'] != 'done').length} unfinished tasks',
                    ),
                    if (truncated)
                      const Text(
                        'Showing tasks from the first 100 workspaces.',
                      ),
                    const SizedBox(height: 12),
                    FilterChip(
                      label: const Text('Include completed'),
                      selected: includeDone,
                      onSelected: (v) => setState(() => includeDone = v),
                    ),
                    const SizedBox(height: 12),
                    if (tasks
                        .where((t) => includeDone || t['status'] != 'done')
                        .isEmpty)
                      const Text('No assigned tasks here yet.'),
                    for (final t in tasks.where(
                      (t) => includeDone || t['status'] != 'done',
                    ))
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(taskText(t, 'title')),
                          subtitle: Text(
                            '${taskText(t, "projectTitle")} · ${t["blocked"] == true ? "Blocked" : taskText(t, "status").replaceAll("_", " ")}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await AppRoutes.openWorkspace(
                              context,
                              taskText(t, 'projectId'),
                            );
                            if (mounted && !ended) await load();
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
  );
}
