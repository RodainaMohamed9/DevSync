import 'package:devsync/features/developers/data/models/developer_match.dart';
import 'package:devsync/features/home/data/models/home_user_model.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';

abstract class HomeStates {}

class HomeInitialState extends HomeStates {}

class HomeLoadingState extends HomeStates {}

class HomeEmptyState extends HomeStates {}

class HomeSuccessState extends HomeStates {
  final HomeUserModel user;
  final RecommendationBundle? bundle;
  final bool matchingFailed;
  final List<DeveloperMatch> developers;
  final bool developerFailed;

  HomeSuccessState({
    required this.user,
    required this.bundle,
    this.matchingFailed = false,
    this.developers = const [],
    this.developerFailed = false,
  });

  List<MatchedProject> get matches => bundle?.matches ?? [];
}

class HomeErrorState extends HomeStates {
  final String errorMessage;

  HomeErrorState(this.errorMessage);
}
