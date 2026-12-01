import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/api_client.dart';

typedef TaskData = Map<String, dynamic>;
List<TaskData> taskMaps(dynamic raw) => raw is List
    ? raw.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList()
    : <TaskData>[];
List<String> taskStrings(dynamic raw) =>
    raw is List ? raw.whereType<String>().toList() : <String>[];
String taskText(TaskData data, String field) => data[field]?.toString() ?? '';

class WorkspaceRepository {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  final _api = ApiClient();
  void check() {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session changed.');
    }
  }

  Future<Map<String, dynamic>> call(
    String path,
    Map<String, dynamic> body,
  ) async {
    check();
    final result = await _api.post('/api/project-workspaces/$path', body: body);
    check();
    return result;
  }

  Future<void> open(String id) async {
    await call('$id/open', {});
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> watch(String id) {
    check();
    return FirebaseFirestore.instance
        .collection('projectWorkspaces')
        .doc(id)
        .snapshots()
        .map((s) {
          check();
          return s;
        });
  }

  Future<void> save(String id, String revision, List<TaskData> tasks) async {
    await call('$id/plan', {'revision': revision, 'tasks': tasks});
  }

  Future<void> action(
    String id,
    String revision,
    String taskId,
    String action, {
    String evidence = '',
    String note = '',
  }) async {
    await call('$id/task', {
      'revision': revision,
      'taskId': taskId,
      'action': action,
      'evidence': evidence,
      'note': note,
    });
  }

  Future<List<TaskData>> suggest(TaskData project) async =>
      taskMaps((await call('suggest', {'project': project}))['tasks']);
}
