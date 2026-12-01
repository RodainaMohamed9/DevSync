import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../recommendations/recommendations_screen.dart';
import '../saved_screen.dart';

/// Compatibility for older callers. New callers use AppRoutes directly.
@Deprecated('Use AppRoutes.openSaved or AppRoutes.openRecommendations.')
Future<void> pushWithSavedProjects(BuildContext context, Widget page) async {
  if (page is SavedScreen) {
    await AppRoutes.openSaved(context);
  } else if (page is RecommendationsScreen) {
    await AppRoutes.openRecommendations(context);
  } else {
    throw ArgumentError('Use a registered named route.');
  }
}
