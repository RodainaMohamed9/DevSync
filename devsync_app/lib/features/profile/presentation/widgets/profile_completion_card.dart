import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/localization/tr_material.dart';

class ProfileCompletionCard extends StatelessWidget {
  final double percentage;
  final String hintText;

  const ProfileCompletionCard({
    super.key,
    required this.percentage,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final progress = percentage.clamp(0.0, 1.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Profile strength',
                style: TextStyle(color: colors.textSecondary, fontSize: 13),
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: colors.elevated,
            color: progress == 1 ? colors.success : colors.primary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          hintText,
          style: TextStyle(color: colors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}
