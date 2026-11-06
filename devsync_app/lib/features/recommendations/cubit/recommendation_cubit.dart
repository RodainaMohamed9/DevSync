import 'package:devsync/core/services/ai_service.dart';
import 'package:devsync/features/recommendations/cubit/recommendation_state.dart'
    show
        RecommendationInitial,
        RecommendationLoading,
        RecommendationLoaded,
        RecommendationError,
        RecommendationState;
import 'package:flutter_bloc/flutter_bloc.dart';

class RecommendationCubit extends Cubit<RecommendationState> {
  final AIService _aiService = AIService();

  RecommendationCubit() : super(RecommendationInitial());

  Future<void> fetchRecommendations(Map<String, dynamic> userProfile) async {
    emit(RecommendationLoading());

    try {
      // For now, we use mock projects. Later, we can fetch these from Firestore.
      final mockProjects = [
        {
          "projectId": "p1",
          "title": "FlutterFlow",
          "owner": "flutter-community",
          "description": "A visual app builder for Flutter that lets developers create beautiful UIs with drag-and-drop.",
          "requiredSkills": ["Flutter", "Dart", "UI"],
          "difficulty": "Intermediate",
        },
        {
          "projectId": "p2",
          "title": "OpenAgent",
          "owner": "ai-labs",
          "description": "Open-source framework for building autonomous AI agents with tool use and memory.",
          "requiredSkills": ["Python", "AI", "LLM"],
          "difficulty": "Advanced",
        },
        {
          "projectId": "p3",
          "title": "DevBoard",
          "owner": "devtools-io",
          "description": "A unified developer dashboard for tracking PRs, issues, and CI/CD status across multiple repos.",
          "requiredSkills": ["React", "TypeScript", "Node.js"],
          "difficulty": "Intermediate",
        },
      ];

      final recommendations = await _aiService.getRecommendations(
        developerProfile: userProfile,
        candidateProjects: mockProjects,
      );

      emit(RecommendationLoaded(recommendations));
    } catch (e) {
      emit(RecommendationError(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
