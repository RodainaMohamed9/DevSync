import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../data/growth_repository.dart';
import '../../models/growth_plan.dart';
class GrowthState {
  final bool loading;
  final GrowthPlan? plan;
  final String? error;
  const GrowthState({this.loading = false, this.plan, this.error});
}
class GrowthCubit extends Cubit<GrowthState> {
  final GrowthRepository repository;
  GrowthCubit(this.repository) : super(const GrowthState());
  Future<void> generate(String goal) async {
    if (state.loading) return;
    emit(const GrowthState(loading: true));
    try {
      final plan = await repository.generate(goal);
      if (!isClosed) emit(GrowthState(plan: plan));
    } catch (error) {
      if (!isClosed) emit(GrowthState(error: error is ApiException ? error.message : 'Unable to generate your roadmap. Try again.'));
    }
  }
  void reset() { if (!state.loading) emit(const GrowthState()); }
}
