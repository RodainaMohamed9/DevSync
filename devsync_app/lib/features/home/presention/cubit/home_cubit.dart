import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/services/ai_service.dart';
import '../../../../core/constants/mock_data.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AIService _aiService = AIService();

  HomeCubit() : super(HomeInitial());

  void loadUserData() {
    final user = _auth.currentUser;
    if (user == null) {
      emit(const HomeError('No user logged in'));
      return;
    }

    emit(HomeLoading());

    _firestore.collection('users').doc(user.uid).snapshots().listen((
      snapshot,
    ) async {
      if (snapshot.exists) {
        final userData = snapshot.data() as Map<String, dynamic>;
        final skills = List<String>.from(userData['skills'] ?? []);
        final level = userData['level'] ?? 'Beginner';

        try {
          final recommendations = await _aiService.getRecommendations(
            developerProfile: {'skills': skills, 'level': level},
            candidateProjects: MockData.projects, // Use shared MockData
          );
          emit(HomeLoaded(userData, recommendations));
        } catch (e) {
          emit(HomeLoaded(userData, []));
        }
      } else {
        emit(const HomeError('User data not found'));
      }
    });
  }
}
