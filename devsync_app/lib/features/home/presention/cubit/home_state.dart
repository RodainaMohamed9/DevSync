import 'package:devsync/features/developers/data/models/developer_match.dart';
import 'package:equatable/equatable.dart';
import '../../../recommendations/repositories/recommendation_repository.dart';
abstract class HomeState extends Equatable {
 const HomeState();
 @override List<Object?> get props => [];
}
class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
 final Map<String,dynamic> userData;
 final RecommendationBundle? bundle;
 final bool matchingFailed;
 final List<DeveloperMatch> developers;
 final bool developerFailed;
 const HomeLoaded(this.userData, this.bundle, {this.matchingFailed = false, this.developers = const [], this.developerFailed = false});
 List<MatchedProject> get matches => bundle?.matches ?? [];
 @override List<Object?> get props => [userData,bundle,matchingFailed,developers,developerFailed];
}
class HomeError extends HomeState {
 final String message;
 const HomeError(this.message);
 @override List<Object?> get props => [message];
}
