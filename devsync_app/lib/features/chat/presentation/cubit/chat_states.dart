import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_room.dart';

class ChatState {
  final bool isLoading;
  final List<ChatMessageModel> messages;
  final ChatRoom? room;
  final bool hasError;
  final bool isSending;

  const ChatState({
    required this.isLoading,
    required this.messages,
    this.room,
    this.hasError = false,
    this.isSending = false,
  });

  factory ChatState.initial() => const ChatState(isLoading: true, messages: []);

  ChatState copyWith({
    bool? isLoading,
    List<ChatMessageModel>? messages,
    ChatRoom? room,
    bool? hasError,
    bool? isSending,
  }) => ChatState(
    isLoading: isLoading ?? this.isLoading,
    messages: messages ?? this.messages,
    room: room ?? this.room,
    hasError: hasError ?? this.hasError,
    isSending: isSending ?? this.isSending,
  );
}
