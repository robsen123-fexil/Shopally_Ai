import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopallymobile/core/localization/localization_store.dart';
import '../bloc/chat_bloc.dart';
import '../widgets/prompt_input.dart';
import '../widgets/suggestion_box.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopallymobile/features/auth_feature/data/datasource/localdatasource.dart';
import 'package:http/http.dart' as http;
import 'package:shopallymobile/features/chat_history/data/data_source/remote_chat_history.dart';
import 'package:shopallymobile/features/chat_history/data/remoteImpl_chat_history.dart';
import 'package:shopallymobile/features/chat_history/domain/usecase/create_chatusecase.dart';
import 'package:shopallymobile/features/chat_history/domain/usecase/getallchat.dart';
import 'package:shopallymobile/features/chat_history/presentation/bloc/bloc.dart' as history;
import 'package:shopallymobile/features/chat_history/presentation/bloc/event.dart' as history_events;
import 'package:shopallymobile/features/chat_history/presentation/bloc/state.dart' as history_states;

class HomeChatPage extends StatefulWidget {
  const HomeChatPage({super.key});

  @override
  State<HomeChatPage> createState() => _HomeChatPageState();
}

class _HomeChatPageState extends State<HomeChatPage> {
  final TextEditingController descriptionController = TextEditingController();
  int _currentIndex = 0;
  bool showSuggestions = true;
  late final history.ChatBloc _historyBloc;

  @override
  void initState() {
    super.initState();
    // Initialize chat history bloc locally with minimal DI
    final remote = ChatRemoteDataSource(http.Client());
    final repo = ChatRepositoryImpl(remote);
    final createUsecase = CreateChatUseCase(repo);
    final getAllUsecase = GetAllChatsUseCase(repo);
    _historyBloc = history.ChatBloc(createUsecase, getAllUsecase);
    descriptionController.addListener(() {
      setState(() {
        showSuggestions = descriptionController.text.isEmpty;
      });
    });
  }

  @override
  void dispose() {
    descriptionController.dispose();
    _historyBloc.close();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final userInput = descriptionController.text.trim();
    if (userInput.isEmpty) return;
    debugPrint('User submitted: $userInput');

    // 1) Send the prompt to shopping assistant flow
    context.read<ChatBloc>().add(SendPromptRequested(userInput));

    // 2) Retrieve cached user email from auth local data source
    final prefs = await SharedPreferences.getInstance();
    final local = LocalDataSourceImpl(prefs);
    final cachedUser = await local.getCachedUser();
    final email = cachedUser?.email ?? 'anonymous@example.com';

    // 3) Create chat history using the prompt as chat title
    _historyBloc.add(history_events.CreateChatEvent(userEmail: email, chatTitle: userInput));

    // 4) Show modal with chat title(s)
    _openHistoryModal();

    // 5) Navigate to detail page as originally
    Navigator.of(
      context,
    ).pushReplacementNamed('/detailChat', arguments: userInput);
    descriptionController.clear();
  }

  void _openHistoryModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return BlocProvider.value(
          value: _historyBloc,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Search history',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<history.ChatBloc, history_states.ChatState>(
                    builder: (context, state) {
                      if (state is history_states.ChatLoading) {
                        return const Center(child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      // if (state is history_states.ChatLoaded) {
                      //   // final title = state.chats.chatTitle;
                      //   final dateLabel = 'Just now';
                      //   return _HistoryListSection(
                      //     sectionTitle: 'Last 7 days',
                      //     // items: [
                      //     //   _HistoryItem(title: title, subtitle: dateLabel),
                      //     // ],
                      //   );
                      // }
                      if (state is history_states.ChatError) {
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            state.message,
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [

        Padding(
            padding: const EdgeInsets.only(top: 190),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(80),
              child: Image.asset(
                'assets/icon/logo.jpg',
                height: 90,
                
              ),
            ),
          ),



           Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 24.0, right: 24.0),
              child: Center(
                child: Text(
                  getText('get the product recommendations you need!'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          if (showSuggestions)
            SuggestionBox(descriptionController: descriptionController),
          PromptInput(
            onSubmit: _handleSubmit,
            descriptionController: descriptionController,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _HistoryListSection extends StatelessWidget {
  final String sectionTitle;
  final List<_HistoryItem> items;
  const _HistoryListSection({required this.sectionTitle, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sectionTitle,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
        ),
        const SizedBox(height: 8),
        ...items.map((e) => e),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final String title;
  final String subtitle;
  const _HistoryItem({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: const Icon(Icons.more_horiz, size: 20),
      onTap: () => Navigator.pop(context),
    );
  }
}
