
import 'package:equatable/equatable.dart';

import '../models/recommendation_model.dart';
import '../models/recommendation_result.dart';
import '../repositories/recommendation_repository.dart';

abstract class RecommendationState extends Equatable {
  const RecommendationState();

  @override
  List<Object?> get props => [];
}

class RecommendationInitial
    extends RecommendationState {
  const RecommendationInitial();
}

class RecommendationLoading
    extends RecommendationState {
  const RecommendationLoading();
}

class RecommendationLoaded
    extends RecommendationState {
  final RecommendationBundle bundle;

  const RecommendationLoaded(this.bundle);

  List<MatchedProject> get matches =>
      bundle.matches;

  List<Recommendation> get recommendations =>
      bundle.result.recommendations;

  RecommendationResult get result =>
      bundle.result;

  bool get isEmpty => matches.isEmpty;

  bool get hasPartialFailure =>
      bundle.discovery.hasPartialFailure;

  @override
  List<Object?> get props => [bundle];
}

class RecommendationError
    extends RecommendationState {
  final String message;

  const RecommendationError(this.message);

  @override
  List<Object?> get props => [message];
}
