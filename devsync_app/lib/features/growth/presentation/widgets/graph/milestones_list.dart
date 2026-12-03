import 'package:devsync/core/localization/tr_material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../models/skill_graph.dart';

class MilestonesList extends StatelessWidget {
  final SavedSkillGraph saved;
  final ValueChanged<SkillNode> onSelect;
  const MilestonesList({
    super.key,
    required this.saved,
    required this.onSelect,
  });
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: saved.graph.nodes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final node = saved.graph.nodes[i];
        final done = saved.isComplete(node),
            available = saved.isAvailable(node);
        final count = saved.completed[node.id]?.length ?? 0;
        final tint = done
            ? c.success
            : available
            ? c.primary
            : c.textSecondary;
        return Card(
          child: ListTile(
            onTap: () => onSelect(node),
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Center(
                child: done
                    ? Icon(Icons.check, color: tint, size: 19)
                    : Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: tint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            title: Text(
              node.skill,
              style: TextStyle(color: c.textMain, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${done
                  ? 'Completed'
                  : available
                  ? 'Available'
                  : 'Locked'} · $count/${node.objectives.length} objectives',
            ),
            trailing: Icon(
              available ? Icons.chevron_right : Icons.lock_outline,
              color: c.textSecondary,
            ),
          ),
        );
      },
    );
  }
}
