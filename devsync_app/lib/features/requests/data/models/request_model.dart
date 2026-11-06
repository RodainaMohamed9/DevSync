import 'package:cloud_firestore/cloud_firestore.dart';

class CollaborationRequest {
  final String requestId;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String projectId;
  final String projectTitle;
  final String status; // pending, accepted, declined
  final DateTime? createdAt;

  CollaborationRequest({
    required this.requestId,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.projectId,
    required this.projectTitle,
    required this.status,
    this.createdAt,
  });

  factory CollaborationRequest.fromMap(Map<String, dynamic> map, String id) {
    return CollaborationRequest(
      requestId: id,
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      receiverId: map['receiverId'] ?? '',
      projectId: map['projectId'] ?? '',
      projectTitle: map['projectTitle'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'receiverId': receiverId,
      'projectId': projectId,
      'projectTitle': projectTitle,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
