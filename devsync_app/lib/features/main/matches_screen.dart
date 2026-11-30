import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../recommendations/recommendations_screen.dart';
import '../developers/services/developer_matching_service.dart';
import '../developers/data/models/developer_match.dart';
import '../home/presention/widgets/developer_card.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Matches'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Projects'),
            Tab(text: 'Developers'),
          ],
        ),
      ),
      body: const TabBarView(
        children: [
          RecommendationsScreen(showAppBar: false),
          _DeveloperMatches(),
        ],
      ),
    ),
  );
}

class _DeveloperMatches extends StatefulWidget {
  const _DeveloperMatches();
  @override
  State<_DeveloperMatches> createState() => _DeveloperMatchesState();
}

class _DeveloperMatchesState extends State<_DeveloperMatches> {
  late Future<List<DeveloperMatch>> _future = _load();
  Future<List<DeveloperMatch>> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in required');
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session changed');
    }
    final skills = (doc.data()?['skills'] as List? ?? [])
        .whereType<String>()
        .toList();
    final matches = await DeveloperMatchingService().findMatches(
      mySkills: skills,
    );
    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      throw StateError('Session changed');
    }
    return matches;
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    try {
      await _future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<DeveloperMatch>>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: TextButton(
            onPressed: _refresh,
            child: const Text('Unable to load developers. Retry'),
          ),
        );
      }
      final matches = snapshot.data ?? [];
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (matches.isEmpty)
              const Text(
                'No developer matches yet. Add skills to your profile.',
              ),
            for (final match in matches) DeveloperCard(match: match),
          ],
        ),
      );
    },
  );
}
