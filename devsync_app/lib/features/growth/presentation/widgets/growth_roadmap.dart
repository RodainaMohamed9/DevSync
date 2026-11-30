import 'package:flutter/material.dart';

import '../../models/growth_plan.dart';
import '../../data/roadmap_repository.dart';
import '../screens/roadmap_screen.dart';
import '../../../../core/theme/app_theme.dart';

class GrowthRoadmap extends StatelessWidget {
  final GrowthPlan plan;
  final String goal;
  final RoadmapRepository repository;
  final VoidCallback? onHome;
  const GrowthRoadmap({
    super.key,
    required this.plan,
    this.goal = '',
    required this.repository,
    this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.route_outlined, color: c.primary, size: 36),
          const SizedBox(height: 16),
          Text(
            plan.title,
            style: TextStyle(
              color: c.textMain,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            plan.insight,
            style: TextStyle(color: c.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 20),
          Text(
            '${plan.steps.length} learning milestones',
            style: TextStyle(color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: plan.steps.isEmpty
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RoadmapScreen(
                          plan: plan,
                          repository: repository,
                          onHome: onHome,
                        ),
                      ),
                    ),
              icon: const Icon(Icons.route_outlined),
              label: const Text('Continue my journey'),
            ),
          ),
        ],
      ),
    );
  }
}
