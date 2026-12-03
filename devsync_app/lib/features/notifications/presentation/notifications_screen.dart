import 'dart:async';

import 'package:devsync/core/localization/tr_material.dart';
import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/theme/app_theme.dart';
import 'package:devsync/core/widgets/devsync_app_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/inbox_notification.dart';
import '../data/inbox_repository.dart';
import 'notification_tile.dart';

class NotificationsScreen extends StatefulWidget {
  final InboxRepository repository;

  const NotificationsScreen({super.key, required this.repository});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Stream<List<InboxNotification>> _stream;

  StreamSubscription<User?>? _authSubscription;

  bool _unreadOnly = false;
  bool _busy = false;
  bool _sessionEnded = false;

  @override
  void initState() {
    super.initState();

    _stream = widget.repository.watch();

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (mounted && user?.uid != widget.repository.uid) {
        setState(() => _sessionEnded = true);

        if (ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _openChat(InboxNotification item) async {
    final projectId = item.projectId;

    if (projectId == null || _sessionEnded) return;

    await AppRoutes.openChat(context, projectId);
  }

  Future<void> _read(
    List<InboxNotification> items, {
    InboxNotification? open,
  }) async {
    if (_busy || _sessionEnded) return;

    setState(() => _busy = true);

    try {
      await widget.repository
          .markRead(items)
          .timeout(const Duration(seconds: 12));

      if (!mounted || _sessionEnded) return;

      if (open != null) {
        Navigator.of(context).pop(open.isIncoming);
      }
    } catch (_) {
      if (!mounted || _sessionEnded) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update notifications. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;

    return Scaffold(
      backgroundColor: c.background,
      appBar: DevSyncAppBar(
        backgroundColor: c.background,
        title: const Text('Notifications'),
      ),
      body: _sessionEnded
          ? const SizedBox.shrink()
          : StreamBuilder<List<InboxNotification>>(
              stream: _stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          color: c.textSecondary,
                          size: 38,
                        ),
                        const SizedBox(height: 12),
                        const Text('Unable to load notifications.'),
                        TextButton(
                          onPressed: () => setState(
                            () => _stream = widget.repository.watch(),
                          ),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final items = snapshot.data!;
                final unread = items.where((item) => !item.read).toList();
                final visible = _unreadOnly ? unread : items;

                return SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your activity, in sync.',
                                  style: TextStyle(
                                    color: c.textMain,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -.5,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  'Stay up to date with your collaborations.',
                                  style: TextStyle(
                                    color: c.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    ChoiceChip(
                                      label: const Text('All'),
                                      selected: !_unreadOnly,
                                      onSelected: (_) =>
                                          setState(() => _unreadOnly = false),
                                    ),
                                    ChoiceChip(
                                      label: Text('Unread (${unread.length})'),
                                      selected: _unreadOnly,
                                      onSelected: (_) =>
                                          setState(() => _unreadOnly = true),
                                    ),
                                    TextButton(
                                      onPressed: _busy || unread.isEmpty
                                          ? null
                                          : () => _read(unread),
                                      child: const Text('Mark all read'),
                                    ),
                                  ],
                                ),
                                if (items.length == InboxRepository.pageSize)
                                  Text(
                                    'Showing the latest ${InboxRepository.pageSize} notifications.',
                                    style: TextStyle(
                                      color: c.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_busy)
                            const LinearProgressIndicator(minHeight: 2),
                          Expanded(
                            child: visible.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(28),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 78,
                                            height: 78,
                                            decoration: BoxDecoration(
                                              color: c.primary.withValues(
                                                alpha: .10,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(26),
                                            ),
                                            child: Icon(
                                              Icons.notifications_none_rounded,
                                              size: 38,
                                              color: c.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          Text(
                                            _unreadOnly
                                                ? 'You’re all caught up'
                                                : 'Nothing here yet',
                                            style: TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.w700,
                                              color: c.textMain,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _unreadOnly
                                                ? 'No unread notifications in your recent activity.'
                                                : 'New collaboration requests and responses will appear here.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: c.textSecondary,
                                              height: 1.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      0,
                                      20,
                                      24,
                                    ),
                                    itemCount: visible.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final item = visible[index];

                                      return NotificationTile(
                                        key: ValueKey(item.id),
                                        item: item,
                                        onTap: _busy
                                            ? null
                                            : () => item.isChat
                                                  ? _openChat(item)
                                                  : _read([item], open: item),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
