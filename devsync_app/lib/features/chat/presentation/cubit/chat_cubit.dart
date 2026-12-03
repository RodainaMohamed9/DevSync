import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:typed_data';
import '../../data/models/chat_message_model.dart';
import '../../data/repo/chat_repo.dart';
import 'chat_states.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepo _repo;
  final FirebaseAuth _auth;
  final String projectId;

  final Set<String> _marked = {};
  StreamSubscription<dynamic>? _messagesSub;
  StreamSubscription<dynamic>? _roomSub;

  ChatCubit({required this.projectId, ChatRepo? repo, FirebaseAuth? auth})
      : _repo = repo ?? ChatRepo(),
        _auth = auth ?? FirebaseAuth.instance,
        super(ChatState.initial()) {
    _messagesSub = _repo
        .watchMessages(projectId)
        .listen(
          (messages) {
        if (isClosed) return;
        emit(
          state.copyWith(
            isLoading: false,
            hasError: false,
            messages: messages,
          ),
        );
        _markRead(messages);
      },
      onError: (_) {
        if (!isClosed) emit(state.copyWith(isLoading: false, hasError: true));
      },
    );

    _roomSub = _repo
        .watchRoom(projectId)
        .listen(
          (room) {
        if (!isClosed && room != null) emit(state.copyWith(room: room));
      },
      onError: (_) {
        if (!isClosed) emit(state.copyWith(isLoading: false, hasError: true));
      },
    );
  }

  Future<void> _markRead(List<ChatMessageModel> messages) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final ids = messages
        .where(
          (m) =>
      m.senderId != uid &&
          !m.readBy.contains(uid) &&
          !_marked.contains(m.id),
    )
        .map((m) => m.id)
        .toList();
    if (ids.isEmpty) return;

    _marked.addAll(ids);
    try {
      await _repo.markRead(projectId: projectId, uid: uid, messageIds: ids);
    } catch (_) {
      _marked.removeAll(ids);
    }
  }


  Future<bool> sendMessage(String text) async {
    final user = _auth.currentUser;
    final clean = text.trim();
    if (user == null || clean.isEmpty || clean.length > ChatRepo.maxLength) {
      return false;
    }

    final name =
        state.room?.nameOf(user.uid) ??
            ((user.displayName ?? '').trim().isEmpty ? 'Member' : user.displayName!);

    try {
      await _repo.sendMessage(
        projectId: projectId,
        senderId: user.uid,
        senderName: name,
        text: clean,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> close() {
    _messagesSub?.cancel();
    _roomSub?.cancel();
    return super.close();
  }
}