import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/growth_repository.dart';
import '../../data/roadmap_repository.dart';
import '../../models/growth_plan.dart';

class GrowthState {
  final bool loading, restoring, restoreFailed;
  final GrowthPlan? plan;
  final String? error;
  final String goal;
  const GrowthState({
    this.loading = false,
    this.restoring = false,
    this.restoreFailed = false,
    this.plan,
    this.error,
    this.goal = '',
  });
}

class GrowthCubit extends Cubit<GrowthState> {
  final GrowthRepository repository;
  final RoadmapRepository roadmaps;
  GrowthCubit(this.repository, this.roadmaps)
    : super(const GrowthState(restoring: true));
  Future<void> restore() async {
    emit(const GrowthState(restoring: true));
    try {
      final saved = await roadmaps.load();
      if (!isClosed) {
        emit(GrowthState(plan: saved?.plan, goal: saved?.goal ?? ''));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          const GrowthState(
            restoreFailed: true,
            error: 'Could not load your saved roadmap.',
          ),
        );
      }
    }
  }

  Future<void> generate(String goal) async {
    if (state.loading || state.restoring || state.restoreFailed) return;
    emit(const GrowthState(loading: true));
    try {
      final plan = await repository.generate(goal);
      await roadmaps.save(plan, goal);
      if (!isClosed) emit(GrowthState(plan: plan, goal: goal));
    } catch (error) {
      if (!isClosed) {
        emit(
          GrowthState(
            error: error is ApiException
                ? error.message
                : 'Could not create or save your roadmap. Try again.',
          ),
        );
      }
    }
  }

  void reset() {
    if (!state.loading) emit(const GrowthState());
  }
}
