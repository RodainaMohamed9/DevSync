import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class ExploreBeyondCard extends StatelessWidget {
  final VoidCallback onTap;

  const ExploreBeyondCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    colors.primary.withValues(alpha: 0.16),
                    colors.surface,
                  ]
                : [
                    colors.primary.withValues(alpha: 0.08),
                    colors.primary.withValues(alpha: 0.04),
                  ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colors.primary.withValues(alpha: isDark ? 0.25 : 0.12),
          ),
        ),
        child: Row(
          children: [
            // 3 Connected Nodes Graphic (Left)
            SizedBox(
              width: 36,
              height: 44,
              child: CustomPaint(
                painter: _NodesGraphPainter(primaryColor: colors.primary),
              ),
            ),
            const SizedBox(width: 14),
            // Center Texts
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DISCOVER DIFFERENTLY',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Explore beyond your stack',
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Find projects with one new skill to grow into.',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Right Arrow
            Icon(
              Icons.arrow_forward_rounded,
              color: colors.textMain,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _NodesGraphPainter extends CustomPainter {
  final Color primaryColor;

  _NodesGraphPainter({required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final pLeft = Offset(6, size.height * 0.52);
    final pTopRight = Offset(size.width - 6, 8);
    final pBottomRight = Offset(size.width - 6, size.height - 8);

    final linePaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.18)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(pLeft, pTopRight, linePaint);
    canvas.drawLine(pLeft, pBottomRight, linePaint);

    void drawRing(Offset center, Color color) {
      final ringPaint = Paint()
        ..color = color
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(center, 4.2, ringPaint);
    }

    drawRing(pLeft, primaryColor);
    drawRing(pTopRight, const Color(0xFF0EA5E9));
    drawRing(pBottomRight, const Color(0xFF10B981));
  }

  @override
  bool shouldRepaint(covariant _NodesGraphPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor;
}