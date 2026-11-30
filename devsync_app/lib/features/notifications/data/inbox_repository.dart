import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  void _checkSession() {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid || !user.emailVerified) {
      throw StateError('Verified session required.');
    }
  }

  CollectionReference<Map<String, dynamic>> get _items =>
      _db.collection('users').doc(uid).collection('notifications');

  Stream<List<InboxNotification>> watch() {
    _checkSession();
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

  Future<void> markRead(Iterable<InboxNotification> notifications) async {
    _checkSession();
    final unread = notifications
        .where((item) => !item.read)
        .take(pageSize)
        .toList();
    if (unread.isEmpty) return;
    final batch = _db.batch();
    for (final item in unread) {
      batch.update(_items.doc(item.id), {
        'read': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
