import 'package:devsync/core/layout/responsive_layout.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:devsync/core/widgets/app_bar_toggles.dart';
import 'package:devsync/features/notifications/presentation/notification_bell.dart';
import 'package:devsync/features/saved/cubit/saved_projects_cubit.dart';
import 'package:devsync/core/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/features/explore/explore_screen.dart';
import 'package:devsync/features/home/presention/screens/home_screen.dart';
import 'package:devsync/features/main/matches_screen.dart';
import 'package:devsync/features/requests/presention/screens/requests_screen.dart';

import '../profile/presentation/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final NotificationService _notifications =
      NotificationService.instance;

  int _currentIndex = 0;
  int _requestsTab = 0;
  int _requestsNavigationVersion = 0;

  final Set<int> _loadedTabs = {0};

  @override
  void initState() {
    super.initState();

    _notifications.pendingRequest.addListener(
      _openNotificationRequest,
    );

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

  void _selectTab(int index) {
    if (mounted && index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _openInboxRequest(bool incoming) {
    if (!mounted) return;

    setState(() {
      _requestsTab = incoming ? 0 : 1;
      _requestsNavigationVersion++;
      _currentIndex = 3;
    });
  }

  Widget _screenAt(int index) {
    switch (index) {
      case 0:
        return HomeScreen(
          onExplore: () => _selectTab(1),
          onMatches: () => _selectTab(2),
          onRequests: () => _selectTab(3),
        );

      case 1:
        return const ExploreScreen();

      case 2:
        return const MatchesScreen();

      case 3:
        return RequestsScreen(
          key: ValueKey(_requestsNavigationVersion),
          initialTab: _requestsTab,
        );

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
    required String label,
    required DevSyncColors colors,
  }) {
    final selected = _currentIndex == index;
    final color = selected
        ? colors.primary
        : colors.textSecondary;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: () => _selectTab(index),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 46,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.primary.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _notifications.pendingRequest.removeListener(
      _openNotificationRequest,
    );

    _notifications.foregroundMessage.removeListener(
      _showForegroundMessage,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors =
    Theme.of(context).extension<DevSyncColors>()!;

    _loadedTabs.add(_currentIndex);

    final window = MediaQuery.sizeOf(context);
    final wide = ResponsiveLayout.useRail(window);
    final extended = ResponsiveLayout.useExpandedRail(window);

    return BlocProvider(
      create: (_) => SavedProjectsCubit()..loadSavedProjects(),
      child: Scaffold(
        appBar: DevSyncAppBar(
          automaticallyImplyLeading: false,
          actions: [
            const LanguageButton(),
            const ThemeToggleButton(),
            NotificationBell(
              onOpenRequests: _openInboxRequest,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Row(
          children: [
            SizedBox(
              width: wide
                  ? (extended ? 208 : 80)
                  : 0,
              child: wide
                  ? SafeArea(
                right: false,
                child: NavigationRail(
                  backgroundColor: colors.surface,
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _selectTab,
                  extended: extended,
                  minWidth: 80,
                  minExtendedWidth: 208,
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.explore_outlined),
                      label: Text('Explore'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.hub_outlined),
                      label: Text('Matches'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.handshake_outlined),
                      label: Text('Requests'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(
                        Icons.person_outline_rounded,
                      ),
                      label: Text('Profile'),
                    ),
                  ],
                ),
              )
                  : null,
            ),
            if (wide)
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: colors.border,
              )
            else
              const SizedBox.shrink(),
            Expanded(
              key: const ValueKey('main-content'),
              child: ResponsiveFrame(
                child: IndexedStack(
                  index: _currentIndex,
                  children: List.generate(
                    5,
                        (i) => _loadedTabs.contains(i)
                        ? _screenAt(i)
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              top: BorderSide(
                color: colors.border,
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  label: 'Home',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.explore_outlined,
                  label: 'Explore',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.hub_outlined,
                  label: 'Matches',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.handshake_outlined,
                  label: 'Requests',
                  colors: colors,
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.person_outline_rounded,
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
