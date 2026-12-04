import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'chat_notification_source.dart';
import 'inbox_notification.dart';

class InboxRepository {
  static const pageSize = 100;
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final String uid;

  InboxRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance,
      uid = (auth ?? FirebaseAuth.instance).currentUser!.uid;

  late final ChatNotificationSource _chat = ChatNotificationSource(
    uid: uid,
    firestore: _db,
    auth: _auth,
  );

  void _checkSession() {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid || !user.emailVerified) {
      throw StateError('Verified session required.');
    }
  }

  CollectionReference<Map<String, dynamic>> get _items =>
      _db.collection('users').doc(uid).collection('notifications');

  Stream<List<InboxNotification>> _watchServer() {
    return _items
        .orderBy('createdAt', descending: true)
        .limit(pageSize)
        .snapshots()
        .map((snapshot) {
          _checkSession();
          return snapshot.docs
              .map((doc) => InboxNotification.tryParse(doc.id, doc.data()))
              .whereType<InboxNotification>()
              .toList(growable: false);
        });
  }

  Stream<List<InboxNotification>> watch() {
    _checkSession();

    final controller = StreamController<List<InboxNotification>>();
    final subscriptions = <StreamSubscription<dynamic>>[];
    List<InboxNotification>? server;
    List<InboxNotification> chat = const [];

    void emit() {
      final base = server;
      if (base == null || controller.isClosed) return;

      final merged = [...base, ...chat]
        ..sort((a, b) {
          final first = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final second = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return second.compareTo(first);
        });

      controller.add(merged);
    }

    controller.onListen = () {
      subscriptions.add(
        _watchServer().listen((items) {
          server = items;
          emit();
        }, onError: controller.addError),
      );
      subscriptions.add(
        _chat.watch().listen((items) {
          chat = items;
          emit();
        }, onError: (_) {}),
      );
    };

    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
      subscriptions.clear();
    };

    return controller.stream;
  }

  Future<void> markRead(Iterable<InboxNotification> notifications) async {
    _checkSession();
    final unread = notifications
        .where((item) => !item.read)
        .take(pageSize)
        .toList();
    if (unread.isEmpty) return;

    final server = unread.where((item) => !item.isChat).toList();

    if (server.isNotEmpty) {
      final batch = _db.batch();
      for (final item in server) {
        batch.update(_items.doc(item.id), {
          'read': true,
          'readAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }

    for (final item in unread.where((item) => item.isChat)) {
      final projectId = item.projectId;
      if (projectId == null) continue;
      await _chat.markRead(projectId, item.messageIds);
    }
  }
}
