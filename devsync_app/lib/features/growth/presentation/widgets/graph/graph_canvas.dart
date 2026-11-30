import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/skill_graph.dart';
import '../../../../../core/theme/app_theme.dart';

class GraphLayout {
  static const nodeWidth = 180.0, nodeHeight = 88.0;
  final Map<String, Rect> rects;
  final Size size;
  GraphLayout._(this.rects, this.size);
  factory GraphLayout(SkillGraph graph) {
    final depths = <String, int>{};
    final rows = <int, List<SkillNode>>{};
    for (final node in graph.nodes) {
      final depth = node.dependencies.fold<int>(
        0,
        (d, id) => math.max(d, depths[id]! + 1),
      );
      depths[node.id] = depth;
      (rows[depth] ??= []).add(node);
    }
    final width =
        rows.values.fold<int>(1, (n, row) => math.max(n, row.length)) * 204.0 +
        32;
    final rects = <String, Rect>{};
    for (final entry in rows.entries) {
      for (var i = 0; i < entry.value.length; i++) {
        rects[entry.value[i].id] = Rect.fromLTWH(
          (width - (entry.value.length * 204 - 24)) / 2 + i * 204,
          24 + entry.key * 140.0,
          nodeWidth,
          nodeHeight,
        );
      }
    }
    return GraphLayout._(rects, Size(width, rows.length * 140.0 + 16));
  }
}

class GraphCanvas extends StatefulWidget {
  final SavedSkillGraph saved;
  final ValueChanged<SkillNode> onSelect;
  const GraphCanvas({super.key, required this.saved, required this.onSelect});
  @override
  State<GraphCanvas> createState() => _GraphCanvasState();
}

class _GraphCanvasState extends State<GraphCanvas> {
  final controller = TransformationController();
  late GraphLayout layout = GraphLayout(widget.saved.graph);
  @override
  void didUpdateWidget(covariant GraphCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.saved.revision != widget.saved.revision) {
      layout = GraphLayout(widget.saved.graph);
      controller.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return LayoutBuilder(
      builder: (context, constraints) {
        void fit() {
          final scale = math
              .min(
                1.0,
                math.min(
                  constraints.maxWidth / layout.size.width,
                  constraints.maxHeight / layout.size.height,
                ),
              )
              .clamp(0.1, 1.0)
              .toDouble();
          controller.value = Matrix4.diagonal3Values(scale, scale, 1);
        }

        return Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: controller,
                constrained: false,
                minScale: 0.1,
                maxScale: 2.5,
                boundaryMargin: const EdgeInsets.all(300),
                child: SizedBox(
                  width: layout.size.width,
                  height: layout.size.height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _Edges(layout, widget.saved, c),
                          ),
                        ),
                      ),
                      for (final node in widget.saved.graph.nodes)
                        Positioned.fromRect(
                          rect: layout.rects[node.id]!,
                          child: _Node(
                            saved: widget.saved,
                            node: node,
                            onTap: () => widget.onSelect(node),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: FloatingActionButton.small(
                heroTag: null,
                tooltip: 'Fit graph',
                onPressed: fit,
                child: const Icon(Icons.fit_screen),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Node extends StatelessWidget {
  final SavedSkillGraph saved;
  final SkillNode node;
  final VoidCallback onTap;
  const _Node({required this.saved, required this.node, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final done = saved.isComplete(node), available = saved.isAvailable(node);
    final color = done
        ? c.success
        : available
        ? c.primary
        : c.textSecondary;
    final count = saved.completed[node.id]?.length ?? 0;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    done
                        ? Icons.check_circle_outline
                        : available
                        ? Icons.play_circle_outline
                        : Icons.lock_outline,
                    size: 16,
                    color: color,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '$count/${node.objectives.length} objectives',
                      style: TextStyle(fontSize: 10, color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  node.skill,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.textMain,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              LinearProgressIndicator(
                value: count / node.objectives.length,
                color: color,
                backgroundColor: c.border,
                minHeight: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Edges extends CustomPainter {
  final GraphLayout layout;
  final SavedSkillGraph saved;
  final DevSyncColors colors;
  _Edges(this.layout, this.saved, this.colors);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colors.border
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final node in saved.graph.nodes) {
      for (final id in node.dependencies) {
        final a = layout.rects[id]!.bottomCenter,
            b = layout.rects[node.id]!.topCenter;
        final mid = (a.dy + b.dy) / 2;
        paint.color =
            saved.isComplete(saved.graph.nodes.firstWhere((n) => n.id == id))
            ? colors.success
            : colors.border;
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..cubicTo(a.dx, mid, b.dx, mid, b.dx, b.dy),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Edges oldDelegate) =>
      oldDelegate.saved != saved ||
      oldDelegate.layout != layout ||
      oldDelegate.colors != colors;
}
