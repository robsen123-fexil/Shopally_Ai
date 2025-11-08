import 'dart:io';

import 'package:shopallymobile/features/chat_history/data/model/chat_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatRemoteDataSource {
  final http.Client client;

  ChatRemoteDataSource(this.client);

  Future<ChatRemoteModel> createChat(String userEmail, String chatTitle) async {
    final url = Uri.parse(
      'https://g6-shopally-history.onrender.com/api/chat-history/v1/users/$userEmail/chats',
    );

    final response = await client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({"chat_title": chatTitle}),
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> jsonBody = jsonDecode(response.body);
      return ChatRemoteModel.fromJson(jsonBody['data']);
    } else {
      throw Exception('Failed to create chat: ${response.body}');
    }
  }

  Future<List<ChatRemoteModel>> getAllChats(String userEmail) async {
    final url = Uri.parse(
      'https://g6-shopally-history.onrender.com/api/chat-history/v1/users/$userEmail/chats',
    );

    final response = await client.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody = jsonDecode(response.body);
      final List data = jsonBody['data'] ?? [];
      return data.map((e) => ChatRemoteModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load chats: ${response.body}');
    }
  }
}
