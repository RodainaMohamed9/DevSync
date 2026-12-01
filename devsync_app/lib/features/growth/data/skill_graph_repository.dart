import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/api_client.dart';
import '../models/skill_graph.dart';
import '../models/learning_preferences.dart';

class SkillGraphRepository {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  void _checkSession() {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session changed');
    }
  }

  DocumentReference<Map<String, dynamic>> get _doc {
    _checkSession();
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('roadmaps')
        .doc('activeGraph');
  }

  SavedSkillGraph? _decode(Map<String, dynamic>? data) {
    _checkSession();
    return data == null ? null : SavedSkillGraph.fromJson(data);
  }

  Future<SavedSkillGraph?> load() async => _decode((await _doc.get()).data());
  Stream<SavedSkillGraph?> watch() =>
      _doc.snapshots().map((s) => _decode(s.data()));
  Future<SkillGraph> generate(
    String goal, {
    List<String> focusSkills = const [],
    LearningPreferences? learning,
  }) async {
    _checkSession();
    final result = await ApiClient().post(
      '/api/growth',
      body: {
        'goal': goal,
        'schemaVersion': 2,
        'focusSkills': focusSkills.take(20).toList(),
        if (learning != null) 'learning': learning.toJson(),
      },
    );
    _checkSession();
    if (result['schemaVersion'] != 2) {
      throw const ApiException(
        'The server returned an older roadmap format. Update the backend and retry.',
      );
    }
    final graph = SkillGraph.fromJson(result);
    if (learning != null && !learning.matches(graph.learning)) {
      throw const ApiException(
        'Learning choices were not returned. Update the backend and retry.',
      );
    }
    return graph;
  }

  Future<SkillGraph> generateBlueprint(String repository) async {
    _checkSession();
    final result = await ApiClient().post(
      '/api/growth/project-blueprint',
      body: {'repository': repository},
    );
    _checkSession();
    final graph = SkillGraph.fromJson(result);
    if (graph.blueprint == null) {
      throw const ApiException(
        'Missing repository analysis. Update the backend and retry.',
      );
    }
    return graph;
  }

  Future<void> save(
    SkillGraph graph,
    String goal, {
    required String? expectedRevision,
  }) async {
    _checkSession();
    await ApiClient().post(
      '/api/growth/graph/save',
      body: {
        'goal': goal,
        'plan': graph.toJson(),
        'expectedRevision': expectedRevision,
      },
    );
    _checkSession();
  }

  Future<void> delete(SavedSkillGraph saved) async {
    _checkSession();
    await ApiClient().post(
      '/api/growth/graph/delete',
      body: {'revision': saved.revision},
    );
    _checkSession();
  }

  Future<void> setObjective(
    SavedSkillGraph saved,
    String nodeId,
    int index,
    bool done,
  ) async {
    _checkSession();
    await ApiClient().post(
      '/api/growth/graph/progress',
      body: {
        'revision': saved.revision,
        'nodeId': nodeId,
        'index': index,
        'done': done,
      },
    );
    _checkSession();
  }
}
