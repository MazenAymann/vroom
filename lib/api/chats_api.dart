import 'dart:convert';

import 'package:vroom/api/api_client.dart';
import 'package:vroom/api/api_config.dart';
import 'package:vroom/models/chat.dart';

class ChatsApi {
  ChatsApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Chat>> listChats() async {
    final uri = ApiConfig.uri(ApiConfig.chatsPath);
    final res = await _client.get(uri);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to load chats (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);
    if (decoded is! List) {
      throw Exception('Unexpected response shape (expected list)');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Chat.fromJson)
        .toList(growable: false);
  }
}

