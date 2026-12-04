import 'package:devsync/core/routes/app_routes.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:devsync/core/theme/app_theme.dart';

import '../data/inbox_notification.dart';
import '../data/inbox_repository.dart';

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
      final incoming = await AppRoutes.openNotifications(context, _repository);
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
          style: IconButton.styleFrom(
            backgroundColor: c.surface,
            foregroundColor: c.textMain,
            disabledForegroundColor: c.textSecondary,
            minimumSize: const Size(44, 44),
            side: BorderSide(color: c.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          tooltip: Localizations.localeOf(context).languageCode == 'ar'
              ? (count == 0
                    ? 'الإشعارات'
                    : 'الإشعارات، $count عناصر حديثة غير مقروءة')
              : (count == 0
                    ? 'Notifications'
                    : 'Notifications, $count unread recent items'),
          onPressed: _opening ? null : _open,
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(Icons.notifications_none_rounded, size: 23),
              if (count > 0)
                PositionedDirectional(
                  top: -6,
                  end: -7,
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
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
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
