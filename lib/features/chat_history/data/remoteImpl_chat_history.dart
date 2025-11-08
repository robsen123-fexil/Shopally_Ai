import 'package:shopallymobile/features/chat_history/data/data_source/remote_chat_history.dart';
import 'package:shopallymobile/features/chat_history/domain/entities/chat_history.dart';
import 'package:shopallymobile/features/chat_history/domain/repositories/repository_interface.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl(this.remoteDataSource);

  @override
  Future<Chat> createChat(String userEmail, String chatTitle) async {
    final remoteModel = await remoteDataSource.createChat(userEmail, chatTitle);
    return remoteModel.toEntity();
  }

  Future<List<Chat>> getAllChats(String userEmail) async {
    final remoteChats = await remoteDataSource.getAllChats(userEmail);
    return remoteChats.map((e) => e.toEntity()).toList();
  }
}
