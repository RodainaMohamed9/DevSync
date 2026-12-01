import 'package:devsync/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/data/models/home_user_model.dart';
import 'package:devsync/features/home/presention/cubit/home_cubit.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';

import '../../../developers/data/models/developer_match.dart';
import 'home_roadmap_card.dart';
import '../../../recommendations/widgets/recommendation_card.dart';
import 'developer_card.dart';
import 'home_header.dart';
import 'collaboration_activity_section.dart';

class HomeBody extends StatelessWidget {
  final HomeUserModel user;
  final List<MatchedProject> matches;
  final RecommendationBundle? bundle;
  final bool matchingFailed, developerFailed;
  final List<DeveloperMatch> developers;
  final VoidCallback? onExplore, onMatches, onRequests;
  final ValueChanged<bool>? onNotificationRequest;
  const HomeBody({
    super.key,
    required this.user,
    required this.matches,
    required this.bundle,
    required this.matchingFailed,
    required this.developers,
    required this.developerFailed,
    this.onExplore,
    this.onMatches,
    this.onRequests,
    this.onNotificationRequest,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: context.read<HomeCubit>().loadUserData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeHeader(
                      user: user,
                      onNotificationRequest: onNotificationRequest,
                    ),
                    const SizedBox(height: 24),
                    HomeRoadmapCard(skills: user.skills),
                    const SizedBox(height: 12),
                    _Shortcut(
                      icon: Icons.task_alt_outlined,
                      title: 'My tasks',
                      onTap: () => AppRoutes.openMyTasks(context),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _Shortcut(
                            icon: Icons.explore_outlined,
                            title: 'Explore',
                            onTap: onExplore,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Shortcut(
                            icon: Icons.hub_outlined,
                            title: 'Matches',
                            onTap: onMatches,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Picked for your skills',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        TextButton(
                          onPressed: onMatches,
                          child: const Text('See all'),
                        ),
                      ],
                    ),
                    if (matchingFailed)
                      const Text(
                        'Recommendations unavailable. Pull down to retry.',
                      )
                    else if (matches.isEmpty)
                      const Text(
                        'No recommendations yet. Explore projects to get started.',
                      )
                    else
                      for (final match in matches.take(2))
                        RecommendationCard(
                          project: match.project,
                          recommendation: match.recommendation,
                          result: bundle?.result,
                          projectData: match.project.toCardMap(),
                        ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Developers to explore',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        TextButton(
                          onPressed: onMatches,
                          child: const Text('See all'),
                        ),
                      ],
                    ),
                    if (developerFailed)
                      const Text(
                        'Developer matches unavailable. Pull down to retry.',
                      )
                    else if (developers.isEmpty)
                      const Text('No compatible profiles found yet.')
                    else
                      DeveloperCard(match: developers.first),
                    const SizedBox(height: 24),
                    CollaborationActivitySection(
                      onViewRequestsPressed: onRequests ?? () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  const _Shortcut({required this.icon, required this.title, this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: c.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: c.textMain,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: c.textSecondary, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
