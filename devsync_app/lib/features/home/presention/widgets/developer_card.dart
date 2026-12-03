import 'package:devsync/features/developers/data/repositories/developer_repository.dart';
import 'package:devsync/features/developers/data/models/developer_match.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:devsync/features/developers/presentation/widgets/public_profile_avatar.dart';
import 'package:devsync/features/developers/data/models/public_developer_model.dart';

class DeveloperCard extends StatelessWidget {
  final DeveloperMatch match;
  const DeveloperCard({super.key, required this.match});
  String get name => match.developer.displayName;
  String get username => '@${match.developer.username}';
  String get level => PublicDeveloperModel.displayLevel(match.developer.level);
  List<String> get skills => match.developer.skills;
  int get matchScore => match.score;
  String get reason => match.reason;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PublicProfileAvatar(
                key: ValueKey(match.developer.uid),
                uid: match.developer.uid,
                name: name,
                photoUrl: match.developer.photoUrl,
                size: 50,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: colors.textMain,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      username,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        level,
                        style: TextStyle(
                          color: colors.secondary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 45,
                    height: 45,
                    child: CircularProgressIndicator(
                      value: matchScore / 100,
                      backgroundColor: colors.elevated,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.success),
                      strokeWidth: 4,
                    ),
                  ),
                  Text(
                    '$matchScore%',
                    style: TextStyle(
                      color: colors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Shared skills'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: match.sharedSkills
                .map(
                  (s) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.elevated,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          if (match.additionalSkills.isNotEmpty) ...[
            const Text('Complementary profile skills'),
            Wrap(
              spacing: 6,
              children: match.additionalSkills
                  .map((s) => Chip(label: Text(s)))
                  .toList(),
            ),
          ],
          Text(
            'Skill overlap: $matchScore%. Based on shared skills divided by all distinct skills; not a prediction of teamwork.',
            style: TextStyle(
              color: colors.secondary,
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              try {
                final profile = await DeveloperRepository().getDeveloper(
                  match.developer.uid,
                );
                if (!context.mounted) return;
                if (profile == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profile no longer discoverable.'),
                    ),
                  );
                  return;
                }
                await showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(profile.displayName),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: PublicProfileAvatar(
                              key: ValueKey(profile.uid),
                              uid: profile.uid,
                              name: profile.displayName,
                              photoUrl: profile.photoUrl,
                              size: 72,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text('@${profile.username}'),
                          Text(profile.level),
                          Text(profile.bio),
                          Text(profile.skills.join(', ')),
                          if (profile.githubUsername.isNotEmpty)
                            SelectableText('GitHub: ${profile.githubUsername}'),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Unable to load profile.')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary.withValues(alpha: 0.2),
              foregroundColor: colors.primary,
              elevation: 0,
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'View Profile',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
