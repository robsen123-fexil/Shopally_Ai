import 'package:shopallymobile/features/chat_history/domain/entities/chat_history.dart';
import 'package:shopallymobile/features/chat_history/domain/repositories/repository_interface.dart';

class GetAllChatsUseCase {
  final ChatRepository repository;

  GetAllChatsUseCase(this.repository);

  Future<List<Chat>> call(String userEmail) {
    return repository.getAllChats(userEmail);
  }
}
