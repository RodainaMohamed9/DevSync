import '../../../developers/data/models/developer_match.dart';
import 'developer_card.dart';
import '../../../explore/explore_screen.dart';
import '../../../saved/widgets/saved_navigation.dart';
import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/features/home/data/models/home_user_model.dart';
import 'package:devsync/features/home/presention/cubit/home_cubit.dart';
import 'package:devsync/features/home/presention/widgets/collaboration_activity_section.dart';
import 'package:devsync/features/home/presention/widgets/explore_beyond_card.dart';
import 'package:devsync/features/home/presention/widgets/home_banner.dart';
import 'package:devsync/features/home/presention/widgets/home_header.dart';
import 'package:devsync/features/home/presention/widgets/picked_projects_section.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeBody extends StatelessWidget {
  final HomeUserModel user;
  final List<MatchedProject> matches;
  final RecommendationBundle? bundle;
  final bool matchingFailed;
  final List<DeveloperMatch> developers;
  final bool developerFailed;

  const HomeBody({
    super.key,
    required this.user,
    required this.matches,
    required this.bundle,
    required this.matchingFailed,
    required this.developers,
    required this.developerFailed,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;

    final horizontalPadding = screenWidth * 0.05;
    final verticalPadding = screenSize.height * 0.02;
    final contentWidth = screenWidth - (horizontalPadding * 2);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: context.read<HomeCubit>().loadUserData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: SizedBox(
              width: contentWidth,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: verticalPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeHeader(user: user),
                    SizedBox(height: screenSize.height * 0.025),
                    HomeBanner(
                      profileCompletion: user.profileCompletionPercent,
                      githubUsername: user.githubUsername,
                    ),
                    SizedBox(height: screenSize.height * 0.035),
                    PickedProjectsSection(
                      matches: matches,
                      bundle: bundle,
                      matchingFailed: matchingFailed,
                      onSeeAllPressed: () {
                        AppRoutes.openRecommendations(context);
                      },
                    ),
                    SizedBox(height: screenSize.height * 0.025),
                    ExploreBeyondCard(
                      onTap: () {
                        pushWithSavedProjects(context, const ExploreScreen());
                      },
                    ),
                    SizedBox(height: screenSize.height * 0.025),
                    Text('Developer matches', style: Theme.of(context).textTheme.titleLarge),
                    if (developerFailed) const Text('Unable to load developer matches. Pull to refresh.'),
                    for (final match in developers) DeveloperCard(match: match),
                    CollaborationActivitySection(
                      onViewRequestsPressed: () {
                        AppRoutes.openRequests(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}