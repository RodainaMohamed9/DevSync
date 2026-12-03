import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/localization/tr_material.dart';

class HomeMessage extends StatelessWidget {
  final String message;
  final VoidCallback onPressed;

  const HomeMessage({
    super.key,
    required this.message,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenSize = ResponsiveLayout.metricsOf(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(screenSize.width * 0.06),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.textMain,
                fontSize: screenSize.width * 0.038,
              ),
            ),
            SizedBox(height: screenSize.height * 0.015),
            TextButton(onPressed: onPressed, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
