import 'package:shopallymobile/features/chat_history/domain/entities/chat_history.dart';

abstract class ChatRepository {
  Future<Chat> createChat(String userEmail, String chatTitle);
  Future<List<Chat>> getAllChats(String userEmail);
}
