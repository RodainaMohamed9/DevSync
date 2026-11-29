import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/growth_plan.dart';
class GrowthRoadmap extends StatelessWidget {
  final GrowthPlan plan;
  const GrowthRoadmap({super.key, required this.plan});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(plan.title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: c.textMain)),
      const SizedBox(height: 8), Text(plan.insight, style: TextStyle(color: c.textSecondary, height: 1.5)),
      const SizedBox(height: 24),
      Text('YOUR LEARNING PATH', style: TextStyle(color: c.textSecondary, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      for (var i = 0; i < plan.steps.length; i++) Padding(padding: const EdgeInsets.only(bottom: 12), child: Container(
        padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 17, backgroundColor: c.primary.withValues(alpha: .12), child: Text('${i+1}', style: TextStyle(color: c.primary, fontWeight: FontWeight.bold))),
          const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(plan.steps[i].skill, style: TextStyle(color: c.textMain, fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 6), Text(plan.steps[i].reason, style: TextStyle(color: c.textSecondary, height: 1.4)),
            const SizedBox(height: 12), Text('PRACTICE', style: TextStyle(color: c.primary, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4), Text(plan.steps[i].task, style: TextStyle(color: c.textMain, height: 1.4)),
          ])),
        ]),
      )),
      Text('AI-generated guidance based on your declared skills, not a proficiency assessment.', style: TextStyle(color: c.textSecondary, fontSize: 12)),
    ]);
  }
}
