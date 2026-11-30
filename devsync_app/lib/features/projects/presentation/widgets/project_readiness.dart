import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../growth/growth_screen.dart';
import '../../domain/skill_readiness.dart';

class ProjectReadiness extends StatefulWidget {
  final List<String> requiredSkills;
  const ProjectReadiness({super.key, required this.requiredSkills});
  @override
  State<ProjectReadiness> createState() => _ProjectReadinessState();
}

class _ProjectReadinessState extends State<ProjectReadiness> {
  late final String? uid = FirebaseAuth.instance.currentUser?.uid;
  late final stream = uid == null
      ? null
      : FirebaseFirestore.instance.collection('users').doc(uid).snapshots();
  @override
  Widget build(
    BuildContext context,
  ) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: stream,
    builder: (context, snapshot) {
      if (uid == null || FirebaseAuth.instance.currentUser?.uid != uid) {
        return const SizedBox.shrink();
      }
      if (snapshot.hasError) return const Text('Skill coverage unavailable.');
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final raw = snapshot.data?.data()?['skills'];
      if (raw is! List || raw.whereType<String>().isEmpty) {
        return const Text('Add skills to your profile to assess readiness.');
      }
      final skills = raw.whereType<String>().toList();
      final result = SkillReadiness.compare(widget.requiredSkills, skills);
      final percent = result.percent;
      if (percent == null) {
        return const Text('No project skill requirements listed.');
      }
      final theme = Theme.of(context);
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Project readiness', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                '$percent% listed skill coverage',
                style: theme.textTheme.headlineSmall,
              ),
              LinearProgressIndicator(value: percent / 100),
              const SizedBox(height: 12),
              const Text(
                'Based on your recorded skills, not verified proficiency.',
              ),
              if (result.matched.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Already listed in your profile'),
                Wrap(
                  spacing: 6,
                  children: result.matched
                      .map(
                        (s) => Chip(
                          label: Text(s),
                          avatar: const Icon(Icons.check, size: 16),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (result.missing.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Skills to develop'),
                Wrap(
                  spacing: 6,
                  children: result.missing
                      .map((s) => Chip(label: Text(s)))
                      .toList(),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GrowthScreen(
                        skills: skills,
                        focusSkills: result.missing,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.route_outlined),
                  label: const Text('Explore skill gaps'),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
