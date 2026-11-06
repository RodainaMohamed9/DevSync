import 'package:equatable/equatable.dart';

import '../../../recommendations/models/recommendation_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final Map<String, dynamic> userData;
  final List<Recommendation> recommendations; // Added recommendations
  const HomeLoaded(this.userData, this.recommendations);
  @override
  List<Object?> get props => [userData, recommendations];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
  @override
  List<Object?> get props => [message];
}
