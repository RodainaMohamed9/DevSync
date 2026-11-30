import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/growth_plan.dart';

class SavedRoadmap {
  final GrowthPlan plan;
  final String goal;
  final Set<int> completed;
  const SavedRoadmap(this.plan, this.goal, this.completed);
}

class RoadmapRepository {
  final String uid = FirebaseAuth.instance.currentUser!.uid;
  DocumentReference<Map<String, dynamic>> get _doc {
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session changed');
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('roadmaps')
        .doc('active');
  }

  Future<SavedRoadmap?> load() async {
    final snapshot = await _doc.get();
    return _decode(snapshot.data());
  }

  Stream<SavedRoadmap?> watch() =>
      _doc.snapshots().map((snapshot) => _decode(snapshot.data()));
  SavedRoadmap? _decode(Map<String, dynamic>? data) {
    if (data == null) return null;
    final plan = GrowthPlan.fromJson(
      Map<String, dynamic>.from(data['plan'] as Map),
    );
    final completed = (data['completed'] as List)
        .whereType<int>()
        .where((i) => i >= 0 && i < plan.steps.length)
        .toSet();
    return SavedRoadmap(plan, data['goal'] as String, completed);
  }

  Future<void> save(GrowthPlan plan, String goal) => _doc.set({
    'plan': plan.toJson(),
    'goal': goal,
    'completed': <int>[],
    'updatedAt': FieldValue.serverTimestamp(),
  });
  Future<void> progress(GrowthPlan plan, Set<int> completed) async {
    final doc = _doc;
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snapshot = await tx.get(doc);
      final data = snapshot.data();
      if (data == null || !_samePlan(data['plan'], plan)) {
        throw StateError('Roadmap changed. Reopen Growth Studio.');
      }
      tx.update(doc, {
        'completed': completed.toList()..sort(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  bool _samePlan(dynamic raw, GrowthPlan plan) {
    if (raw is! Map ||
        raw['title'] != plan.title ||
        raw['insight'] != plan.insight) {
      return false;
    }
    final steps = raw['steps'];
    if (steps is! List || steps.length != plan.steps.length) return false;
    for (var i = 0; i < steps.length; i++) {
      final s = steps[i];
      final p = plan.steps[i];
      if (s is! Map ||
          s['skill'] != p.skill ||
          s['reason'] != p.reason ||
          s['task'] != p.task) {
        return false;
      }
    }
    return true;
  }
}
