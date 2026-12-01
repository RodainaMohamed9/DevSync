import 'package:flutter/material.dart';

class OnboardingArt extends StatefulWidget {
  final int page;
  final bool active, reduced;
  const OnboardingArt({
    super.key,
    required this.page,
    required this.active,
    required this.reduced,
  });
  @override
  State<OnboardingArt> createState() => _OnboardingArtState();
}

class _OnboardingArtState extends State<OnboardingArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  void _update() {
    if (widget.reduced) {
      _controller.value = 1;
    } else if (widget.active) {
      _controller.forward(from: 0);
    } else {
      _controller.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void didUpdateWidget(covariant OnboardingArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active ||
        oldWidget.reduced != widget.reduced) {
      _update();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => CustomPaint(
          painter: _Art(
            widget.page,
            _controller.value,
            Theme.of(context).colorScheme,
          ),
        ),
      ),
    ),
  );
}

class _Art extends CustomPainter {
  final int page;
  final double progress;
  final ColorScheme scheme;
  _Art(this.page, this.progress, this.scheme);
  double phase(int i) => Curves.easeOutCubic.transform(
    ((progress - i * .10) / .42).clamp(0.0, 1.0).toDouble(),
  );
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 300);
    final purple = scheme.primary;
    final p = Paint();
    canvas.drawCircle(
      const Offset(150, 150),
      120,
      p..color = scheme.surfaceContainerHighest,
    );
    void line(Offset a, Offset b, double t) {
      canvas.drawLine(
        a,
        Offset.lerp(a, b, t)!,
        p
          ..color = purple.withValues(alpha: .45)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }

    void node(Offset at, double t, {bool person = false, bool main = false}) {
      if (t <= 0) return;
      final r = (main ? 29.0 : 22.0) * t;
      canvas.drawCircle(at, r, p..color = main ? purple : scheme.surface);
      final ink = main ? scheme.onPrimary : purple;
      if (person) {
        canvas.drawCircle(at + Offset(0, -5 * t), 5 * t, p..color = ink);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: at + Offset(0, 7 * t),
              width: 19 * t,
              height: 9 * t,
            ),
            Radius.circular(5 * t),
          ),
          p,
        );
      } else {
        canvas.drawLine(
          at + Offset(-7 * t, 0),
          at + Offset(-2 * t, 5 * t),
          p
            ..color = ink
            ..strokeWidth = 3 * t,
        );
        canvas.drawLine(
          at + Offset(-2 * t, 5 * t),
          at + Offset(8 * t, -6 * t),
          p,
        );
      }
    }

    if (page == 0) {
      const center = Offset(150, 150);
      const ends = [
        Offset(75, 75),
        Offset(225, 75),
        Offset(75, 225),
        Offset(225, 225),
      ];
      for (var i = 0; i < ends.length; i++) {
        line(center, ends[i], phase(i + 1));
        node(
          Offset.lerp(center, ends[i], phase(i + 1))!,
          phase(i + 1),
          person: true,
        );
      }
      node(center, phase(0), person: true, main: true);
    } else if (page == 1) {
      for (var i = 0; i < 3; i++) {
        final t = phase(i);
        final y = 45.0 + i * 56 + 45 * (1 - t);
        final x = 35.0 + i * 12;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, 205, 76),
            const Radius.circular(15),
          ),
          p..color = scheme.surface.withValues(alpha: t),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 15, y + 18, 38, 38),
            const Radius.circular(10),
          ),
          p..color = purple.withValues(alpha: .15 * t),
        );
        for (var j = 0; j < 2; j++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                x + 66,
                y + 22 + j * 16,
                (j == 0 ? 105 : 75) * t,
                6,
              ),
              const Radius.circular(3),
            ),
            p..color = purple.withValues(alpha: .35 * t),
          );
        }
      }
      node(const Offset(244, 212), phase(5), main: true);
    } else {
      const points = [
        Offset(150, 250),
        Offset(150, 185),
        Offset(85, 120),
        Offset(215, 120),
        Offset(150, 48),
      ];
      const edges = [
        [0, 1],
        [1, 2],
        [1, 3],
        [2, 4],
        [3, 4],
      ];
      for (var i = 0; i < edges.length; i++) {
        line(points[edges[i][0]], points[edges[i][1]], phase(i + 1));
      }
      for (var i = 0; i < points.length; i++) {
        node(points[i], phase(i + 1), main: i == 4);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Art oldDelegate) =>
      oldDelegate.page != page ||
      oldDelegate.progress != progress ||
      oldDelegate.scheme != scheme;
}
