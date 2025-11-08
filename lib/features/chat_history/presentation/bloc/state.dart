import 'package:shopallymobile/features/chat_history/domain/entities/chat_history.dart';

abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}



class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
}




class ChatLoaded extends ChatState {
  final List<Chat> chats;
  ChatLoaded(this.chats);
}

