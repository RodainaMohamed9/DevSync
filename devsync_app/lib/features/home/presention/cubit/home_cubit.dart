import 'package:devsync/features/developers/data/models/developer_match.dart';
import 'package:devsync/features/developers/services/developer_matching_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../recommendations/repositories/recommendation_repository.dart';
import 'home_state.dart';
class HomeCubit extends Cubit<HomeState> {
 HomeCubit(): super(HomeInitial());
 Future<void> loadUserData() async {
  if (isClosed || state is HomeLoading) return;
  emit(HomeLoading());
  final uid = FirebaseAuth.instance.currentUser?.uid;
  bool active() => !isClosed && FirebaseAuth.instance.currentUser?.uid == uid;
  try {
   if (uid == null) throw StateError('Sign in required');
   final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
   final data = snapshot.data();
   if (data == null) throw StateError('Profile not found');
   if (!active()) return;
   List<DeveloperMatch> developers = [];
   bool developerFailed = false;
   try {
     final raw = data['skills'];
     developers = await DeveloperMatchingService().findMatches(mySkills: raw is List ? raw.whereType<String>().toList() : []);
   } catch (_) { developerFailed = true; }
   if (!active()) return;
   try {
    final bundle = await RecommendationRepository.instance.getRecommendations();
    if (active()) emit(HomeLoaded(data,bundle, developers: developers, developerFailed: developerFailed));
   } catch (_) {
    if (active()) emit(HomeLoaded(data,null,matchingFailed:true, developers: developers, developerFailed: developerFailed));
   }
  } catch (_) {
   if (active()) emit(const HomeError('Unable to load your profile.'));
  }
 }
}
