
import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/recommendation_repository.dart';
import 'recommendation_state.dart';

class RecommendationCubit
    extends Cubit<RecommendationState> {
  final RecommendationRepository _repository;

  RecommendationCubit({
    RecommendationRepository? repository,
  })  : _repository =
            repository ??
            RecommendationRepository.instance,
        super(const RecommendationInitial());

  Future<void> fetchRecommendations([
    Map<String, dynamic>? userProfile,
  ]) async {
    if (isClosed ||
        state is RecommendationLoading) {
      return;
    }

    emit(const RecommendationLoading());

    try {
      final bundle =
          await _repository.getRecommendations();

      if (isClosed) return;

      emit(RecommendationLoaded(bundle));
    } catch (error, stackTrace) {
      developer.log(
        'Failed to load recommendations.',
        name: 'RecommendationCubit',
        error: error,
        stackTrace: stackTrace,
      );

      if (isClosed) return;

      emit(
        const RecommendationError(
          'Unable to load recommendations. '
          'Please try again.',
        ),
      );
    }
  }

  Future<void> retry() {
    return fetchRecommendations();
  }
}
