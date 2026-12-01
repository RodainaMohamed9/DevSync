part of 'profile_view.dart';

void _showThemeDialog(BuildContext context) {
  final screenWidth = ResponsiveLayout.metricsOf(context).width;

  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).extension<DevSyncColors>()!.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(screenWidth * 0.05),
      ),
    ),
    builder: (context) {
      final colors = Theme.of(context).extension<DevSyncColors>()!;

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(screenWidth * 0.04),
              child: Text(
                'Choose Theme',
                style: TextStyle(
                  color: colors.textMain,
                  fontSize: screenWidth * 0.045,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            ListTile(
              leading: Icon(
                Icons.settings_suggest,
                color: colors.textMain,
                size: screenWidth * 0.06,
              ),
              title: Text(
                'System Default',
                style: TextStyle(
                  color: colors.textMain,
                  fontSize: screenWidth * 0.038,
                ),
              ),
              onTap: () {
                context.read<ThemeCubit>().changeTheme(ThemeMode.system);
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: Icon(
                Icons.light_mode,
                color: colors.textMain,
                size: screenWidth * 0.06,
              ),
              title: Text(
                'Light',
                style: TextStyle(
                  color: colors.textMain,
                  fontSize: screenWidth * 0.038,
                ),
              ),
              onTap: () {
                context.read<ThemeCubit>().changeTheme(ThemeMode.light);
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: Icon(
                Icons.dark_mode,
                color: colors.textMain,
                size: screenWidth * 0.06,
              ),
              title: Text(
                'Dark',
                style: TextStyle(
                  color: colors.textMain,
                  fontSize: screenWidth * 0.038,
                ),
              ),
              onTap: () {
                context.read<ThemeCubit>().changeTheme(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      );
    },
  );
}
