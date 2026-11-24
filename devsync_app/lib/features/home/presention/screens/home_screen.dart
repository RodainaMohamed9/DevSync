import 'package:devsync/features/home/presention/widgets/developer_card.dart';
import 'package:devsync/features/developers/data/models/developer_match.dart';
import 'package:devsync/features/saved/widgets/saved_navigation.dart';
import 'dart:convert';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/presention/cubit/home_cubit.dart';
import 'package:devsync/features/home/presention/cubit/home_state.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';
import 'package:devsync/features/home/presention/widgets/home_banner.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:devsync/features/recommendations/widgets/recommendation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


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
              return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(state.message), TextButton(onPressed: context.read<HomeCubit>().loadUserData, child: const Text('Retry'))]));
            }
            if (state is HomeLoaded) {
              return _HomeBody(userData: state.userData, matches: state.matches, bundle: state.bundle, matchingFailed: state.matchingFailed, developers: state.developers, developerFailed: state.developerFailed);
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

  const _HomeBody({required this.userData, required this.matches, required this.bundle, required this.matchingFailed, required this.developers, required this.developerFailed});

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
    final colors = Theme.of(context).extension<DevSyncColors>()!;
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
    if (profileImage == null && photoUrl?.scheme == 'https') { profileImage = NetworkImage(photoUrl.toString()); }
    return SafeArea(
      child: RefreshIndicator(onRefresh: context.read<HomeCubit>().loadUserData, child: SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20.0),
        child: Center( 
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hey, $name 👋', style: TextStyle(color: colors.textMain, fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('Your next great collaboration starts here.', style: TextStyle(color: colors.textSecondary, fontSize: 14)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle),
                      child: Icon(Icons.notifications_none, color: colors.textMain),
                    ),
                    const SizedBox(width: 12),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: colors.primary,
                      backgroundImage: profileImage,
                      child: profileImage == null ? const Icon(Icons.person, color: Colors.white) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                HomeBanner(
                  profileCompletion: profileCompletion,
                  skillsCount: skills.length,
                  matchesCount: matches.length,
                  onExplorePressed: () {
                    pushWithSavedProjects(context, const RecommendationsScreen());
                  },
                ),
                const SizedBox(height: 32),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recommended Projects', style: TextStyle(color: colors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        pushWithSavedProjects(context, const RecommendationsScreen());
                      },
                      child: Text('See all >', style: TextStyle(color: colors.secondary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                if (bundle != null) Text(bundle!.result.sourceLabel),
                if (bundle?.discovery.hasPartialFailure == true) const Text('Some project sources are unavailable.'),
                if (matchingFailed) const Text('Recommendations unavailable. Pull down to retry.')
                else if (matches.isEmpty) const Text('No recommendations found.')
                else ...matches.take(2).map((match) => RecommendationCard(
                  project: match.project, result: bundle?.result, recommendation: match.recommendation,
                  projectData: match.project.toCardMap(),
                )),
                const SizedBox(height: 24),
                Text('Recommended Developers', style: TextStyle(color: colors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
                const Text('Skill-based similarity'),
                if (developerFailed) const Text('Developer discovery unavailable. Pull down to retry.')
                else if (developers.isEmpty) const Text('No discoverable developers with shared skills yet.')
                else ...developers.map((match) => DeveloperCard(match: match)),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      )),
    );
  }
}
