import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:vroom/api/token_store.dart';
import 'package:vroom/ws/ws_models.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

class ChatWsClient {
  ChatWsClient({
    TokenStore? tokenStore,
    Uri? endpoint,
  })  : _tokens = tokenStore ?? TokenStore(),
        _endpoint = endpoint ?? Uri.parse('ws://192.168.1.190:8082/ws/chat');

  static const _tag = 'WS';

  final TokenStore _tokens;
  final Uri _endpoint;

  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  Timer? _pingTimer;
  bool _closedByUser = false;
  bool _connecting = false;

  final _out = StreamController<WsOutboundMessage>.broadcast();
  Stream<WsOutboundMessage> get messages => _out.stream;

  bool get isConnected => _channel != null;

  Future<void> connect() async {
    if (_channel != null || _connecting) return;
    _closedByUser = false;
    _connecting = true;

    final access = await _tokens.readAccessToken();

    // Browser WebSocket does not allow setting custom headers. If your backend
    // requires auth for web, you’ll want to switch to a query-param token.
    final headers = (!kIsWeb && access != null && access.isNotEmpty)
        ? <String, dynamic>{'Authorization': 'Bearer $access'}
        : null;

    _log('CONNECT', {
      'url': _endpoint.toString(),
      'auth': headers != null ? 'header' : (kIsWeb ? 'none(web)' : 'none'),
    });

    final ch = IOWebSocketChannel.connect(_endpoint, headers: headers);
    _channel = ch;
    _connecting = false;
    _log('CONNECTED');

    _sub = ch.stream.listen(
      (event) {
        _handleEvent(event);
      },
      onError: (e, st) {
        _log('ERROR', {'error': e.toString()});
        _cleanup();
        _scheduleReconnect();
      },
      onDone: () {
        _log('DONE');
        _cleanup();
        _scheduleReconnect();
      },
      cancelOnError: false,
    );

    _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      trySend(WsInboundMessage(type: WsMessageType.ping));
    });
  }

  Future<void> close() async {
    _closedByUser = true;
    _log('CLOSE');
    await _sub?.cancel();
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _cleanup();
  }

  void trySend(WsInboundMessage msg) {
    final ch = _channel;
    if (ch == null) {
      _log('SEND_SKIP', {'reason': 'not_connected', ...msg.toJson()});
      return;
    }
    final payload = msg.toJson();
    _log('SEND', payload);
    ch.sink.add(jsonEncode(payload));
  }

  void _handleEvent(Object? event) {
    final text = switch (event) {
      String s => s,
      List<int> bytes => utf8.decode(bytes),
      _ => null,
    };
    if (text == null) return;

    _log('RECV_RAW', {'len': text.length, 'preview': _preview(text)});

    Map<String, dynamic> decoded;
    try {
      final obj = jsonDecode(text);
      if (obj is! Map<String, dynamic>) return;
      decoded = obj;
    } catch (_) {
      return;
    }

    WsOutboundMessage msg;
    try {
      msg = WsOutboundMessage.fromJson(decoded);
    } catch (_) {
      return;
    }

    _log('RECV', decoded);

    if (msg.type == WsMessageType.ping) {
      trySend(WsInboundMessage(type: WsMessageType.pong));
    }

    _out.add(msg);
  }

  void _scheduleReconnect() {
    if (_closedByUser) return;
    if (_channel != null) return; 
    if (_connecting) return;
    _log('RECONNECT_SCHEDULE', {'inMs': 2000});
    Future<void>.delayed(const Duration(seconds: 2), () async {
      if (_closedByUser) return;
      await connect();
    });
  }

  void _cleanup() {
    _sub = null;
    _channel = null;
    _pingTimer?.cancel();
    _pingTimer = null;
    _connecting = false;
  }

  Future<void> dispose() async {
    await close();
    await _out.close();
  }

  void _log(String event, [Map<String, Object?>? data]) {
    if (!kDebugMode) return;
    final ts = DateTime.now().toIso8601String();
    final base = '[$ts] $_tag $event';
    if (data == null || data.isEmpty) {
      debugPrint(base);
      return;
    }
    debugPrint('$base ${_compactJson(data)}');
  }

  String _compactJson(Object? value) {
    try {
      return jsonEncode(value);
    } catch (_) {
      return value.toString();
    }
  }

  String _preview(String s, {int max = 180}) {
    final trimmed = s.replaceAll('\n', ' ').replaceAll('\r', ' ').trim();
    if (trimmed.length <= max) return trimmed;
    return '${trimmed.substring(0, max)}…';
  }
}

