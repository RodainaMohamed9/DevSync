import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devsync/features/developers/services/developer_matching_service.dart';
import 'package:devsync/features/home/data/models/home_user_model.dart';
import 'package:devsync/features/recommendations/repositories/recommendation_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../developers/data/models/developer_match.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeStates> {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  FirebaseAuth auth = FirebaseAuth.instance;

  RecommendationRepository recommendationRepository =
      RecommendationRepository.instance;

  DeveloperMatchingService developerMatchingService =
      DeveloperMatchingService();

  HomeCubit() : super(HomeInitialState());

  HomeUserModel? user;
  RecommendationBundle? bundle;
  List<DeveloperMatch> developers = [];

  bool matchingFailed = false;
  bool developerFailed = false;

  int requestVersion = 0;

  Future<void> loadUserData() async {
    if (isClosed || state is HomeLoadingState) return;

    int version = ++requestVersion;

    String? uid = auth.currentUser?.uid;

    if (uid == null) {
      emit(HomeErrorState('Sign in required.'));
      return;
    }

    emit(HomeLoadingState());

    try {
      DocumentSnapshot<Map<String, dynamic>> snapshot = await firestore
          .collection('users')
          .doc(uid)
          .get();

      if (!_isActive(uid, version)) return;

      Map<String, dynamic>? data = snapshot.data();

      if (!snapshot.exists || data == null) {
        emit(HomeEmptyState());
        return;
      }

      user = HomeUserModel.fromMap(data);

      bundle = null;
      developers = [];
      matchingFailed = false;
      developerFailed = false;

      emit(HomeSuccessState(user: user!, bundle: bundle));
    } catch (e) {
      if (_isActive(uid, version)) {
        emit(HomeErrorState('Unable to load your profile.'));
      }
    }
  }

  Future<void> getRecommendations(String uid, int version) async {
    try {
      final nextBundle = await recommendationRepository.getRecommendations();

      if (!_isActive(uid, version)) return;

      bundle = nextBundle;
      matchingFailed = false;

      _emitSuccess();
    } catch (e) {
      if (!_isActive(uid, version)) return;

      matchingFailed = true;

      _emitSuccess();
    }
  }

  Future<void> getDevelopers(
    String uid,
    List<String> skills,
    int version,
  ) async {
    try {
      final nextDevelopers = await developerMatchingService.findMatches(
        mySkills: skills,
      );

      if (!_isActive(uid, version)) return;

      developers = nextDevelopers;
      developerFailed = false;

      _emitSuccess();
    } catch (e) {
      if (!_isActive(uid, version)) return;

      developerFailed = true;

      _emitSuccess();
    }
  }

  void _emitSuccess() {
    if (user == null || isClosed) return;

    emit(
      HomeSuccessState(
        user: user!,
        bundle: bundle,
        matchingFailed: matchingFailed,
        developers: developers,
        developerFailed: developerFailed,
      ),
    );
  }

  bool _isActive(String uid, int version) {
    return !isClosed &&
        requestVersion == version &&
        auth.currentUser?.uid == uid;
  }

  @override
  Future<void> close() {
    requestVersion++;
    return super.close();
  }
}
