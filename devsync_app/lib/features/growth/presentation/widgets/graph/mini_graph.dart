import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../models/skill_graph.dart';
import 'graph_canvas.dart';

/// A lightweight overview of the actual saved graph, not sample progress.
class MiniGraph extends StatelessWidget {
  final SavedSkillGraph saved;
  const MiniGraph({super.key, required this.saved});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final complete = saved.graph.nodes.where(saved.isComplete).length;
    return Semantics(
      label: '$complete of ${saved.graph.nodes.length} milestones completed',
      child: SizedBox(
        height: 118,
        width: double.infinity,
        child: CustomPaint(painter: _PreviewPainter(saved, c)),
      ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  final SavedSkillGraph saved;
  final DevSyncColors colors;
  _PreviewPainter(this.saved, this.colors);
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 32 || size.height < 32) return;
    final layout = GraphLayout(saved.graph);
    final nodes = saved.graph.nodes;
    // Rotate the overview 90 degrees: prerequisites flow from left to right.
    final sx = (size.width - 24) / math.max(1, layout.size.height);
    final sy = (size.height - 24) / math.max(1, layout.size.width);
    Offset position(String id) {
      final point = layout.rects[id]!.center;
      return Offset(12 + point.dy * sx, 12 + point.dx * sy);
    }

    final paint = Paint()
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final n in nodes) {
      for (final dep in n.dependencies) {
        final a = position(dep), b = position(n.id), mid = (a.dx + b.dx) / 2;
        paint.color = saved.isComplete(nodes.firstWhere((e) => e.id == dep))
            ? colors.success
            : colors.border;
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..lineTo(mid, a.dy)
            ..lineTo(mid, b.dy)
            ..lineTo(b.dx, b.dy),
          paint,
        );
      }
    }
    for (final n in nodes) {
      final p = position(n.id),
          done = saved.isComplete(n),
          available = saved.isAvailable(n);
      final tint = done
          ? colors.success
          : available
          ? colors.primary
          : colors.border;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: p, width: 14, height: 14),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, Paint()..color = colors.surface);
      canvas.drawRRect(
        rect,
        Paint()
          ..color = tint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      if (done) {
        canvas.drawPath(
          Path()
            ..moveTo(p.dx - 3, p.dy)
            ..lineTo(p.dx - 1, p.dy + 2)
            ..lineTo(p.dx + 4, p.dy - 3),
          Paint()
            ..color = tint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round,
        );
      } else if (available)
        canvas.drawCircle(p, 2, Paint()..color = tint);
    }
  }

  @override
  bool shouldRepaint(covariant _PreviewPainter oldDelegate) =>
      oldDelegate.saved != saved || oldDelegate.colors != colors;
}
