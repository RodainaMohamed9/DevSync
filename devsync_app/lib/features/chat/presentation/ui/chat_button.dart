import 'package:firebase_auth/firebase_auth.dart';
import 'package:devsync/core/localization/tr_material.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/routes/app_routes.dart';
import '../../data/repo/chat_repo.dart';

class ChatButton extends StatefulWidget {
  final String projectId;

  const ChatButton({super.key, required this.projectId});

  @override
  State<ChatButton> createState() => _ChatButtonState();
}

class _ChatButtonState extends State<ChatButton> {
  late final Stream<int>? _unread = _create();

  Stream<int>? _create() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return ChatRepo().watchUnreadCount(widget.projectId, uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _unread,
      builder: (context, snapshot) {
        final unread = snapshot.data ?? 0;
        return IconButton(
          onPressed: () => AppRoutes.openChat(context, widget.projectId),
          tooltip: 'Open team chat'.tr(context),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: const Icon(Icons.forum_outlined),
          ),
        );
      },
    );
  }
}
