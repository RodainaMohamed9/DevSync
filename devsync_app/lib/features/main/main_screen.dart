import 'package:devsync/features/saved/cubit/saved_projects_cubit.dart';
import 'package:devsync/core/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/explore/explore_screen.dart';
import 'package:devsync/features/home/presention/screens/home_screen.dart';
import 'package:devsync/features/profile/profile_screen.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:devsync/features/requests/presention/screens/requests_screen.dart'; // ØªØ£ÙƒØ¯ÙŠ Ù…Ù† Ø§Ù„Ù…Ø³Ø§Ø± Ø¯Ù‡

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {

  final NotificationService _notifications =
    NotificationService.instance;

@override
void initState() {
  super.initState();
 _notifications.pendingRequest.addListener(_openNotificationRequest);

 _notifications.foregroundMessage.addListener(
  _showForegroundMessage,
);

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;

    _openNotificationRequest();
    _registerNotifications();
  });
}

Future<void> _registerNotifications() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;

  if (uid == null) return;

  try {
    await _notifications.registerDevice(uid);
  } catch (_) {
    debugPrint('Unable to register notifications.');
  }
}

void _openNotificationRequest() {
  if (!mounted ||
      _notifications.pendingRequest.value == null) {
    return;
  }

  setState(() {
    _currentIndex = 3;
  });

  _notifications.pendingRequest.value = null;
}

@override
void dispose() {
 _notifications.pendingRequest.removeListener(_openNotificationRequest);
 _notifications.foregroundMessage.removeListener(
  _showForegroundMessage,
);

  super.dispose();
}
  int _currentIndex = 0;

  // Added RequestsScreen as the 5th tab
  final List<Widget> _screens = [
    const HomeScreen(),
    const ExploreScreen(),
    const RecommendationsScreen(),
    const RequestsScreen(), // <-- Added
    const ProfileScreen(),
  ];
  void _showForegroundMessage() {
  if (!mounted) return;

  final message = _notifications.foregroundMessage.value;

  if (message == null) return;

  final notification = message.notification;

  _notifications.foregroundMessage.value = null;

  if (notification == null) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 5),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.title ?? 'DevSync',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(notification.body ?? ''),
        ],
      ),
      action: SnackBarAction(
        label: 'View',
        onPressed: () {
          if (!mounted) return;

          setState(() {
            _currentIndex = 3;
          });
        },
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    return BlocProvider(
      create: (_) => SavedProjectsCubit()..loadSavedProjects(),
      child: Scaffold(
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
    ));
  }
}
