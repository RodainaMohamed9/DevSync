import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_room.dart';

class ChatState {
  final bool isLoading;
  final List<ChatMessageModel> messages;
  final ChatRoom? room;


  final bool hasError;

  const ChatState({
    required this.isLoading,
    required this.messages,
    this.room,
    this.hasError = false,
  });

  factory ChatState.initial() =>
      const ChatState(isLoading: true, messages: []);

  ChatState copyWith({
    bool? isLoading,
    List<ChatMessageModel>? messages,
    ChatRoom? room,
    bool? hasError,
  }) {
    return ChatState(
      isLoading: isLoading ?? this.isLoading,
      messages: messages ?? this.messages,
      room: room ?? this.room,
      hasError: hasError ?? this.hasError,
    );
  }
}