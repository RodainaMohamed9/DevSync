import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/localization/tr_material.dart';

import 'profile_expandable_section.dart';

class ProfileRepositoriesSection extends StatelessWidget {
  final String githubUsername;
  const ProfileRepositoriesSection({super.key, required this.githubUsername});
  @override
  Widget build(BuildContext context) => ProfileExpandableSection(
    title: 'Repositories',
    subtitle: 'Browse your GitHub repository library',
    icon: Icons.code,
    children: [
      ListTile(
        title: const Text('All my repositories'),
        subtitle: const Text('Public repositories and optional private access'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => AppRoutes.openRepositories(context, githubUsername),
      ),
    ],
  );
}
