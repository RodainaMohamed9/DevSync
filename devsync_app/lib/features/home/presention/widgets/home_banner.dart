import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/localization/tr_material.dart';

class HomeBanner extends StatelessWidget {
  final int profileCompletion;
  final String? githubUsername;
  final VoidCallback? onExplore;
  const HomeBanner({
    super.key,
    required this.profileCompletion,
    this.githubUsername,
    this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final progress = profileCompletion.clamp(0, 100);
    final username = (githubUsername ?? '').trim();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_outlined, color: c.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'DEVSYNC INTELLIGENCE',
                  style: TextStyle(
                    color: c.primary,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Build what fits you.',
            style: TextStyle(
              color: c.textMain,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Discover projects matched to your skills.',
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          if (onExplore != null)
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.arrow_outward_rounded, size: 18),
              label: const Text('View recommendations'),
              style: FilledButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: Colors.white,
              ),
            ),
          const SizedBox(height: 16),
          Divider(color: c.border, height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Profile strength',
                  style: TextStyle(color: c.textSecondary, fontSize: 12),
                ),
              ),
              Text(
                '$progress%',
                style: TextStyle(color: c.primary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress / 100,
              minHeight: 5,
              backgroundColor: c.elevated,
              color: c.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            username.isEmpty
                ? 'Add your GitHub username in Profile'
                : 'GitHub · @$username',
            style: TextStyle(color: c.textSecondary, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
