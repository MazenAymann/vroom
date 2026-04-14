import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kAccessToken = 'access_token';

  Future<String?> readAccessToken() => _storage.read(key: _kAccessToken);

  Future<void> writeAccessToken(String accessToken) async {
    await _storage.write(key: _kAccessToken, value: accessToken);
  }

  Future<void> clear() async {
    await _storage.delete(key: _kAccessToken);
  }
}

