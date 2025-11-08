import 'package:shopallymobile/features/chat_history/domain/entities/chat_history.dart';

class ChatRemoteModel {
  final String chatId;
  final String chatTitle;
  final String startTime;
  final String lastUpdated;

  ChatRemoteModel.fromJson(Map<String, dynamic> json)
    : chatId = json['chat_id'],
      chatTitle = json['chat_title'],
      startTime = json['start_time'],
      lastUpdated = json['last_updated'];

  Chat toEntity() {
    return Chat(
      chatId: chatId,
      chatTitle: chatTitle,
      startTime: DateTime.parse(startTime),
      lastUpdated: DateTime.parse(lastUpdated),
    );
  }
}
