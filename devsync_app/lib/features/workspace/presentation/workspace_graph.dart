import 'dart:math' as math;

import 'package:devsync/core/localization/tr_material.dart';

import '../../../core/theme/app_theme.dart';
import '../data/workspace_repository.dart';

class WorkspaceGraph extends StatefulWidget {
  final List<TaskData> tasks;
  final ValueChanged<TaskData> onSelect;
  final List<TaskData> members;
  const WorkspaceGraph({
    super.key,
    required this.tasks,
    required this.members,
    required this.onSelect,
  });
  @override
  State<WorkspaceGraph> createState() => _WorkspaceGraphState();
}

class _WorkspaceGraphState extends State<WorkspaceGraph> {
  final controller = TransformationController();
  Size? lastSize;
  String signature = '';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final v = lastSize;
    if (v == null) return;
    final point = Offset(v.width / 2, v.height / 2);
    final scene = controller.toScene(point);
    final scale = (controller.value.getMaxScaleOnAxis() * factor)
        .clamp(.08, 2.5)
        .toDouble();
    controller.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(
        point.dx - scene.dx * scale,
        point.dy - scene.dy * scale,
        0,
      );
  }

  String _assignee(TaskData task) {
    for (final m in widget.members) {
      if (m['uid'] == task['assigneeId']) return taskText(m, 'name');
    }
    return 'Unassigned';
  }

  String _status(TaskData task) {
    if (task['status'] == 'todo' &&
        !taskStrings(task['dependencies']).every(
          (id) =>
              widget.tasks.any((p) => p['id'] == id && p['status'] == 'done'),
        )) {
      return 'Blocked';
    }
    return taskText(task, 'status').replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final levels = <String, int>{};
    final rows = <int, List<TaskData>>{};
    for (final t in widget.tasks) {
      final id = taskText(t, 'id');
      final level = taskStrings(t['dependencies'])
          .fold<int>(0, (a, d) => math.max(a, (levels[d] ?? 0) + 1));
      levels[id] = level;
      (rows[level] ??= []).add(t);
    }
    final width =
        math.max(1, rows.values.fold<int>(0, (a, r) => math.max(a, r.length))) *
            206.0 +
        24;
    final size = Size(width, math.max(1, rows.length) * 122.0 + 20);
    final rects = <String, Rect>{};
    for (final entry in rows.entries) {
      for (var i = 0; i < entry.value.length; i++) {
        rects[taskText(entry.value[i], 'id')] = Rect.fromLTWH(
          (width - entry.value.length * 206 + 16) / 2 + i * 206,
          16 + entry.key * 122,
          190,
          82,
        );
      }
    }
    final sig = widget.tasks
        .map((t) => '${t['id']}:${t['dependencies']}')
        .join('|');
    return SizedBox(
      height: 440,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, bounds) {
                final viewport = Size(bounds.maxWidth, bounds.maxHeight);
                if (lastSize != viewport || signature != sig) {
                  lastSize = viewport;
                  signature = sig;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted || lastSize != viewport || signature != sig) {
                      return;
                    }
                    final target = widget.tasks.firstWhere(
                      (t) =>
                          t['status'] != 'done' &&
                          taskStrings(t['dependencies']).every(
                            (id) => widget.tasks.any(
                              (p) => p['id'] == id && p['status'] == 'done',
                            ),
                          ),
                      orElse: () => widget.tasks.first,
                    );
                    final rect = rects[taskText(target, 'id')]!;
                    controller.value = Matrix4.identity()
                      ..setTranslationRaw(
                        viewport.width / 2 - rect.center.dx,
                        16 - rect.top,
                        0,
                      );
                  });
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ColoredBox(
                    color: c.elevated,
                    child: InteractiveViewer(
                      transformationController: controller,
                      constrained: false,
                      minScale: .08,
                      maxScale: 2.5,
                      boundaryMargin: const EdgeInsets.all(1000),
                      child: SizedBox(
                        width: size.width,
                        height: size.height,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _PlanEdges(rects, widget.tasks, c),
                              ),
                            ),
                            for (final t in widget.tasks)
                              Positioned.fromRect(
                                rect: rects[taskText(t, 'id')]!,
                                child: Material(
                                  color: c.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: t['status'] == 'done'
                                          ? c.success
                                          : t['status'] == 'todo'
                                          ? c.border
                                          : c.primary,
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () => widget.onSelect(t),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            taskText(t, 'title'),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${_assignee(t)} · ${_status(t)}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: c.textSecondary,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              OutlinedButton(
                onPressed: () => _zoom(.8),
                child: const Text('−'),
              ),
              OutlinedButton(
                onPressed: () {
                  final v = lastSize;
                  if (v == null) return;
                  final scale = math
                      .min(
                        1.0,
                        math.min(v.width / size.width, v.height / size.height),
                      )
                      .clamp(.08, 1.0)
                      .toDouble();
                  controller.value = Matrix4.diagonal3Values(scale, scale, 1)
                    ..setTranslationRaw(
                      (v.width - size.width * scale) / 2,
                      (v.height - size.height * scale) / 2,
                      0,
                    );
                },
                child: const Text('Fit view'),
              ),
              OutlinedButton(
                onPressed: () => _zoom(1.25),
                child: const Text('+'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanEdges extends CustomPainter {
  final Map<String, Rect> rects;
  final List<TaskData> tasks;
  final DevSyncColors colors;
  _PlanEdges(this.rects, this.tasks, this.colors);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final t in tasks) {
      final b = rects[t['id']]!.topCenter;
      for (final dep in taskStrings(t['dependencies'])) {
        final a = rects[dep]?.bottomCenter;
        if (a == null) continue;
        paint.color = tasks.any((x) => x['id'] == dep && x['status'] == 'done')
            ? colors.success
            : colors.textSecondary.withValues(alpha: .5);
        final y = (a.dy + b.dy) / 2;
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..lineTo(a.dx, y)
            ..lineTo(b.dx, y)
            ..lineTo(b.dx, b.dy)
            ..moveTo(b.dx - 4, b.dy - 6)
            ..lineTo(b.dx, b.dy)
            ..lineTo(b.dx + 4, b.dy - 6),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PlanEdges oldDelegate) => true;
}
