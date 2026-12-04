import 'dart:math' as math;

import 'package:devsync/core/localization/tr_material.dart';
import 'package:devsync/core/localization/app_strings.dart';
import 'package:flutter/material.dart' as native;

import '../../../models/skill_graph.dart';
import '../../../../../core/theme/app_theme.dart';

class GraphLayout {
  static const nodeWidth = 180.0, nodeHeight = 88.0;
  final Map<String, Rect> rects;
  final Size size;
  GraphLayout._(this.rects, this.size);
  factory GraphLayout(SkillGraph graph, {bool rtl = false}) {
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
          (width - (entry.value.length * 204 - 24)) / 2 +
              (rtl ? entry.value.length - 1 - i : i) * 204,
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
  bool _rtl = false;
  late GraphLayout layout = GraphLayout(widget.saved.graph, rtl: _rtl);
  Size? _viewport;
  void _fit(Size viewport) {
    if (viewport.isEmpty ||
        !viewport.width.isFinite ||
        !viewport.height.isFinite) {
      return;
    }
    final scale = math
        .min(
          1.0,
          math.min(
            viewport.width / layout.size.width,
            viewport.height / layout.size.height,
          ),
        )
        .clamp(0.1, 1.0)
        .toDouble();
    controller.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(
        (viewport.width - layout.size.width * scale) / 2,
        (viewport.height - layout.size.height * scale) / 2,
        0,
      );
  }

  // The overview is opt-in: opening a large graph at fit scale makes
  // milestone labels unreadable on narrow phones.
  void _focus(Size viewport) {
    if (viewport.isEmpty ||
        !viewport.width.isFinite ||
        !viewport.height.isFinite) {
      return;
    }
    final nodes = widget.saved.graph.nodes;
    final next = nodes.firstWhere(
      (node) =>
          widget.saved.isAvailable(node) && !widget.saved.isComplete(node),
      orElse: () => nodes.last,
    );
    final rect = layout.rects[next.id]!;
    final scale = (viewport.width / (GraphLayout.nodeWidth * 2 + 24))
        .clamp(0.85, 1.0)
        .toDouble();
    final x = viewport.width / 2 - rect.center.dx * scale;
    final y = 24.0 - rect.top * scale;
    controller.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(x, y, 0);
  }

  void _zoom(double factor) {
    final viewport = _viewport;
    if (viewport == null) return;
    final current = controller.value.getMaxScaleOnAxis();
    final target = (current * factor).clamp(0.1, 2.5).toDouble();
    final center = Offset(viewport.width / 2, viewport.height / 2);
    final point = controller.toScene(center);
    controller.value = Matrix4.diagonal3Values(target, target, 1)
      ..setTranslationRaw(
        center.dx - point.dx * target,
        center.dy - point.dy * target,
        0,
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (rtl != _rtl) {
      _rtl = rtl;
      layout = GraphLayout(widget.saved.graph, rtl: _rtl);
      _viewport = null;
    }
  }

  @override
  void didUpdateWidget(covariant GraphCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.saved.revision != widget.saved.revision) {
      layout = GraphLayout(widget.saved.graph, rtl: _rtl);
      _viewport = null;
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                OutlinedButton(
                  onPressed: () => _zoom(1 / 1.25),
                  child: Icon(
                    Icons.remove,
                    size: 18,
                    semanticLabel: 'Zoom out'.tr(context),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    final viewport = _viewport;
                    if (viewport != null) _fit(viewport);
                  },
                  child: const Text('Fit view'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _zoom(1.25),
                  child: Icon(
                    Icons.add,
                    size: 18,
                    semanticLabel: 'Zoom in'.tr(context),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Focus next milestone'.tr(context),
                  onPressed: () {
                    final viewport = _viewport;
                    if (viewport != null) _focus(viewport);
                  },
                  icon: const Icon(Icons.my_location_outlined, size: 20),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewport = constraints.biggest;
              if (_viewport != viewport) {
                _viewport = viewport;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && _viewport == viewport) {
                    _focus(viewport);
                  }
                });
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: _GraphGrid(c.border)),
                    ),
                  ),
                  Positioned.fill(
                    child: InteractiveViewer(
                      transformationController: controller,
                      constrained: false,
                      minScale: 0.1,
                      maxScale: 2.5,
                      boundaryMargin: const EdgeInsets.all(600),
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
                ],
              );
            },
          ),
        ),
      ],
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
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: available || done ? color : c.border),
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
                      style: TextStyle(fontSize: 11, color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Expanded(
                child: native.Text(
                  node.skill,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.textMain,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    height: 1.2,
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
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    for (final node in saved.graph.nodes) {
      for (final id in node.dependencies) {
        final a = layout.rects[id]!.bottomCenter,
            b = layout.rects[node.id]!.topCenter;
        final mid = (a.dy + b.dy) / 2;
        paint.color =
            saved.isComplete(saved.graph.nodes.firstWhere((n) => n.id == id))
            ? colors.success
            : colors.textSecondary.withValues(alpha: 0.55);
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..lineTo(a.dx, mid)
            ..lineTo(b.dx, mid)
            ..lineTo(b.dx, b.dy),
          paint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(b.dx - 4, b.dy - 7)
            ..lineTo(b.dx, b.dy)
            ..lineTo(b.dx + 4, b.dy - 7),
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

class _GraphGrid extends CustomPainter {
  final Color color;
  _GraphGrid(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: .65);
    for (double x = 10; x < size.width; x += 18) {
      for (double y = 10; y < size.height; y += 18) {
        canvas.drawCircle(Offset(x, y), .9, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GraphGrid oldDelegate) =>
      oldDelegate.color != color;
}
