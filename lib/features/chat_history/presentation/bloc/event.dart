abstract class ChatEvent {}

class CreateChatEvent extends ChatEvent {
  final String userEmail;
  final String chatTitle;

  CreateChatEvent({required this.userEmail, required this.chatTitle});
  
}

class FetchChatsEvent extends ChatEvent {
  final String userEmail;
  FetchChatsEvent(this.userEmail);
}
