import 'package:shopallymobile/features/chat_history/domain/entities/chat_history.dart';
import 'package:shopallymobile/features/chat_history/domain/repositories/repository_interface.dart';

class CreateChatUseCase {
  final ChatRepository repository;

  CreateChatUseCase(this.repository);

  Future<Chat> call(String userEmail, String chatTitle) {
    return repository.createChat(userEmail, chatTitle);
  }
}
