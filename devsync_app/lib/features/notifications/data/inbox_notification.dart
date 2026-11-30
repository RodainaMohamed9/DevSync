import 'package:cloud_firestore/cloud_firestore.dart';

enum InboxEvent { created, accepted, declined }

class InboxNotification {
  final String id;
  final String requestId;
  final InboxEvent event;
  final String projectTitle;
  final String senderName;
  final DateTime? createdAt;
  final bool read;

  const InboxNotification({
    required this.id,
    required this.requestId,
    required this.event,
    required this.projectTitle,
    required this.senderName,
    required this.createdAt,
    required this.read,
  });

  static InboxNotification? tryParse(String id, Map<String, dynamic> data) {
    final event = switch (data['event']) {
      'created' => InboxEvent.created,
      'accepted' => InboxEvent.accepted,
      'declined' => InboxEvent.declined,
      _ => null,
    };
    final requestId = data['requestId'];
    if (event == null ||
        requestId is! String ||
        requestId.isEmpty ||
        requestId.contains('/')) {
      return null;
    }
    final timestamp = data['createdAt'];
    String text(String key, String fallback) {
      final value = data[key];
      return value is String && value.trim().isNotEmpty ? value : fallback;
    }

    return InboxNotification(
      id: id,
      requestId: requestId,
      event: event,
      projectTitle: text('projectTitle', 'Project'),
      senderName: text('senderName', 'Developer'),
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
      read: data['read'] == true,
    );
  }

  bool get isIncoming => event == InboxEvent.created;

  String get title => switch (event) {
    InboxEvent.created => 'New collaboration request',
    InboxEvent.accepted => 'Request accepted',
    InboxEvent.declined => 'Request declined',
  };

  String get message => switch (event) {
    InboxEvent.created => '$senderName wants to collaborate on $projectTitle.',
    InboxEvent.accepted => 'Your request to join $projectTitle was accepted.',
    InboxEvent.declined => 'Your request to join $projectTitle was declined.',
  };
}
