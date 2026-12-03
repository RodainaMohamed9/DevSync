import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/network/api_client.dart';
import '../models/chat_message_model.dart';
import '../models/chat_room.dart';

class ChatRepo {
  static const int pageSize = 200;
  static const int notificationWindow = 30;
  static const int maxLength = 2000;
  static const int maxImageBytes = 128 * 1024;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ApiClient _api;

  ChatRepo({FirebaseFirestore? firestore, FirebaseAuth? auth, ApiClient? api})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance,
      _api = api ?? ApiClient();

  DocumentReference<Map<String, dynamic>> _workspace(String projectId) =>
      _firestore.collection('projectWorkspaces').doc(projectId);

  CollectionReference<Map<String, dynamic>> _messages(String projectId) =>
      _workspace(projectId).collection('messages');

  void _checkSession(String uid) {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid || !user.emailVerified) {
      throw StateError('Verified session required.');
    }
  }

  String newMessageId(String projectId) => _messages(projectId).doc().id;

  Stream<ChatRoom?> watchRoom(String projectId) {
    final uid = _auth.currentUser?.uid ?? '';
    return _workspace(projectId)
        .snapshots(includeMetadataChanges: true)
        .where((doc) => !doc.metadata.isFromCache)
        .map((doc) {
          _checkSession(uid);
          final data = doc.data();
          final ids = data?['memberIds'];
          if (data == null || ids is! List || !ids.contains(uid)) return null;
          return ChatRoom.fromMap(projectId, data);
        });
  }

  Stream<List<ChatMessageModel>> watchMessages(
    String projectId, {
    int limit = pageSize,
  }) {
    final uid = _auth.currentUser?.uid ?? '';
    return _messages(projectId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots(includeMetadataChanges: true)
        .where((snapshot) => !snapshot.metadata.isFromCache)
        .map((snapshot) {
          _checkSession(uid);
          return snapshot.docs
              .map((d) => ChatMessageModel.fromMap(d.id, d.data()))
              .toList()
              .reversed
              .toList(growable: false);
        });
  }

  Stream<int> watchUnreadCount(String projectId, String uid) =>
      watchMessages(projectId, limit: notificationWindow).map((messages) {
        _checkSession(uid);
        return messages
            .where((m) => m.senderId != uid && !m.isReadBy(uid))
            .length;
      });

  static bool supportedImage(Uint8List bytes) {
    if (bytes.length > maxImageBytes || bytes.length < 4) return false;
    const signature = [137, 80, 78, 71, 13, 10, 26, 10];
    final png =
        bytes.length >= 24 &&
        signature.asMap().entries.every((e) => bytes[e.key] == e.value);
    final jpeg =
        bytes[0] == 255 &&
        bytes[1] == 216 &&
        bytes[2] == 255 &&
        bytes[bytes.length - 2] == 255 &&
        bytes.last == 217;
    return png || jpeg;
  }

  Future<Uint8List> loadImage(String projectId, String messageId) async {
    final uid = _auth.currentUser?.uid ?? '';
    _checkSession(uid);
    final doc = await _workspace(projectId)
        .collection('chatAttachments')
        .doc(messageId)
        .get(const GetOptions(source: Source.server));
    _checkSession(uid);
    final encoded = doc.data()?['base64'];
    if (encoded is! String || encoded.length > 4 * ((maxImageBytes + 2) ~/ 3)) {
      throw const FormatException('Invalid attachment.');
    }
    final bytes = base64Decode(encoded);
    if (!supportedImage(bytes))
      throw const FormatException('Invalid attachment.');
    return bytes;
  }

  Future<void> sendMessage({
    required String projectId,
    required String uid,
    required String messageId,
    required String text,
    Uint8List? image,
  }) async {
    _checkSession(uid);
    if (image != null && !supportedImage(image)) {
      throw const FormatException('Invalid attachment.');
    }
    await _api.post(
      '/api/project-workspaces/${Uri.encodeComponent(projectId)}/chat/messages',
      body: {
        'messageId': messageId,
        'text': text,
        if (image != null) 'imageBase64': base64Encode(image),
      },
    );
    _checkSession(uid);
  }

  Future<void> markRead({
    required String projectId,
    required String uid,
    required List<String> messageIds,
  }) async {
    _checkSession(uid);
    if (messageIds.isEmpty) return;
    final batch = _firestore.batch();
    for (final id in messageIds.toSet().take(pageSize)) {
      batch.update(_messages(projectId).doc(id), {
        'readBy': FieldValue.arrayUnion([uid]),
      });
    }
    await batch.commit();
    _checkSession(uid);
  }
}
