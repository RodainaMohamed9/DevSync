
import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/data/models/home_user_model.dart';
import 'package:devsync/features/home/presention/cubit/home_cubit.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';

import 'home_active_projects_section.dart';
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
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final horizontalPadding =
    (screenWidth * 0.05).clamp(12.0, 24.0);

    final verticalPadding =
    (screenHeight * 0.025).clamp(12.0, 24.0);

    final sectionSpacing =
    (screenHeight * 0.025).clamp(14.0, 28.0);

    final smallSpacing =
    (screenHeight * 0.012).clamp(8.0, 14.0);

    final titleFontSize =
    (screenWidth * 0.047).clamp(16.0, 24.0);

    final isTablet = screenWidth >= 600;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: context.read<HomeCubit>().loadUserData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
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

                    SizedBox(height: sectionSpacing),

                    HomeRoadmapCard(
                      skills: user.skills,
                    ),

                    SizedBox(height: smallSpacing),

                    _Shortcut(
                      icon: Icons.task_alt_outlined,
                      title: 'My tasks',
                      onTap: () => AppRoutes.openMyTasks(context),
                    ),

                    SizedBox(height: smallSpacing),

                    const HomeActiveProjectsSection(),

                    SizedBox(height: smallSpacing),

                    ResponsiveActions(
                      minItemWidth: isTablet ? 180 : 145,
                      gap: screenWidth * 0.025,
                      children: [
                        _Shortcut(
                          icon: Icons.explore_outlined,
                          title: 'Explore',
                          onTap: onExplore,
                        ),
                        _Shortcut(
                          icon: Icons.hub_outlined,
                          title: 'Matches',
                          onTap: onMatches,
                        ),
                      ],
                    ),

                    SizedBox(height: sectionSpacing),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Picked for your skills',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                              fontSize: titleFontSize,
                            ),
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

                    SizedBox(height: sectionSpacing),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Developers to explore',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                              fontSize: titleFontSize,
                            ),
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
                      const Text(
                        'No compatible profiles found yet.',
                      )
                    else
                      DeveloperCard(
                        match: developers.first,
                      ),

                    SizedBox(height: sectionSpacing),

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

  const _Shortcut({
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    final screenWidth = MediaQuery.of(context).size.width;

    final padding =
    (screenWidth * 0.038).clamp(10.0, 20.0);

    final iconSize =
    (screenWidth * 0.055).clamp(18.0, 26.0);

    final fontSize =
    (screenWidth * 0.037).clamp(12.0, 17.0);

    final radius =
    (screenWidth * 0.043).clamp(12.0, 20.0);

    final spacing =
    (screenWidth * 0.022).clamp(6.0, 12.0);

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Row(
            children: [
              Icon(
                icon,
                color: colors.primary,
                size: iconSize,
              ),

              SizedBox(width: spacing),

              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.textMain,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Icon(
                Icons.chevron_right,
                color: colors.textSecondary,
                size: iconSize * 0.85,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
