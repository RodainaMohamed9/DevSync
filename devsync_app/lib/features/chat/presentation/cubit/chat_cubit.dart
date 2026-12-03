import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_room.dart';
import '../../data/repo/chat_repo.dart';
import 'chat_states.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepo _repo;
  final FirebaseAuth _auth;
  final String projectId;
  late final String _uid;
  final Set<String> _marked = {};
  StreamSubscription<List<ChatMessageModel>>? _messagesSub;
  StreamSubscription<ChatRoom?>? _roomSub;
  StreamSubscription<User?>? _authSub;
  bool _authorized = false;
  bool _sessionEnded = false;
  int _generation = 0;
  Timer? _startupTimer;

  ChatCubit({required this.projectId, ChatRepo? repo, FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance,
      _repo = repo ?? ChatRepo(auth: auth),
      super(ChatState.initial()) {
    _uid = _auth.currentUser?.uid ?? '';
    _startupTimer = Timer(const Duration(seconds: 20), () {
      if (!isClosed && state.isLoading) _revoke();
    });
    _authSub = _auth.userChanges().listen((user) {
      if (user == null || user.uid != _uid || !user.emailVerified) {
        _sessionEnded = true;
        _revoke();
      }
    });
    _roomSub = _repo.watchRoom(projectId).listen((room) {
      if (isClosed || _sessionEnded) return;
      if (room == null) {
        _revoke();
        return;
      }
      if (!_authorized) {
        _authorized = true;
        emit(ChatState(isLoading: true, messages: const [], room: room));
        final generation = ++_generation;
        _messagesSub = _repo
            .watchMessages(projectId)
            .listen(
              (messages) {
                if (isClosed || !_authorized || generation != _generation)
                  return;
                _startupTimer?.cancel();
                emit(
                  state.copyWith(
                    isLoading: false,
                    hasError: false,
                    messages: messages,
                  ),
                );
                unawaited(_markRead(messages));
              },
              onError: (Object _) {
                if (generation == _generation) _revoke();
              },
            );
      } else {
        emit(state.copyWith(room: room));
      }
    }, onError: (Object _) => _revoke());
  }

  void _revoke() {
    _startupTimer?.cancel();
    _authorized = false;
    _generation++;
    unawaited(_messagesSub?.cancel());
    _messagesSub = null;
    _marked.clear();
    if (!isClosed)
      emit(const ChatState(isLoading: false, messages: [], hasError: true));
  }

  Future<void> _markRead(List<ChatMessageModel> messages) async {
    if (!_authorized || _sessionEnded) return;
    // Keep the in-memory dedup set bounded to the current message window.
    _marked.retainAll(messages.map((m) => m.id).toSet());
    final ids = messages
        .where(
          (m) =>
              m.senderId != _uid &&
              !m.isReadBy(_uid) &&
              !_marked.contains(m.id),
        )
        .map((m) => m.id)
        .toList();
    if (ids.isEmpty) return;
    _marked.addAll(ids);
    try {
      await _repo.markRead(projectId: projectId, uid: _uid, messageIds: ids);
    } catch (_) {
      _marked.removeAll(ids);
    }
  }

  String newMessageId() => _repo.newMessageId(projectId);
  Future<Uint8List> loadImage(String messageId) =>
      _repo.loadImage(projectId, messageId);

  Future<bool> sendMessage(
    String text, {
    required String messageId,
    Uint8List? image,
  }) async {
    final clean = text.trim();
    if (isClosed ||
        !_authorized ||
        _sessionEnded ||
        state.isSending ||
        (clean.isEmpty && image == null) ||
        clean.length > ChatRepo.maxLength)
      return false;
    emit(state.copyWith(isSending: true));
    try {
      await _repo.sendMessage(
        projectId: projectId,
        uid: _uid,
        messageId: messageId,
        text: clean,
        image: image,
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      if (!isClosed && _authorized) emit(state.copyWith(isSending: false));
    }
  }

  @override
  Future<void> close() async {
    _startupTimer?.cancel();
    _sessionEnded = true;
    _authorized = false;
    _generation++;
    await _messagesSub?.cancel();
    await _roomSub?.cancel();
    await _authSub?.cancel();
    return super.close();
  }
}
