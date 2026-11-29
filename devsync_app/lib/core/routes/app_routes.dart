import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:devsync/features/requests/presention/screens/requests_screen.dart';
import 'package:devsync/features/saved/widgets/saved_navigation.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  AppRoutes._();

  static void openRecommendations(BuildContext context) {
    pushWithSavedProjects(context, const RecommendationsScreen());
  }

  static void openRequests(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const RequestsScreen()),
    );
  }
}
