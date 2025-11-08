import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopallymobile/features/chat_history/domain/usecase/create_chatusecase.dart';
import 'package:shopallymobile/features/chat_history/domain/usecase/getallchat.dart';
import 'package:shopallymobile/features/chat_history/presentation/bloc/event.dart';
import 'package:shopallymobile/features/chat_history/presentation/bloc/state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final CreateChatUseCase createChatUseCase;
  final GetAllChatsUseCase getAllChatsUseCase;

  ChatBloc(this.createChatUseCase, this.getAllChatsUseCase) : super(ChatInitial()) {
    on<CreateChatEvent>(_onCreateChat);
    on<FetchChatsEvent>(_onFetchChats);
  }

  Future<void> _onCreateChat(
    CreateChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      final chat = await createChatUseCase.call(
        event.userEmail,
        event.chatTitle,
      );
      // For now, emit a list with the newly created chat
      emit(ChatLoaded([chat]));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onFetchChats(
    FetchChatsEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      final chats = await getAllChatsUseCase.call(event.userEmail);
      emit(ChatLoaded(chats));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }
}
