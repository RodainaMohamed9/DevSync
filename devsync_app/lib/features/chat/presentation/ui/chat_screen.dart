import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/devsync_app_bar.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/repo/chat_repo.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_states.dart';

// Explicit labels are localized. User messages, names and project titles
// use native Text/SelectableText and are never run through a dictionary.
String _label(BuildContext context, String en, String ar) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

class ChatScreen extends StatelessWidget {
  final String projectId;
  const ChatScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ChatCubit(projectId: projectId),
    child: const _ChatView(),
  );
}

class _ChatView extends StatefulWidget {
  const _ChatView();
  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _controller = TextEditingController();
  Uint8List? _image;
  bool _picking = false;
  String? _draftId;
  String? _lastText;
  Uint8List? _lastImage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _notice(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pick() async {
    if (_picking || context.read<ChatCubit>().state.isSending) return;
    setState(() => _picking = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 60,
      );
      if (file == null || !mounted) return;
      if (await file.length() > ChatRepo.maxImageBytes) {
        if (mounted)
          _notice(
            _label(
              context,
              'Choose a JPEG or PNG image up to 128 KB.',
              'اختر صورة JPEG أو PNG لا يتجاوز حجمها 128 كيلوبايت.',
            ),
          );
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (!ChatRepo.supportedImage(bytes)) {
        _notice(
          _label(
            context,
            'Choose a JPEG or PNG image up to 128 KB.',
            'اختر صورة JPEG أو PNG لا يتجاوز حجمها 128 كيلوبايت.',
          ),
        );
        return;
      }
      setState(() => _image = bytes);
    } catch (_) {
      if (mounted)
        _notice(
          _label(context, 'Unable to select image.', 'تعذر اختيار الصورة.'),
        );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _send() async {
    final cubit = context.read<ChatCubit>();
    if (cubit.state.isSending || _picking) return;
    final text = _controller.text.trim();
    final image = _image;
    if (text.isEmpty && image == null) return;
    // Keep the same ID when retrying an unchanged draft after a timeout.
    if (_draftId == null ||
        text != _lastText ||
        !identical(image, _lastImage)) {
      _draftId = cubit.newMessageId();
      _lastText = text;
      _lastImage = image;
    }
    final ok = await cubit.sendMessage(
      text,
      messageId: _draftId!,
      image: image,
    );
    if (!mounted) return;
    if (ok) {
      _controller.clear();
      setState(() {
        _image = null;
        _draftId = null;
        _lastText = null;
        _lastImage = null;
      });
    } else {
      _notice('Message failed to send'.tr(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final room = state.room;
        final ready = room != null && !state.isLoading && !state.hasError;
        return Scaffold(
          backgroundColor: c.background,
          appBar: DevSyncAppBar(
            title: Text(
              room?.title.isNotEmpty == true
                  ? room!.title
                  : 'Team chat'.tr(context),
            ),
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  children: [
                    if (ready)
                      Container(
                        width: double.infinity,
                        color: c.surface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.groups_2_outlined,
                              size: 18,
                              color: c.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${room.members.length} ${'members'.tr(context)} · ${room.members.map((m) => m.uid == uid ? 'You'.tr(context) : m.name).join(', ')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(child: _body(context, state, uid)),
                    if (ready) _composer(context, state),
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
    if (state.hasError)
      return _Notice(
        icon: Icons.lock_outline_rounded,
        title: 'Chat unavailable'.tr(context),
        subtitle: _label(
          context,
          'Check your connection and project membership. Reopen this chat to retry.',
          'تحقق من الاتصال وعضويتك في المشروع، ثم أعد فتح المحادثة.',
        ),
      );
    if (state.isLoading)
      return const Center(child: CircularProgressIndicator());
    if (state.messages.isEmpty)
      return _Notice(
        icon: Icons.forum_outlined,
        title: 'Say hello to your team'.tr(context),
        subtitle: 'Share updates, ask questions and coordinate on tasks.'.tr(
          context,
        ),
      );
    final messages = state.messages;
    final lastMine = messages.lastIndexWhere((m) => m.senderId == uid);
    final members = state.room?.members.map((m) => m.uid).toSet() ?? <String>{};
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final i = messages.length - 1 - index;
        final m = messages[i];
        final previous = i > 0 ? messages[i - 1] : null;
        final newDay =
            previous == null ||
            !DateUtils.isSameDay(previous.createdAt, m.createdAt);
        return Column(
          key: ValueKey(m.id),
          children: [
            if (newDay)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  MaterialLocalizations.of(context)
                      .formatMediumDate(m.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            _Bubble(
              message: m,
              mine: m.senderId == uid,
              showSender:
                  m.senderId != uid &&
                  (newDay || previous.senderId != m.senderId),
              showSeen: i == lastMine,
              members: members,
            ),
          ],
        );
      },
    );
  }

  Widget _composer(BuildContext context, ChatState state) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final busy = state.isSending || _picking;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_image != null)
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    _image!,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    cacheWidth: 112,
                    errorBuilder: (_, __, ___) => const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _label(context, 'Image attached', 'تم إرفاق صورة'),
                  ),
                ),
                IconButton(
                  onPressed: busy ? null : () => setState(() => _image = null),
                  tooltip: _label(context, 'Remove image', 'إزالة الصورة'),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: busy ? null : _pick,
                tooltip: _label(context, 'Attach image', 'إرفاق صورة'),
                icon: const Icon(Icons.image_outlined),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !busy,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: ChatRepo.maxLength,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Write a message'.tr(context),
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 6),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (context, value, _) => IconButton.filled(
                  onPressed:
                      busy || (value.text.trim().isEmpty && _image == null)
                      ? null
                      : _send,
                  tooltip: 'Send message'.tr(context),
                  icon: state.isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ),
            ],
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
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  final ChatMessageModel message;
  final bool mine, showSender, showSeen;
  final Set<String> members;
  const _Bubble({
    required this.message,
    required this.mine,
    required this.showSender,
    required this.showSeen,
    required this.members,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<DevSyncColors>()!;
    final onPrimary =
        ThemeData.estimateBrightnessForColor(c.primary) == Brightness.dark
        ? Colors.white
        : const Color(0xFF11161D);
    final ink = mine ? onPrimary : c.textMain;
    final others = members.where((id) => id != message.senderId).toSet();
    final seen = others.intersection(message.readBy.toSet()).length;
    final label = seen == 0
        ? _label(context, 'Sent', 'تم الإرسال')
        : seen == others.length
        ? 'Seen by everyone'.tr(context)
        : _label(context, 'Seen by $seen', 'شاهدها $seen');
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth * .78).clamp(0.0, 460.0).toDouble();
        return Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Align(
            alignment: mine
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Column(
              crossAxisAlignment: mine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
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
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showSender)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              message.senderName.isEmpty
                                  ? 'Member'.tr(context)
                                  : message.senderName,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: c.secondary,
                              ),
                            ),
                          ),
                        if (message.hasImage)
                          _Attachment(
                            key: ValueKey(message.id),
                            messageId: message.id,
                          ),
                        if (message.text.isNotEmpty)
                          SelectableText(
                            message.text,
                            style: TextStyle(color: ink, height: 1.35),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          MaterialLocalizations.of(context).formatTimeOfDay(
                            TimeOfDay.fromDateTime(message.createdAt),
                          ),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: ink.withValues(alpha: .75),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (showSeen)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      label,
                      style: TextStyle(fontSize: 11, color: c.textSecondary),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Attachment extends StatefulWidget {
  final String messageId;
  const _Attachment({super.key, required this.messageId});
  @override
  State<_Attachment> createState() => _AttachmentState();
}

class _AttachmentState extends State<_Attachment> {
  late final Future<Uint8List> _bytes = context.read<ChatCubit>().loadImage(
    widget.messageId,
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: _bytes,
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return Text(_label(context, 'Image unavailable', 'الصورة غير متاحة'));
      if (!snapshot.hasData)
        return const SizedBox(
          width: 140,
          height: 90,
          child: Center(child: CircularProgressIndicator()),
        );
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.memory(
          snapshot.data!,
          width: 280,
          fit: BoxFit.contain,
          cacheWidth: 560,
          errorBuilder: (_, __, ___) =>
              Text(_label(context, 'Image unavailable', 'الصورة غير متاحة')),
        ),
      );
    },
  );
}
