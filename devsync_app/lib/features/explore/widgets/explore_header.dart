import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../core/theme/app_theme.dart';

class ExploreHeader extends StatelessWidget {
  final Future<void> Function() onProjectCreated;

  const ExploreHeader({super.key, required this.onProjectCreated});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Explore projects',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.4,
                    color: colors.textMain,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Create project',
                style: IconButton.styleFrom(
                  backgroundColor: colors.surface,
                  foregroundColor: colors.primary,
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                    side: BorderSide(color: colors.border),
                  ),
                ),
                onPressed: () async {
                  final created = await AppRoutes.openProjectForm(context);
                  if (!context.mounted) return;
                  if (created == true) await onProjectCreated();
                },
                icon: const Icon(Icons.add_rounded, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
