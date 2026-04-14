import 'dart:convert';

import 'package:vroom/api/api_client.dart';
import 'package:vroom/api/api_config.dart';
import 'package:vroom/models/chat_message.dart';
import 'package:vroom/models/paged.dart';

class ChatMessagesApi {
  ChatMessagesApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Paged<ChatMessage>> listMessages(int chatId) async {
    final uri = ApiConfig.uri(ApiConfig.chatMessagesPath(chatId));
    final res = await _client.get(uri);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to load messages (${res.statusCode})');
    }

    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response shape (expected object)');
    }

    return Paged.fromJson(decoded, itemFromJson: ChatMessage.fromJson);
  }
}

