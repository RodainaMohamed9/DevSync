import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';

class ProfileDataNotice extends StatelessWidget {
  const ProfileDataNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final screenWidth = ResponsiveLayout.metricsOf(context).width;

    return Container(
      padding: EdgeInsets.all(screenWidth * 0.03),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(screenWidth * 0.025),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: colors.primary,
            size: screenWidth * 0.045,
          ),
          SizedBox(width: screenWidth * 0.025),
          Expanded(
            child: Text(
              'Profile details are separate from public GitHub data.',
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: screenWidth * 0.03,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
