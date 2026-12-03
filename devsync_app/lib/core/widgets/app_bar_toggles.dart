
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../localization/app_strings.dart';
import '../localization/locale_cubit.dart';
import '../theme/cubit/theme_cubit.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      tooltip: context.tr(isDark ? 'Light mode' : 'Dark mode'),
      icon: Icon(
        isDark
            ? Icons.light_mode_outlined
            : Icons.dark_mode_outlined,
      ),
      onPressed: () {
        context.read<ThemeCubit>().changeTheme(
          isDark ? ThemeMode.light : ThemeMode.dark,
        );
      },
    );
  }
}

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<LocaleCubit>().state.languageCode;

    return PopupMenuButton<String>(
      tooltip: context.tr('Language'),
      icon: const Icon(Icons.language),
      onSelected: (code) {
        context.read<LocaleCubit>().change(code);
      },
      itemBuilder: (_) => [
        for (final entry in LocaleCubit.names.entries)
          CheckedPopupMenuItem<String>(
            value: entry.key,
            checked: entry.key == current,
            child: Text(entry.value),
          ),
      ],
    );
  }
}
