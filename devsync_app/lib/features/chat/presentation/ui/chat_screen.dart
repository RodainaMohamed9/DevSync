import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:devsync/core/localization/tr_material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/devsync_app_bar.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_room.dart';
import '../../data/repo/chat_repo.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_states.dart';

/// Group chat for everyone working on one project.
/// Message text is user content, so it uses the plain [Text] (never translated).
class ChatScreen extends StatelessWidget {
  final String projectId;

  const ChatScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatCubit(projectId: projectId),
      child: const _ChatView(),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView();

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    final cubit = context.read<ChatCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final failed = 'Message failed to send'.tr(context);
    _controller.clear();
    final ok = await cubit.sendMessage(text);
    if (!ok && mounted) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final room = state.room;
        final title = (room?.title ?? '').isEmpty
            ? 'Team chat'.tr(context)
            : room!.title;

        return Scaffold(
          backgroundColor: c.background,
          appBar: DevSyncAppBar(title: Text(title)),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  children: [
                    if (room != null) _TeamStrip(room: room, uid: uid),
                    Expanded(child: _body(context, state, uid)),
                    if (!state.hasError)
                      _Composer(controller: _controller, onSend: _send),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, ChatState state, String uid) {
    final c = Theme.of(context).extension<DevSyncColors>()!;

    if (state.hasError && state.messages.isEmpty) {
      return _Notice(
        icon: Icons.lock_outline_rounded,
        title: 'Chat unavailable'.tr(context),
        subtitle: 'Only members of this project can open its chat.'.tr(context),
      );
    }
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.messages.isEmpty) {
      return _Notice(
        icon: Icons.forum_outlined,
        title: 'Say hello to your team'.tr(context),
        subtitle: 'Share updates, ask questions and coordinate on tasks.'.tr(
          context,
        ),
      );
    }

    final messages = state.messages;
    final total = state.room?.members.length ?? 0;
    final lastMineIndex = messages.lastIndexWhere((m) => m.senderId == uid);
    final items = <Widget>[];

    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      final previous = i == 0 ? null : messages[i - 1];
      final newDay =
          previous == null || !_sameDay(previous.createdAt, message.createdAt);
      if (newDay) items.add(_DayLabel(date: message.createdAt));

      final mine = message.senderId == uid;
      final firstOfGroup =
          previous == null || newDay || previous.senderId != message.senderId;

      items.add(
        _Bubble(
          message: message,
          mine: mine,
          showSender: !mine && firstOfGroup,
          totalMembers: total,
          showSeen: mine && i == lastMineIndex,
        ),
      );
    }

    // Newest at the bottom; the list sticks to it as messages arrive.
    return ColoredBox(
      color: c.background,
      child: ListView(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        children: items.reversed.toList(),
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Who is in this chat.
class _TeamStrip extends StatelessWidget {
  final ChatRoom room;
  final String uid;

  const _TeamStrip({required this.room, required this.uid});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final names = room.members
        .map((m) => m.uid == uid ? 'You'.tr(context) : m.name)
        .where((n) => n.isNotEmpty)
        .join(', ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      color: c.surface,
      child: Row(
        children: [
          Icon(Icons.groups_2_outlined, size: 18, color: c.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${room.members.length} ${'members'.tr(context)} · $names',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _Notice({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: c.textSecondary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.textMain,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  final DateTime date;

  const _DayLabel({required this.date});

  String _text(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today'.tr(context);
    if (diff == 1) return 'Yesterday'.tr(context);
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: c.elevated,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _text(context),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;

  const _Avatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final initial = name.trim().isEmpty
        ? '?'
        : String.fromCharCode(name.trim().runes.first).toUpperCase();

    return CircleAvatar(
      radius: 14,
      backgroundColor: c.elevated,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: c.primary,
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessageModel message;
  final bool mine;
  final bool showSender;
  final int totalMembers;
  final bool showSeen;

  const _Bubble({
    required this.message,
    required this.mine,
    required this.showSender,
    required this.totalMembers,
    required this.showSeen,
  });

  String _time() {
    final t = message.createdAt;
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _seenLabel(BuildContext context) {
    final others = math.max(totalMembers - 1, 0);
    final seen = message.seenByOthers();
    if (seen == 0) return 'Delivered'.tr(context);
    if (others > 0 && seen >= others) return 'Seen by everyone'.tr(context);
    return 'Seen by $seen'.tr(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final maxWidth = math.min(MediaQuery.sizeOf(context).width * 0.74, 460.0);
    final onPrimary =
    ThemeData.estimateBrightnessForColor(c.primary) == Brightness.dark
        ? Colors.white
        : const Color(0xFF11161D);
    final name = message.senderName.isEmpty
        ? 'Member'.tr(context)
        : message.senderName;

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 14, 7),
        decoration: BoxDecoration(
          color: mine ? c.primary : c.surface,
          border: mine ? null : Border.all(color: c.border),
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(18),
            topEnd: const Radius.circular(18),
            bottomStart: Radius.circular(mine ? 18 : 4),
            bottomEnd: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSender)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: c.secondary,
                  ),
                ),
              ),
            SelectableText(
              message.text,
              style: TextStyle(
                color: mine ? onPrimary : c.textMain,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 3),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                _time(),
                style: TextStyle(
                  fontSize: 10.5,
                  color: (mine ? onPrimary : c.textSecondary).withValues(
                    alpha: 0.75,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final column = Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        bubble,
        if (showSeen)
          Padding(
            padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
            child: Text(
              _seenLabel(context),
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: mine
          ? Align(alignment: AlignmentDirectional.centerEnd, child: column)
          : Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 28,
            child: showSender ? _Avatar(name: name) : null,
          ),
          const SizedBox(width: 6),
          Flexible(child: column),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _Composer({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final onPrimary =
    ThemeData.estimateBrightnessForColor(c.primary) == Brightness.dark
        ? Colors.white
        : const Color(0xFF11161D);

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              maxLength: ChatRepo.maxLength,
              buildCounter:
                  (
                  _, {
                required int currentLength,
                required bool isFocused,
                required int? maxLength,
              }) => null,
              textInputAction: TextInputAction.newline,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Write a message'.tr(context),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => IconButton.filled(
              onPressed: value.text.trim().isEmpty ? null : onSend,
              tooltip: 'Send message'.tr(context),
              style: IconButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: onPrimary,
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.send_rounded),
            ),
          ),
        ],
      ),
    );
  }
}