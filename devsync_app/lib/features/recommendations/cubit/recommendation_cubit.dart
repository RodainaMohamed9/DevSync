
import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/recommendation_repository.dart';
import 'recommendation_state.dart';

class RecommendationCubit extends Cubit<RecommendationStates> {
  final RecommendationRepository repository;

  RecommendationCubit({
    RecommendationRepository? repository,
  })  : repository =
      repository ?? RecommendationRepository.instance,
        super(RecommendationInitialState());

  RecommendationBundle? bundle;

  int requestVersion = 0;

  Future<void> fetchRecommendations([
    Map<String, dynamic>? userProfile,
  ]) async {
    if (isClosed || state is RecommendationLoadingState) return;

    int version = ++requestVersion;

    emit(RecommendationLoadingState());

    try {
      bundle = await repository.getRecommendations();

      if (!_isActive(version)) return;

      if (bundle!.matches.isEmpty) {
        emit(RecommendationEmptyState());
        return;
      }

      emit(RecommendationSuccessState(
        bundle: bundle!,
      ));
    } catch (error, stackTrace) {
      developer.log(
        'Failed to load recommendations.',
        name: 'RecommendationCubit',
        error: error,
        stackTrace: stackTrace,
      );

      if (!_isActive(version)) return;

      bundle = null;

      emit(RecommendationErrorState(
        'Unable to load recommendations. Please try again.',
      ));
    }
  }

  Future<void> retry() {
    return fetchRecommendations();
  }

  bool _isActive(int version) {
    return !isClosed && requestVersion == version;
  }

  @override
  Future<void> close() {
    requestVersion++;

    return super.close();
  }
}
