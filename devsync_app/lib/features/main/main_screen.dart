import 'package:devsync/features/saved/cubit/saved_projects_cubit.dart';
import 'package:devsync/core/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/explore/explore_screen.dart';
import 'package:devsync/features/home/presention/screens/home_screen.dart';
import 'package:devsync/features/recommendations/recommendations_screen.dart';
import 'package:devsync/features/requests/presention/screens/requests_screen.dart';

import '../profile/presentation/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final NotificationService _notifications = NotificationService.instance;

  @override
  void initState() {
    super.initState();
    _notifications.pendingRequest.addListener(_openNotificationRequest);
    _notifications.foregroundMessage.addListener(_showForegroundMessage);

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
    if (!mounted || _notifications.pendingRequest.value == null) {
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
    _notifications.foregroundMessage.removeListener(_showForegroundMessage);

    super.dispose();
  }

  int _currentIndex = 0;

  final Set<int> _loadedTabs = {0};

  Widget _screenAt(int index) {
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const ExploreScreen();
      case 2:
        return const RecommendationsScreen();
      case 3:
        return const RequestsScreen();
      default:
        return const ProfileScreen();
    }
  }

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

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required DevSyncColors colors,
  }) {
    final isSelected = _currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: isSelected ? 28 : 0,
              height: 3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primary, colors.secondary],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 10),
            Icon(
              isSelected ? activeIcon : icon,
              size: 24,
              color: isSelected ? colors.textMain : colors.textSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? colors.textMain : colors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<DevSyncColors>()!;

    _loadedTabs.add(_currentIndex);

    return BlocProvider(
      create: (_) => SavedProjectsCubit()..loadSavedProjects(),
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: List.generate(
            5,
                (i) => _loadedTabs.contains(i)
                ? _screenAt(i)
                : const SizedBox.shrink(),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(
              top: BorderSide(color: colors.border, width: 1),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.search_rounded,
                  activeIcon: Icons.search_rounded,
                  label: 'Explore',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.people_outline_rounded,
                  activeIcon: Icons.people_rounded,
                  label: 'Matches',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.handshake_outlined,
                  activeIcon: Icons.handshake_rounded,
                  label: 'Requests',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profile',
                  colors: colors,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}