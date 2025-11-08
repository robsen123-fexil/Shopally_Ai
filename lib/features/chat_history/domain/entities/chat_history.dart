class Chat {
  final String chatId;
  final String chatTitle;
  final DateTime startTime;
  final DateTime lastUpdated;

  Chat({
    required this.chatId,
    required this.chatTitle,
    required this.startTime,
    required this.lastUpdated,
  });
}
class Message {
  final String userPrompt;
  final DateTime createdAt;

  Message({required this.userPrompt, required this.createdAt});
}
