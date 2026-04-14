import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vroom/api/chat_messages_api.dart';
import 'package:vroom/models/chat_message.dart';
import 'package:vroom/ws/chat_ws_client.dart';
import 'package:vroom/ws/ws_models.dart';
import 'dart:async';

sealed class ChatMessagesState {
  const ChatMessagesState();
}

final class ChatMessagesLoading extends ChatMessagesState {
  const ChatMessagesLoading();
}

final class ChatMessagesLoaded extends ChatMessagesState {
  const ChatMessagesLoaded(this.messages);
  final List<ChatMessage> messages;
}

final class ChatMessagesError extends ChatMessagesState {
  const ChatMessagesError(this.error);
  final Object error;
}

class ChatMessagesCubit extends Cubit<ChatMessagesState> {
  ChatMessagesCubit({
    required int chatId,
    ChatMessagesApi? api,
    ChatWsClient? ws,
  })  : _chatId = chatId,
        _api = api ?? ChatMessagesApi(),
        _ws = ws ?? ChatWsClient(),
        super(const ChatMessagesLoading());

  final int _chatId;
  final ChatMessagesApi _api;
  final ChatWsClient _ws;

  StreamSubscription<WsOutboundMessage>? _wsSub;

  Future<void> load() async {
    emit(const ChatMessagesLoading());
    try {
      final page = await _api.listMessages(_chatId);
      emit(ChatMessagesLoaded(page.content));
      await _ensureWs();
      _ws.trySend(WsInboundMessage(type: WsMessageType.readReceipt, chatId: _chatId));
    } catch (e) {
      emit(ChatMessagesError(e));
    }
  }

  Future<void> refresh() async {
    try {
      final page = await _api.listMessages(_chatId);
      emit(ChatMessagesLoaded(page.content));
    } catch (e) {
      emit(ChatMessagesError(e));
    }
  }

  Future<void> sendText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _ensureWs();

    final clientId = 'c_${DateTime.now().microsecondsSinceEpoch}';

    // Optimistic UI: add a local "sent" message immediately.
    final optimistic = ChatMessage(
      id: -DateTime.now().millisecondsSinceEpoch,
      chatId: _chatId,
      senderId: -1,
      senderDisplayName: '',
      content: trimmed,
      type: ChatMessageType.text,
      status: ChatMessageStatus.sent,
      messageClientId: clientId,
      createdAt: DateTime.now(),
    );
    _upsertMessage(optimistic);

    _ws.trySend(
      WsInboundMessage(
        type: WsMessageType.chat,
        chatId: _chatId,
        messageClientId: clientId,
        messageType: ChatMessageType.text,
        content: trimmed,
      ),
    );
  }

  Future<void> _ensureWs() async {
    if (_wsSub != null) return;
    await _ws.connect();
    _wsSub = _ws.messages.listen(_onWsMessage);
  }

  void _onWsMessage(WsOutboundMessage m) {
    switch (m.type) {
      case WsMessageType.delivery:
      case WsMessageType.chat:
        if (m.chatId != _chatId) return;
        final msg = _fromWs(m);
        if (msg != null) _upsertMessage(msg);
        return;
      case WsMessageType.ack:
        if (m.chatId != _chatId) return;
        _applyAck(m);
        return;
      case WsMessageType.statusUpdate:
        if (m.chatId != _chatId) return;
        _applyStatusUpdate(m);
        return;
      case WsMessageType.error:
      case WsMessageType.ping:
      case WsMessageType.pong:
      case WsMessageType.readReceipt:
        return;
    }
  }

  ChatMessage? _fromWs(WsOutboundMessage m) {
    final id = m.messageId;
    final chatId = m.chatId;
    final senderId = m.senderId;
    final createdAt = m.createdAt;
    if (id == null || chatId == null || senderId == null || createdAt == null) return null;
    return ChatMessage(
      id: id,
      chatId: chatId,
      senderId: senderId,
      senderDisplayName: m.senderDisplayName ?? '',
      content: m.content ?? '',
      type: m.messageType ?? ChatMessageType.text,
      status: m.status ?? ChatMessageStatus.sent,
      messageClientId: m.messageClientId ?? '',
      createdAt: createdAt,
    );
  }

  void _applyAck(WsOutboundMessage m) {
    final state = this.state;
    if (state is! ChatMessagesLoaded) return;

    final clientId = m.messageClientId;
    final serverId = m.messageId;
    final createdAt = m.createdAt;
    final status = m.status;
    if (clientId == null || clientId.isEmpty) return;

    final list = state.messages.toList(growable: true);
    final idx = list.indexWhere((x) => x.messageClientId == clientId);
    if (idx < 0) return;

    final old = list[idx];
    list[idx] = ChatMessage(
      id: serverId ?? old.id,
      chatId: old.chatId,
      senderId: old.senderId,
      senderDisplayName: old.senderDisplayName,
      content: old.content,
      type: old.type,
      status: status ?? old.status,
      messageClientId: old.messageClientId,
      createdAt: createdAt ?? old.createdAt,
    );
    emit(ChatMessagesLoaded(list));
  }

  void _applyStatusUpdate(WsOutboundMessage m) {
    final state = this.state;
    if (state is! ChatMessagesLoaded) return;

    final targetId = m.messageId;
    final clientId = m.messageClientId;
    final newStatus = m.newStatus;
    if (newStatus == null) return;

    final list = state.messages.toList(growable: true);
    final idx = targetId != null
        ? list.indexWhere((x) => x.id == targetId)
        : (clientId != null ? list.indexWhere((x) => x.messageClientId == clientId) : -1);
    if (idx < 0) return;

    final old = list[idx];
    list[idx] = ChatMessage(
      id: old.id,
      chatId: old.chatId,
      senderId: old.senderId,
      senderDisplayName: old.senderDisplayName,
      content: old.content,
      type: old.type,
      status: newStatus,
      messageClientId: old.messageClientId,
      createdAt: old.createdAt,
    );
    emit(ChatMessagesLoaded(list));
  }

  void _upsertMessage(ChatMessage msg) {
    final state = this.state;
    if (state is! ChatMessagesLoaded) return;

    final list = state.messages.toList(growable: true);
    final byId = list.indexWhere((x) => x.id == msg.id && msg.id > 0);
    final byClientId = (byId < 0 && msg.messageClientId.isNotEmpty)
        ? list.indexWhere((x) => x.messageClientId == msg.messageClientId)
        : -1;
    final idx = byId >= 0 ? byId : byClientId;

    if (idx >= 0) {
      list[idx] = msg;
    } else {
      // UI list is reversed=true, so newer messages should be earlier in the list.
      list.insert(0, msg);
    }
    emit(ChatMessagesLoaded(list));
  }

  @override
  Future<void> close() async {
    await _wsSub?.cancel();
    _wsSub = null;
    await _ws.dispose();
    return super.close();
  }
}

