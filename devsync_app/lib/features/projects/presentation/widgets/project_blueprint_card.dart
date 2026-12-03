import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/theme/app_theme.dart';

class ProjectBlueprintCard extends StatelessWidget {
  final String repositoryUrl;
  const ProjectBlueprintCard({super.key, required this.repositoryUrl});

  static String? repositoryName(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'github.com' ||
        uri.hasPort ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.length != 2) {
      return null;
    }
    final name = uri.pathSegments.join('/');
    return RegExp(r'^[A-Za-z0-9-]{1,39}/[A-Za-z0-9_.-]{1,100}$')
                .hasMatch(name) &&
            !uri.pathSegments.any((s) => s == '.' || s == '..')
        ? name
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final name = repositoryName(repositoryUrl);
    if (name == null) return const SizedBox.shrink();
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.route_outlined, color: c.success, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'PROJECT BLUEPRINT',
                    style: TextStyle(
                      color: c.success,
                      fontSize: 11,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Want to build something like this?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Turn this public repository into a learning path based on your skills. Discover its stack, fill the gaps, and build your own version.',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => AppRoutes.openBlueprint(context, name),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Learn to build this'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
