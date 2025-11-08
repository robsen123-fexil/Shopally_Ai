import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopallymobile/features/auth_feature/data/datasource/localdatasource.dart';
import 'package:http/http.dart' as http;
import 'package:shopallymobile/features/chat_history/data/data_source/remote_chat_history.dart';
import 'package:shopallymobile/features/chat_history/data/remoteImpl_chat_history.dart';
import 'package:shopallymobile/features/chat_history/domain/usecase/create_chatusecase.dart';
import 'package:shopallymobile/features/chat_history/domain/usecase/getallchat.dart';
import 'package:shopallymobile/features/chat_history/presentation/bloc/bloc.dart'
    as history;
import 'package:shopallymobile/features/chat_history/presentation/bloc/event.dart'
    as history_events;
import 'package:shopallymobile/features/chat_history/presentation/bloc/state.dart'
    as history_states;

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final history.ChatBloc _historyBloc;

  @override
  void initState() {
    super.initState();
    // Setup Chat history bloc
    final remote = ChatRemoteDataSource(http.Client());
    final repo = ChatRepositoryImpl(remote);
    final createUsecase = CreateChatUseCase(repo);
    final getAllUsecase = GetAllChatsUseCase(repo);
    _historyBloc = history.ChatBloc(createUsecase, getAllUsecase);
    _fetchChats();
  }

  Future<void> _fetchChats() async {
    final prefs = await SharedPreferences.getInstance();
    final local = LocalDataSourceImpl(prefs);
    final cachedUser = await local.getCachedUser();
    final email = cachedUser?.email ?? 'anonymous@example.com';
    _historyBloc.add(history_events.FetchChatsEvent(email));
  }

  @override
  void dispose() {
    _historyBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _historyBloc,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          title: Text(
            'Search history',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          centerTitle: false,
        ),
        body: BlocBuilder<history.ChatBloc, history_states.ChatState>(
          builder: (context, state) {
            if (state is history_states.ChatLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is history_states.ChatError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    state.message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            if (state is history_states.ChatLoaded) {
              final chats = state.chats;
              if (chats.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      'No chat history yet.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: chats.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final c = chats[index];
                  return ListTile(
                    title: Text(
                      c.chatTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    subtitle: Text(
                      'Updated ${c.lastUpdated}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // TODO: navigate to chat detail when available
                    },
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
