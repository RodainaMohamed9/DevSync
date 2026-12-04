import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../chat/data/repo/chat_repo.dart';
import 'inbox_notification.dart';

/// Derived in-app chat notifications, not persistent server inbox events or FCM.
/// Each room is bounded to the latest 30 messages.
class ChatNotificationSource {
  final FirebaseFirestore _db;
  final String uid;
  final FirebaseAuth _auth;

  ChatNotificationSource({
    required this.uid,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  bool get _validSession =>
      _auth.currentUser?.uid == uid && _auth.currentUser?.emailVerified == true;

  CollectionReference<Map<String, dynamic>> _messages(String projectId) =>
      _db.collection('projectWorkspaces').doc(projectId).collection('messages');

  String _preview(Map<String, dynamic> data) {
    final text = (data['text'] is String ? data['text'] as String : '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (text.isEmpty && data['hasImage'] == true) return '📷';
    final runes = text.runes.toList();
    return runes.length > 80
        ? '${String.fromCharCodes(runes.take(80))}…'
        : text;
  }

  Stream<List<InboxNotification>> watch() {
    final controller = StreamController<List<InboxNotification>>();
    final requestSubscriptions = <StreamSubscription<dynamic>>[];
    final roomSubscriptions = <String, StreamSubscription<dynamic>>{};
    final roomGenerations = <String, Object>{};
    final joined = <String, String>{};
    final owned = <String, String>{};
    final titles = <String, String>{};
    final retryTimers = <String, Timer>{};
    final results = <String, InboxNotification>{};
    bool stopped = false;

    void publish() {
      if (stopped || controller.isClosed) return;
      controller.add(
        _validSession ? results.values.toList(growable: false) : const [],
      );
    }

    void syncRooms() {
      if (stopped) return;
      titles
        ..clear()
        ..addAll(joined)
        ..addAll(owned);
      if (!_validSession) titles.clear();
      for (final id in retryTimers.keys.toList()) {
        if (!titles.containsKey(id)) retryTimers.remove(id)?.cancel();
      }
      for (final id in roomSubscriptions.keys.toList()) {
        if (!titles.containsKey(id)) {
          roomGenerations.remove(id);
          unawaited(roomSubscriptions.remove(id)?.cancel());
          results.remove(id);
        }
      }
      results.removeWhere((id, _) => !titles.containsKey(id));
      for (final id in titles.keys) {
        if (roomSubscriptions.containsKey(id) || retryTimers.containsKey(id))
          continue;
        final generation = Object();
        roomGenerations[id] = generation;
        roomSubscriptions[id] = _messages(id)
            .orderBy('createdAt', descending: true)
            .limit(ChatRepo.notificationWindow)
            .snapshots(includeMetadataChanges: true)
            .listen(
              (snapshot) {
                if (stopped ||
                    roomGenerations[id] != generation ||
                    !titles.containsKey(id) ||
                    !_validSession) {
                  return;
                }
                if (snapshot.metadata.isFromCache) return;
                final unread = snapshot.docs.where((doc) {
                  final data = doc.data();
                  final readBy = data['readBy'];
                  return data['senderId'] != uid &&
                      !(readBy is List && readBy.contains(uid));
                }).toList();
                if (unread.isEmpty) {
                  results.remove(id);
                } else {
                  final latest = unread.first.data();
                  final date = latest['createdAt'];
                  final title = titles[id] ?? '';
                  final sender = latest['senderName']?.toString() ?? '';
                  results[id] = InboxNotification.chat(
                    projectId: id,
                    projectTitle: title.isEmpty ? 'Project' : title,
                    senderName: sender.isEmpty ? 'Developer' : sender,
                    preview: _preview(latest),
                    count: unread.length,
                    messageIds: unread
                        .map((doc) => doc.id)
                        .toList(growable: false),
                    createdAt: date is Timestamp ? date.toDate() : null,
                  );
                }
                publish();
              },
              onError: (Object _) {
                if (stopped || roomGenerations[id] != generation) return;
                roomGenerations.remove(id);
                results.remove(id);
                unawaited(roomSubscriptions.remove(id)?.cancel());
                if (!stopped && titles.containsKey(id) && _validSession) {
                  retryTimers[id]?.cancel();
                  retryTimers[id] = Timer(const Duration(seconds: 30), () {
                    retryTimers.remove(id);
                    syncRooms();
                  });
                }
                publish();
              },
            );
      }
      publish();
    }

    void listenRequests(String field, Map<String, String> target) {
      requestSubscriptions.add(
        _db
            .collection('requests')
            .where(field, isEqualTo: uid)
            .where('status', isEqualTo: 'accepted')
            .snapshots(includeMetadataChanges: true)
            .listen(
              (snapshot) {
                if (stopped || !_validSession || snapshot.metadata.isFromCache)
                  return;
                target.clear();
                for (final doc in snapshot.docs) {
                  final data = doc.data();
                  final id = data['projectId']?.toString() ?? '';
                  if (id.isEmpty || id.contains('/') || id == '.' || id == '..')
                    continue;
                  target[id] = data['projectTitle']?.toString() ?? '';
                }
                syncRooms();
              },
              onError: (Object _) {
                target.clear();
                syncRooms();
              },
            ),
      );
    }

    controller.onListen = () {
      if (!_validSession) {
        publish();
        return;
      }
      requestSubscriptions.add(
        _auth.userChanges().listen((_) {
          if (!_validSession) {
            joined.clear();
            owned.clear();
            syncRooms();
          }
        }),
      );
      listenRequests('senderId', joined);
      listenRequests('receiverId', owned);
    };
    controller.onCancel = () async {
      stopped = true;
      roomGenerations.clear();
      for (final timer in retryTimers.values) {
        timer.cancel();
      }
      retryTimers.clear();
      for (final sub in requestSubscriptions) {
        await sub.cancel();
      }
      for (final sub in roomSubscriptions.values.toList()) {
        await sub.cancel();
      }
      requestSubscriptions.clear();
      roomSubscriptions.clear();
      results.clear();
    };
    return controller.stream;
  }

  Future<void> markRead(String projectId, List<String> messageIds) => ChatRepo(
    firestore: _db,
    auth: _auth,
  ).markRead(projectId: projectId, uid: uid, messageIds: messageIds);
}
