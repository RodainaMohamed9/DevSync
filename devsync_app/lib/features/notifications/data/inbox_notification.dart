import 'package:cloud_firestore/cloud_firestore.dart';

enum InboxEvent { created, accepted, declined, message }

class InboxNotification {
  final String id;
  final String requestId;
  final InboxEvent event;
  final String projectTitle;
  final String senderName;
  final DateTime? createdAt;
  final bool read;
  final String? projectId;
  final String preview;
  final int count;
  final List<String> messageIds;

  const InboxNotification({
    required this.id,
    required this.requestId,
    required this.event,
    required this.projectTitle,
    required this.senderName,
    required this.createdAt,
    required this.read,
    this.projectId,
    this.preview = '',
    this.count = 0,
    this.messageIds = const [],
  });

  factory InboxNotification.chat({
    required String projectId,
    required String projectTitle,
    required String senderName,
    required String preview,
    required int count,
    required List<String> messageIds,
    required DateTime? createdAt,
  }) {
    return InboxNotification(
      id: 'chat:$projectId',
      requestId: '',
      event: InboxEvent.message,
      projectTitle: projectTitle,
      senderName: senderName,
      createdAt: createdAt,
      read: false,
      projectId: projectId,
      preview: preview,
      count: count,
      messageIds: messageIds,
    );
  }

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

  bool get isChat => event == InboxEvent.message;

  String get title => switch (event) {
    InboxEvent.created => 'New collaboration request',
    InboxEvent.accepted => 'Request accepted',
    InboxEvent.declined => 'Request declined',
    InboxEvent.message => 'New chat message',
  };

  // Translate only the notification template, never the user-supplied values.
  String messageForLanguage(String code) {
    if (code != 'ar') return message;
    final project = '\u2068$projectTitle\u2069';
    final sender = '\u2068$senderName\u2069';
    final body = '\u2068$preview\u2069';
    return switch (event) {
      InboxEvent.created => '$sender يرغب في التعاون في $project.',
      InboxEvent.accepted => 'تم قبول طلب انضمامك إلى $project.',
      InboxEvent.declined => 'تم رفض طلب انضمامك إلى $project.',
      InboxEvent.message =>
        count > 1
            ? 'رسائل جديدة ($count) في $project. آخر رسالة من $sender: $body'
            : 'أرسل $sender رسالة في $project: $body',
    };
  }

  String get message => switch (event) {
    InboxEvent.created => '$senderName wants to collaborate on $projectTitle.',
    InboxEvent.accepted => 'Your request to join $projectTitle was accepted.',
    InboxEvent.declined => 'Your request to join $projectTitle was declined.',
    InboxEvent.message =>
      count > 1
          ? '$count new messages in $projectTitle. Latest from $senderName: $preview'
          : '$senderName sent a message in $projectTitle: $preview',
  };
}
