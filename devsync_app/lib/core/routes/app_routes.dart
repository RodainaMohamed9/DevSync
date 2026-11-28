import 'package:devsync/features/auth/data/models/user_model.dart';
import 'package:devsync/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:devsync/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:devsync/features/auth/presentation/screens/login_screen.dart';
import 'package:devsync/features/explore/explore_screen.dart';
import 'package:devsync/features/home/presention/screens/home_screen.dart';
import 'package:devsync/features/main/main_screen.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:devsync/features/requests/presention/screens/requests_screen.dart';
import 'package:devsync/features/saved/widgets/saved_navigation.dart';
import 'package:flutter/material.dart';

import '../../features/profile/presentation/profile_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String main = '/main';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String recommendations = '/recommendations';
  static const String requests = '/requests';
  static const String profile = '/profile';
  static const String completeProfile = '/complete-profile';
  static const String emailVerification = '/email-verification';

  static Map<String, WidgetBuilder> get routes => {
    login: (_) => const LoginScreen(),
    main: (_) => const MainScreen(),
    home: (_) => const HomeScreen(),
    explore: (_) => const ExploreScreen(),
    recommendations: (_) => const RecommendationsScreen(),
    requests: (_) => const RequestsScreen(),
    profile: (_) => const ProfileScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case completeProfile:
        final user = settings.arguments as UserModel;

        return MaterialPageRoute(
          builder: (_) => CompleteProfileScreen(user: user),
          settings: settings,
        );

      case emailVerification:
        final email = settings.arguments as String;

        return MaterialPageRoute(
          builder: (_) => EmailVerificationScreen(email: email),
          settings: settings,
        );

      default:
        return null;
    }
  }

  static void openRecommendations(BuildContext context) {
    pushWithSavedProjects(
      context,
      const RecommendationsScreen(),
    );
  }

  static void openRequests(BuildContext context) {
    Navigator.pushNamed(context, requests);
  }
}