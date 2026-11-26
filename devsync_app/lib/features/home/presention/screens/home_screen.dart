import 'package:devsync/features/developers/data/models/developer_match.dart';
import 'package:devsync/features/saved/widgets/saved_navigation.dart';
import 'dart:convert';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/presention/cubit/home_cubit.dart';
import 'package:devsync/features/home/presention/cubit/home_state.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';
import 'package:devsync/features/home/presention/widgets/home_banner.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/features/home/presention/widgets/home_header.dart';
import 'package:devsync/features/home/presention/widgets/picked_projects_section.dart';
import 'package:devsync/features/home/presention/widgets/explore_beyond_card.dart';
import 'package:devsync/features/home/presention/widgets/collaboration_activity_section.dart';
import 'package:devsync/features/requests/presention/screens/requests_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocProvider(
      create: (context) => HomeCubit()..loadUserData(),
      child: Scaffold(
        backgroundColor: colors.background,
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading || state is HomeInitial) {
              return Center(child: CircularProgressIndicator(color: colors.primary));
            }
            if (state is HomeError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message),
                    TextButton(
                      onPressed: context.read<HomeCubit>().loadUserData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            if (state is HomeLoaded) {
              return _HomeBody(
                userData: state.userData,
                matches: state.matches,
                bundle: state.bundle,
                matchingFailed: state.matchingFailed,
                developers: state.developers,
                developerFailed: state.developerFailed,
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  final Map<String, dynamic> userData;
  final List<MatchedProject> matches;
  final RecommendationBundle? bundle;
  final bool matchingFailed;
  final List<DeveloperMatch> developers;
  final bool developerFailed;

  const _HomeBody({
    required this.userData,
    required this.matches,
    required this.bundle,
    required this.matchingFailed,
    required this.developers,
    required this.developerFailed,
  });

  double _calculateProfileCompletion() {
    double completion = 0.0;
    if (userData['displayName'] != null && userData['displayName'].toString().isNotEmpty) completion += 0.2;
    if (userData['photoBase64'] != null && userData['photoBase64'].toString().isNotEmpty) completion += 0.2;
    if (userData['bio'] != null && userData['bio'].toString().isNotEmpty) completion += 0.2;
    if (userData['skills'] != null && userData['skills'] is List && (userData['skills'] as List).isNotEmpty) completion += 0.2;
    if (userData['githubUsername'] != null && userData['githubUsername'].toString().isNotEmpty) completion += 0.2;
    return completion;
  }

  @override
  Widget build(BuildContext context) {
    final name = userData['displayName'] ?? 'Developer';
    final base64Image = userData['photoBase64']?.toString();
    final rawSkills = userData['skills'];
    final skills = rawSkills is List ? rawSkills.whereType<String>().toList() : <String>[];
    final double profileCompletion = _calculateProfileCompletion();

    ImageProvider? profileImage;
    if (base64Image != null && base64Image.isNotEmpty) {
      try {
        profileImage = MemoryImage(base64Decode(base64Image));
      } catch (e) {
        debugPrint('Error decoding image');
      }
    }

    final photoUrl = Uri.tryParse(userData['photoUrl']?.toString() ?? '');
    if (profileImage == null && photoUrl?.scheme == 'https') {
      profileImage = NetworkImage(photoUrl.toString());
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: context.read<HomeCubit>().loadUserData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeader(userData: userData),
                  const SizedBox(height: 24),
                  HomeBanner(
                    profileCompletion: (profileCompletion * 100).round(),
                    skillsCount: skills.length,
                    matchesCount: matches.length,
                    githubUsername: userData['githubUsername']?.toString(),
                    onExplorePressed: () {
                      pushWithSavedProjects(context, const RecommendationsScreen());
                    },
                  ),
                  const SizedBox(height: 32),
                  PickedProjectsSection(
                    matches: matches,
                    bundle: bundle,
                    matchingFailed: matchingFailed,
                    onSeeAllPressed: () {
                      pushWithSavedProjects(context, const RecommendationsScreen());
                    },
                  ),
                  const SizedBox(height: 24),
                  ExploreBeyondCard(
                    onTap: () {
                      pushWithSavedProjects(context, const RecommendationsScreen());
                    },
                  ),
                  const SizedBox(height: 24),
                  CollaborationActivitySection(
                    onViewRequestsPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RequestsScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}