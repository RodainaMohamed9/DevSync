import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter/material.dart' as native;
import 'package:devsync/core/theme/app_theme.dart';

import '../data/inbox_notification.dart';

class NotificationTile extends StatelessWidget {
  final InboxNotification item;
  final VoidCallback? onTap;

  const NotificationTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final language = Localizations.localeOf(context).languageCode;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    final (icon, accent) = switch (item.event) {
      InboxEvent.created => (Icons.person_add_alt_1_rounded, c.primary),
      InboxEvent.accepted => (Icons.check_rounded, c.success),
      InboxEvent.declined => (Icons.close_rounded, c.error),
      InboxEvent.message => (Icons.chat_bubble_outline_rounded, c.primary),
    };

    final time = item.createdAt?.toLocal();
    final localizations = MaterialLocalizations.of(context);

    final timeLabel = time == null
        ? ''
        : '${localizations.formatShortDate(time)} · ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(time))}';

    return Semantics(
      label: language == 'ar'
          ? (item.read ? 'إشعار مقروء' : 'إشعار غير مقروء')
          : (item.read ? 'Read notification' : 'Unread notification'),
      child: Material(
        color: item.read
            ? c.surface
            : Color.alphaBlend(c.primary.withValues(alpha: .06), c.surface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: item.read ? c.border : c.primary.withValues(alpha: .24),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent, size: 23),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: c.textMain,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      native.Text(
                        item.messageForLanguage(language),
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                      if (timeLabel.isNotEmpty) ...[
                        const SizedBox(height: 9),
                        Text(
                          timeLabel,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (!item.read)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: c.primary,
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  Icon(
                    rtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    color: c.textSecondary,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
