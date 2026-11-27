import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class ExploreBeyondCard extends StatelessWidget {
  final VoidCallback onTap;

  const ExploreBeyondCard({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;
    final textScale = screenWidth / 390;

    final backgroundColors = isDark
        ? [
      colors.primary.withValues(alpha: 0.16),
      colors.surface,
    ]
        : [
      colors.primary.withValues(alpha: 0.08),
      colors.primary.withValues(alpha: 0.04),
    ];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(screenWidth * 0.05),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.046,
          vertical: screenSize.height * 0.022,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: backgroundColors,
          ),
          borderRadius: BorderRadius.circular(screenWidth * 0.05),
          border: Border.all(
            color: colors.primary.withValues(
              alpha: isDark ? 0.25 : 0.12,
            ),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: screenWidth * 0.092,
              height: screenSize.height * 0.055,
              child: CustomPaint(
                painter: _NodesGraphPainter(
                  primaryColor: colors.primary,
                ),
              ),
            ),
            SizedBox(width: screenWidth * 0.035),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DISCOVER DIFFERENTLY',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 10 * textScale,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(height: screenSize.height * 0.006),
                  Text(
                    'Explore beyond your stack',
                    style: TextStyle(
                      color: colors.textMain,
                      fontSize: 16.5 * textScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenSize.height * 0.004),
                  Text(
                    'Find projects with one new skill to grow into.',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12 * textScale,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: screenWidth * 0.025),
            Icon(
              Icons.arrow_forward_rounded,
              color: colors.textMain,
              size: screenWidth * 0.052,
            ),
          ],
        ),
      ),
    );
  }
}

class _NodesGraphPainter extends CustomPainter {
  final Color primaryColor;

  _NodesGraphPainter({
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final leftPoint = Offset(6, size.height * 0.52);
    final topRightPoint = Offset(size.width - 6, 8);
    final bottomRightPoint = Offset(
      size.width - 6,
      size.height - 8,
    );

    final linePaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.18)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    canvas
      ..drawLine(leftPoint, topRightPoint, linePaint)
      ..drawLine(leftPoint, bottomRightPoint, linePaint);

    _drawRing(canvas, leftPoint, primaryColor);
    _drawRing(canvas, topRightPoint, const Color(0xFF0EA5E9));
    _drawRing(canvas, bottomRightPoint, const Color(0xFF10B981));
  }

  void _drawRing(Canvas canvas, Offset center, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, 4.2, paint);
  }

  @override
  bool shouldRepaint(covariant _NodesGraphPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor;
  }
}