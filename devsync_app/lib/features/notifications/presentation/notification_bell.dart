import 'package:flutter/material.dart';
import 'package:devsync/core/theme/app_theme.dart';

import '../data/inbox_notification.dart';
import '../data/inbox_repository.dart';
import 'notifications_screen.dart';

class NotificationBell extends StatefulWidget {
  final ValueChanged<bool> onOpenRequests;
  const NotificationBell({super.key, required this.onOpenRequests});
  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  late final InboxRepository _repository = InboxRepository();
  late final Stream<List<InboxNotification>> _stream = _repository.watch();
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final incoming = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => NotificationsScreen(repository: _repository),
        ),
      );
      if (mounted && incoming != null) widget.onOpenRequests(incoming);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    return StreamBuilder<List<InboxNotification>>(
      stream: _stream,
      builder: (context, snapshot) {
        final count = snapshot.hasError
            ? 0
            : (snapshot.data?.where((item) => !item.read).length ?? 0);
        return IconButton(
          tooltip: count == 0
              ? 'Notifications'
              : 'Notifications, $count unread recent items',
          onPressed: _opening ? null : _open,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none_rounded,
                color: c.textMain,
                size: 27,
              ),
              if (count > 0)
                Positioned(
                  top: -5,
                  right: -8,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 17),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      count > 99 ? '99+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
