import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final bool hasImage;
  final DateTime createdAt;
  final List<String> readBy;

  const ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.createdAt,
    required this.readBy,
    this.hasImage = false,
  });

  bool isReadBy(String uid) => readBy.contains(uid);
  int seenByOthers() => readBy.where((uid) => uid != senderId).toSet().length;

  factory ChatMessageModel.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['createdAt'];
    final rawRead = map['readBy'];
    return ChatMessageModel(
      id: id,
      senderId: map['senderId'] is String ? map['senderId'] as String : '',
      senderName: map['senderName'] is String
          ? map['senderName'] as String
          : '',
      text: map['text'] is String ? map['text'] as String : '',
      // Legacy external URLs are intentionally not fetched.
      hasImage: map['hasImage'] == true,
      createdAt: rawDate is Timestamp
          ? rawDate.toDate()
          : DateTime.fromMillisecondsSinceEpoch(0),
      readBy: rawRead is List
          ? List<String>.unmodifiable(rawRead.whereType<String>())
          : const [],
    );
  }
}
