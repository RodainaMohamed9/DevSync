import 'dart:convert';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/home/presention/cubit/home_cubit.dart';
import 'package:devsync/features/home/presention/cubit/home_state.dart';
import 'package:devsync/features/home/presention/widgets/developer_card.dart';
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
              return Center(child: Text(state.message, style: TextStyle(color: colors.error)));
            }
            if (state is HomeLoaded) {
              return _HomeBody(userData: state.userData, recommendations: state.recommendations);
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
  final List<dynamic> recommendations; 

  const _HomeBody({required this.userData, required this.recommendations});

  double _calculateProfileCompletion() {
    double completion = 0.0;
    if (userData['displayName'] != null && userData['displayName'].toString().isNotEmpty) completion += 0.2;
    if (userData['photoBase64'] != null && userData['photoBase64'].toString().isNotEmpty) completion += 0.2;
    if (userData['bio'] != null && userData['bio'].toString().isNotEmpty) completion += 0.2;
    if (userData['skills'] != null && (userData['skills'] as List).isNotEmpty) completion += 0.2;
    if (userData['githubUsername'] != null && userData['githubUsername'].toString().isNotEmpty) completion += 0.2;
    return completion;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;
    final name = userData['displayName'] ?? 'Developer';
    final String? base64Image = userData['photoBase64'];
    final List<String> skills = List<String>.from(userData['skills'] ?? []);
    final double profileCompletion = _calculateProfileCompletion();
    
    ImageProvider? profileImage;
    if (base64Image != null && base64Image.isNotEmpty) {
      try {
        profileImage = MemoryImage(base64Decode(base64Image));
      } catch (e) {
        debugPrint('Error decoding image');
      }
    }

    return SafeArea(
      child: SingleChildScrollView(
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
                  matchesCount: recommendations.length,
                  onExplorePressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RecommendationsScreen(userProfile: {'skills': skills, 'level': userData['level'] ?? 'Beginner'}),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recommended Projects', style: TextStyle(color: colors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => RecommendationsScreen(userProfile: {'skills': skills, 'level': userData['level'] ?? 'Beginner'})),
                        );
                      },
                      child: Text('See all >', style: TextStyle(color: colors.secondary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                
                if (recommendations.isEmpty)
                  Text('No recommendations yet. Add more skills!', style: TextStyle(color: colors.textSecondary))
                else
                  ...recommendations.take(2).map((rec) => RecommendationCard(
                    recommendation: rec,
                    projectData: _getProjectData(rec.projectId),
                  )).toList(),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recommended Developers', style: TextStyle(color: colors.textMain, fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {},
                      child: Text('See all >', style: TextStyle(color: colors.secondary)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                const DeveloperCard(
                  name: 'Sofia Reyes',
                  username: '@sofiar_dev',
                  level: 'Mid-level',
                  skills: ['Flutter', 'Dart', 'Firebase', 'UI/UX'],
                  matchScore: 88,
                  reason: 'Complementary skills — you focus on backend while Sofia excels at mobile UI.',
                  imageUrl: 'https://i.pravatar.cc/150?img=5',
                ),
                
                const DeveloperCard(
                  name: 'Kai Nakamura',
                  username: '@kai_builds',
                  level: 'Senior',
                  skills: ['Rust', 'TypeScript', 'Go', 'WebAssembly'],
                  matchScore: 92,
                  reason: 'Strong pair — Kai\'s systems expertise would level up your projects.',
                  imageUrl: 'https://i.pravatar.cc/150?img=11',
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _getProjectData(String id) {
    switch (id) {
      case 'p1': return {"title": "OpenStudy", "owner": "openstudy-org", "description": "A collaborative learning platform for students to share notes and study together.", "skills": ["Flutter", "Firebase", "UI/UX"], "difficulty": "Beginner-friendly"};
      case 'p2': return {"title": "CommitGarden", "owner": "commitgarden", "description": "A tool for tracking open-source contributions and visualizing your GitHub activity.", "skills": ["React", "Node.js", "GitHub API"], "difficulty": "Intermediate"};
      case 'p3': return {"title": "LocalLoop", "owner": "localloop-team", "description": "A community-focused mobile application to connect neighbors for local events.", "skills": ["Flutter", "Google Maps", "REST APIs"], "difficulty": "Intermediate"};
      case 'p4': return {"title": "CodeBridge", "owner": "codebridge-io", "description": "A developer onboarding toolkit to help beginners make their first open-source contribution.", "skills": ["TypeScript", "Next.js", "Markdown"], "difficulty": "Beginner-friendly"};
      default: return {"title": "Unknown", "owner": "unknown", "description": "No description", "skills": [], "difficulty": "Beginner"};
    }
  }
}