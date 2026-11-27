
import '../models/recommendation_model.dart';
import '../models/recommendation_result.dart';
import '../repositories/recommendation_repository.dart';

abstract class RecommendationStates {}

class RecommendationInitialState extends RecommendationStates {}

class RecommendationLoadingState extends RecommendationStates {}

class RecommendationEmptyState extends RecommendationStates {}

class RecommendationSuccessState extends RecommendationStates {
  final RecommendationBundle bundle;

  RecommendationSuccessState({
    required this.bundle,
  });

  List<MatchedProject> get matches => bundle.matches;

  List<Recommendation> get recommendations =>
      bundle.result.recommendations;

  RecommendationResult get result => bundle.result;

  bool get hasPartialFailure =>
      bundle.discovery.hasPartialFailure;
}

class RecommendationErrorState extends RecommendationStates {
  final String errorMessage;

  RecommendationErrorState(this.errorMessage);
}
