import 'package:flutter/material.dart';

class SyncMark extends CustomPainter {
  final double progress;
  final Color primary, secondary;
  SyncMark(this.progress, {required this.primary, required this.secondary});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);
    final t = Curves.easeOutBack.transform(
      (progress / .57).clamp(0.0, 1.0).toDouble(),
    );
    final wave = ((progress - .46) / .42).clamp(0.0, 1.0).toDouble();
    if (wave > 0 && wave < 1) {
      canvas.drawCircle(
        const Offset(100, 100),
        45 + 49 * wave,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = primary.withValues(alpha: .32 * (1 - wave)),
      );
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.translate(-55 * (1 - t), 24 * (1 - t));
    paint.color = primary;
    canvas.drawPath(
      Path()
        ..moveTo(76, 61)
        ..lineTo(38, 100)
        ..lineTo(72, 134)
        ..quadraticBezierTo(82, 144, 94, 132)
        ..lineTo(116, 110),
      paint,
    );
    canvas.restore();
    canvas.save();
    canvas.translate(55 * (1 - t), -24 * (1 - t));
    paint.color = secondary;
    canvas.drawPath(
      Path()
        ..moveTo(124, 61)
        ..lineTo(162, 100)
        ..lineTo(124, 139),
      paint,
    );
    paint.color = primary;
    canvas.drawPath(
      Path()
        ..moveTo(84, 100)
        ..lineTo(99, 85)
        ..quadraticBezierTo(115, 72, 126, 89)
        ..quadraticBezierTo(136, 103, 116, 119),
      paint,
    );
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SyncMark oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
