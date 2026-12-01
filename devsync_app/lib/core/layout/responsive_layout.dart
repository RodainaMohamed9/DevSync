import 'package:flutter/material.dart';

/// Window breakpoints are logical pixels, not device model or physical pixels.
abstract final class ResponsiveLayout {
  static const double railBreakpoint = 840;
  static const double expandedRailBreakpoint = 1200;
  static const double contentMaxWidth = 960;
  static const double authMaxWidth = 560;

  static bool useRail(Size window) =>
      window.width >= railBreakpoint && window.height >= 500;

  static bool useExpandedRail(Size window) =>
      useRail(window) && window.width >= expandedRailBreakpoint;

  /// Bounded reference sizes for legacy proportional spacing and type only.
  /// Do not use these for actual layout constraints, breakpoints or graph sizes.
  static Size metrics(Size window) => Size(
    window.width.clamp(320.0, 420.0).toDouble(),
    window.height.clamp(600.0, 820.0).toDouble(),
  );

  static Size metricsOf(BuildContext context) =>
      metrics(MediaQuery.sizeOf(context));
}

/// Keep content readable at desktop widths without altering MediaQuery,
/// system insets, text scaling, route state or keyboard handling.
class ResponsiveFrame extends StatelessWidget {
  const ResponsiveFrame({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveLayout.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox.expand(child: child),
    ),
  );
}

/// Action buttons use actual parent width. Narrow windows and large text
/// stack them vertically rather than shrinking labels or clipping content.
class ResponsiveActions extends StatelessWidget {
  const ResponsiveActions({
    super.key,
    required this.children,
    this.minItemWidth = 140,
    this.gap = 12,
  });

  final List<Widget> children;
  final double minItemWidth;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
      final requiredWidth =
          children.length * minItemWidth * scale + (children.length - 1) * gap;
      if (!constraints.hasBoundedWidth ||
          constraints.maxWidth < requiredWidth) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(height: gap),
              children[i],
            ],
          ],
        );
      }
      return Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(child: children[i]),
          ],
        ],
      );
    },
  );
}
