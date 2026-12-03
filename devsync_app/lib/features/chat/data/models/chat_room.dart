class ChatMember {
  final String uid;
  final String name;
  final bool isOwner;

  const ChatMember({
    required this.uid,
    required this.name,
    required this.isOwner,
  });
}

class ChatRoom {
  final String projectId;
  final String title;
  final List<ChatMember> members;

  const ChatRoom({
    required this.projectId,
    required this.title,
    required this.members,
  });

  String? nameOf(String uid) {
    for (final m in members) {
      if (m.uid == uid && m.name.isNotEmpty) return m.name;
    }
    return null;
  }

  factory ChatRoom.fromMap(String projectId, Map<String, dynamic> map) {
    final raw = map['members'];
    final members = <ChatMember>[];
    if (raw is List) {
      for (final item in raw.whereType<Map>()) {
        final uid = item['uid']?.toString() ?? '';
        if (uid.isEmpty) continue;
        members.add(
          ChatMember(
            uid: uid,
            name: item['name']?.toString() ?? '',
            isOwner: item['owner'] == true,
          ),
        );
      }
    }
    return ChatRoom(
      projectId: projectId,
      title: map['projectTitle']?.toString() ?? '',
      members: members,
    );
  }
}
