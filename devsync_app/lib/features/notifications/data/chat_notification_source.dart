
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'inbox_notification.dart';

class ChatNotificationSource {
  final FirebaseFirestore _db;
  final String uid;

  ChatNotificationSource({required this.uid, FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _messages(String projectId) => _db
      .collection('projectWorkspaces')
      .doc(projectId)
      .collection('messages');

  String _preview(Map<String, dynamic> data) {
    final text = (data['text']?.toString() ?? '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (text.isEmpty && (data['imageUrl']?.toString() ?? '').isNotEmpty) {
      return '📷';
    }

    return text.length > 80 ? '${text.substring(0, 80)}…' : text;
  }

  Stream<List<InboxNotification>> watch() {
    final controller = StreamController<List<InboxNotification>>();
    final requestSubscriptions = <StreamSubscription<dynamic>>[];
    final roomSubscriptions = <String, StreamSubscription<dynamic>>{};
    final joined = <String, String>{};
    final owned = <String, String>{};
    final titles = <String, String>{};
    final results = <String, InboxNotification>{};

    void publish() {
      if (controller.isClosed) return;
      controller.add(results.values.toList(growable: false));
    }

    void syncRooms() {
      titles
        ..clear()
        ..addAll(joined)
        ..addAll(owned);

      for (final id in roomSubscriptions.keys.toList()) {
        if (!titles.containsKey(id)) {
          roomSubscriptions.remove(id)?.cancel();
          results.remove(id);
        }
      }

      for (final id in titles.keys) {
        if (roomSubscriptions.containsKey(id)) continue;

        roomSubscriptions[id] = _messages(id)
            .orderBy('createdAt', descending: true)
            .limit(30)
            .snapshots()
            .listen((snapshot) {
          final unread = snapshot.docs.where((doc) {
            final data = doc.data();
            final readBy = data['readBy'];
            final isRead = readBy is List && readBy.contains(uid);
            return data['senderId'] != uid && !isRead;
          }).toList();

          if (unread.isEmpty) {
            results.remove(id);
          } else {
            final latest = unread.first.data();
            final createdAt = latest['createdAt'];
            final title = titles[id] ?? '';
            final sender = latest['senderName']?.toString() ?? '';

            results[id] = InboxNotification.chat(
              projectId: id,
              projectTitle: title.isEmpty ? 'Project' : title,
              senderName: sender.isEmpty ? 'Developer' : sender,
              preview: _preview(latest),
              count: unread.length,
              messageIds: unread.map((doc) => doc.id).toList(growable: false),
              createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
            );
          }

          publish();
        }, onError: (_) {
          results.remove(id);
          publish();
        });
      }

      publish();
    }

    void listenRequests(String field, Map<String, String> target) {
      requestSubscriptions.add(
        _db
            .collection('requests')
            .where(field, isEqualTo: uid)
            .where('status', isEqualTo: 'accepted')
            .snapshots()
            .listen((snapshot) {
          target.clear();

          for (final doc in snapshot.docs) {
            final data = doc.data();
            final projectId = data['projectId']?.toString() ?? '';

            if (projectId.isEmpty || projectId.contains('/')) continue;

            target[projectId] = data['projectTitle']?.toString() ?? '';
          }

          syncRooms();
        }, onError: (_) {}),
      );
    }

    controller.onListen = () {
      listenRequests('senderId', joined);
      listenRequests('receiverId', owned);
    };

    controller.onCancel = () async {
      for (final subscription in requestSubscriptions) {
        await subscription.cancel();
      }
      for (final subscription in roomSubscriptions.values) {
        await subscription.cancel();
      }
      requestSubscriptions.clear();
      roomSubscriptions.clear();
    };

    return controller.stream;
  }

  Future<void> markRead(String projectId, List<String> messageIds) async {
    if (messageIds.isEmpty) return;

    final batch = _db.batch();

    for (final id in messageIds) {
      batch.update(_messages(projectId).doc(id), {
        'readBy': FieldValue.arrayUnion([uid]),
      });
    }

    await batch.commit();
  }
}
