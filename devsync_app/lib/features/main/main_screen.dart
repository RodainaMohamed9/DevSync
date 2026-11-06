import 'package:flutter/material.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/explore/explore_screen.dart';
import 'package:devsync/features/home/presention/screens/home_screen.dart';
import 'package:devsync/features/profile/profile_screen.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:devsync/features/requests/presention/screens/requests_screen.dart'; // تأكدي من المسار ده

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Added RequestsScreen as the 5th tab
  final List<Widget> _screens = [
    const HomeScreen(),
    const ExploreScreen(),
    const RecommendationsScreen(
      userProfile: {
        'skills': ['Flutter', 'Dart'],
        'level': 'Beginner',
      },
    ),
    const RequestsScreen(), // <-- Added
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: colors.background,
          selectedItemColor: colors.primary,
          unselectedItemColor: colors.textSecondary,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_awesome_outlined),
              activeIcon: Icon(Icons.auto_awesome),
              label: 'Matches',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.handshake_outlined),
              activeIcon: Icon(Icons.handshake),
              label: 'Requests',
            ), // <-- Added Tab
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
