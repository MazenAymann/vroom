class ApiConfig {
  static const String baseUrl = 'http://192.168.1.190:8082';

  /// Your prompt included `http://http://...` and `//api...`; normalize here.
  static Uri uri(String path) {
    final normalized =
        path.startsWith('/') ? path : '/$path'; // ensure one leading slash
    return Uri.parse(baseUrl + normalized);
  }

  static const String chatsPath = '/api/v1/chats';

  static String chatMessagesPath(int chatId) => '/api/v1/chats/$chatId/messages';

  /// Update this to your backend refresh endpoint.
  ///
  /// Common patterns:
  /// - `/api/v1/auth/refresh`
  /// - `/api/v1/auth/refresh-token`
  static const String refreshPath = '/api/v1/auth/refresh';
}

