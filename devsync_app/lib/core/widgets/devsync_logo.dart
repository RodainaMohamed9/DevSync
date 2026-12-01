import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../../features/splash/sync_mark.dart';

class DevSyncLogo extends StatelessWidget {
  const DevSyncLogo({super.key, this.size = 42});
  final double size;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.extension<DevSyncColors>();
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c?.elevated ?? theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(size * .25),
        ),
        child: Padding(
          padding: EdgeInsets.all(size * .07),
          child: CustomPaint(
            painter: SyncMark(
              1,
              primary: c?.primary ?? theme.colorScheme.primary,
              secondary: c?.success ?? theme.colorScheme.secondary,
            ),
          ),
        ),
      ),
    );
  }
}
