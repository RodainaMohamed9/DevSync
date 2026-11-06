import 'package:devsync/core/theme/app_theme.dart';
import 'package:flutter/material.dart';


class DeveloperCard extends StatelessWidget {
  final String name;
  final String username;
  final String level;
  final List<String> skills;
  final int matchScore;
  final String reason;
  final String imageUrl;

  const DeveloperCard({
    super.key,
    required this.name,
    required this.username,
    required this.level,
    required this.skills,
    required this.matchScore,
    required this.reason,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 25, backgroundImage: NetworkImage(imageUrl)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(color: colors.textMain, fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(username, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: colors.secondary.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                      child: Text(level, style: TextStyle(color: colors.secondary, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 45, height: 45,
                    child: CircularProgressIndicator(
                      value: matchScore / 100,
                      backgroundColor: colors.elevated,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.success),
                      strokeWidth: 4,
                    ),
                  ),
                  Text('$matchScore%', style: TextStyle(color: colors.success, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: skills.map((s) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: colors.elevated, borderRadius: BorderRadius.circular(8)),
              child: Text(s, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
            )).toList(),
          ),
          const SizedBox(height: 16),
          Text(reason, style: TextStyle(color: colors.secondary, fontSize: 13, fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary.withOpacity(0.2),
              foregroundColor: colors.primary,
              elevation: 0,
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('View Profile', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}