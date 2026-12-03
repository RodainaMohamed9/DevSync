import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/chat_message_model.dart';
import '../models/chat_room.dart';

class ChatRepo {
  static const int pageSize = 200;
  static const int maxLength = 2000;
  static const int maxImageBytes = 5 * 1024 * 1024;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  ChatRepo({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  DocumentReference<Map<String, dynamic>> _workspace(String projectId) =>
      _firestore.collection('projectWorkspaces').doc(projectId);

  CollectionReference<Map<String, dynamic>> _messages(String projectId) =>
      _workspace(projectId).collection('messages');

  Stream<ChatRoom?> watchRoom(String projectId) =>
      _workspace(projectId).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : ChatRoom.fromMap(projectId, data);
      });

  Stream<List<ChatMessageModel>> watchMessages(String projectId) =>
      _messages(projectId)
          .orderBy('createdAt', descending: true)
          .limit(pageSize)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
            .map((d) => ChatMessageModel.fromMap(d.id, d.data()))
            .toList()
            .reversed
            .toList(),
      );

  Stream<int> watchUnreadCount(String projectId, String uid) =>
      watchMessages(projectId).map(
            (messages) =>
        messages.where((m) => m.senderId != uid && !m.isReadBy(uid)).length,
      );

  Future<String> uploadImage({
    required String projectId,
    required String uid,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final extension = contentType == 'image/png' ? 'png' : 'jpg';
    final ref = _storage.ref(
      'chatImages/$projectId/$uid/${DateTime.now().microsecondsSinceEpoch}.$extension',
    );
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  Future<void> sendMessage({
    required String projectId,
    required String senderId,
    required String senderName,
    required String text,
    String? imageUrl,
  }) {
    return _messages(projectId).add({
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'readBy': [senderId],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markRead({
    required String projectId,
    required String uid,
    required List<String> messageIds,
  }) {
    final batch = _firestore.batch();
    for (final id in messageIds) {
      batch.update(_messages(projectId).doc(id), {
        'readBy': FieldValue.arrayUnion([uid]),
      });
    }
    return batch.commit();
  }
}