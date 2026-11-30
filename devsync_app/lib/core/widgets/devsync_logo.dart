import 'package:flutter/material.dart';

class DevSyncLogo extends StatelessWidget {
  const DevSyncLogo({super.key, this.size = 42});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF1EEFF),
        borderRadius: BorderRadius.circular(size * .25),
      ),
      child: Image.asset(
        'assets/devsync_logo.png',
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    ),
  );
}
