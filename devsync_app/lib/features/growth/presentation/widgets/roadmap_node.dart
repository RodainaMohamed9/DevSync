import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/growth_plan.dart';

class RoadmapNode extends StatelessWidget {
  final GrowthStep step;
  final int index;
  final bool completed, expanded, last;
  final VoidCallback onExpand, onComplete;
  const RoadmapNode({
    super.key,
    required this.step,
    required this.index,
    required this.completed,
    required this.expanded,
    required this.last,
    required this.onExpand,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: completed ? c.primary : c.surface,
                border: Border.all(color: c.primary, width: 2),
              ),
              child: completed
                  ? Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 20,
                    )
                  : Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: c.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
        Container(width: 2, height: 12, color: c.primary),
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: expanded || completed ? c.primary : c.border,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onExpand,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              completed
                                  ? 'COMPLETED'
                                  : 'MILESTONE ${index + 1}',
                              style: TextStyle(
                                color: c.primary,
                                fontSize: 10,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              step.skill,
                              style: TextStyle(
                                color: c.textMain,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              if (expanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(color: c.border),
                      const SizedBox(height: 8),
                      Text(
                        'WHY IT MATTERS',
                        style: TextStyle(
                          color: c.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.reason,
                        style: TextStyle(color: c.textSecondary, height: 1.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'PRACTICAL CHALLENGE',
                        style: TextStyle(
                          color: c.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.task,
                        style: TextStyle(color: c.textMain, height: 1.5),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: onComplete,
                          icon: Icon(
                            completed ? Icons.undo : Icons.check_circle_outline,
                          ),
                          label: Text(
                            completed ? 'Mark incomplete' : 'Mark completed',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (!last)
          Container(
            width: 2,
            height: 26,
            color: c.primary.withValues(alpha: .5),
          ),
      ],
    );
  }
}
