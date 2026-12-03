import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final String? imageUrl;
  final DateTime createdAt;
  final List<String> readBy;

  const ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
    required this.readBy,
    this.imageUrl,
  });

  bool isReadBy(String uid) => readBy.contains(uid);

  int seenByOthers() => readBy.where((uid) => uid != senderId).toSet().length;

  factory ChatMessageModel.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['createdAt'];
    final rawRead = map['readBy'];
    final rawImage = map['imageUrl'];
    return ChatMessageModel(
      id: id,
      senderId: map['senderId'] as String? ?? '',
      senderName: map['senderName'] as String? ?? '',
      text: map['text'] as String? ?? '',
      imageUrl: rawImage is String && rawImage.startsWith('https://')
          ? rawImage
          : null,
      createdAt: rawDate is Timestamp ? rawDate.toDate() : DateTime.now(),
      readBy: rawRead is List
          ? rawRead.map((e) => e.toString()).toList()
          : const [],
    );
  }
}