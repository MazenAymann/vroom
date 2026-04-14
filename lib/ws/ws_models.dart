import 'package:vroom/models/chat_message.dart';

enum WsMessageType {
  chat,
  ack,
  delivery,
  statusUpdate,
  readReceipt,
  ping,
  pong,
  error,
}

WsMessageType? wsMessageTypeFromJson(Object? raw) {
  final s = (raw as String?)?.toUpperCase();
  return switch (s) {
    'CHAT' => WsMessageType.chat,
    'ACK' => WsMessageType.ack,
    'DELIVERY' => WsMessageType.delivery,
    'STATUS_UPDATE' => WsMessageType.statusUpdate,
    'READ_RECEIPT' => WsMessageType.readReceipt,
    'PING' => WsMessageType.ping,
    'PONG' => WsMessageType.pong,
    'ERROR' => WsMessageType.error,
    _ => null,
  };
}

String wsMessageTypeToJson(WsMessageType t) {
  return switch (t) {
    WsMessageType.chat => 'CHAT',
    WsMessageType.ack => 'ACK',
    WsMessageType.delivery => 'DELIVERY',
    WsMessageType.statusUpdate => 'STATUS_UPDATE',
    WsMessageType.readReceipt => 'READ_RECEIPT',
    WsMessageType.ping => 'PING',
    WsMessageType.pong => 'PONG',
    WsMessageType.error => 'ERROR',
  };
}

ChatMessageType wsChatMessageTypeFromJson(Object? raw) {
  switch ((raw as String?)?.toUpperCase()) {
    case 'TEXT':
    default:
      return ChatMessageType.text;
  }
}

String wsChatMessageTypeToJson(ChatMessageType t) {
  switch (t) {
    case ChatMessageType.text:
      return 'TEXT';
  }
}

ChatMessageStatus wsMessageStatusFromJson(Object? raw) {
  switch ((raw as String?)?.toUpperCase()) {
    case 'DELIVERED':
      return ChatMessageStatus.delivered;
    case 'READ':
      return ChatMessageStatus.read;
    case 'SENT':
    default:
      return ChatMessageStatus.sent;
  }
}

String wsMessageStatusToJson(ChatMessageStatus s) {
  switch (s) {
    case ChatMessageStatus.sent:
      return 'SENT';
    case ChatMessageStatus.delivered:
      return 'DELIVERED';
    case ChatMessageStatus.read:
      return 'READ';
  }
}

class WsInboundMessage {
  WsInboundMessage({
    required this.type,
    this.chatId,
    this.messageClientId,
    this.messageType = ChatMessageType.text,
    this.content,
  });

  final WsMessageType type;
  final int? chatId;
  final String? messageClientId;
  final ChatMessageType messageType;
  final String? content;

  Map<String, dynamic> toJson() {
    return {
      'type': wsMessageTypeToJson(type),
      if (chatId != null) 'chatId': chatId,
      if (messageClientId != null) 'messageClientId': messageClientId,
      'messageType': wsChatMessageTypeToJson(messageType),
      if (content != null) 'content': content,
    };
  }
}

class WsOutboundMessage {
  WsOutboundMessage({
    required this.type,
    this.messageId,
    this.chatId,
    this.senderId,
    this.senderDisplayName,
    this.content,
    this.messageType,
    this.status,
    this.messageClientId,
    this.createdAt,
    this.newStatus,
    this.errorCode,
    this.errorMessage,
  });

  final WsMessageType type;

  final int? messageId;
  final int? chatId;
  final int? senderId;
  final String? senderDisplayName;
  final String? content;
  final ChatMessageType? messageType;
  final ChatMessageStatus? status;
  final String? messageClientId;
  final DateTime? createdAt;

  final ChatMessageStatus? newStatus;

  final String? errorCode;
  final String? errorMessage;

  factory WsOutboundMessage.fromJson(Map<String, dynamic> json) {
    final type = wsMessageTypeFromJson(json['type']);
    if (type == null) {
      throw const FormatException('Unknown WsMessageType');
    }
    final createdAtRaw = json['createdAt'];
    return WsOutboundMessage(
      type: type,
      messageId: (json['messageId'] as num?)?.toInt(),
      chatId: (json['chatId'] as num?)?.toInt(),
      senderId: (json['senderId'] as num?)?.toInt(),
      senderDisplayName: json['senderDisplayName'] as String?,
      content: json['content'] as String?,
      messageType: json['messageType'] == null ? null : wsChatMessageTypeFromJson(json['messageType']),
      status: json['status'] == null ? null : wsMessageStatusFromJson(json['status']),
      messageClientId: json['messageClientId'] as String?,
      createdAt: createdAtRaw is String ? DateTime.tryParse(createdAtRaw) : null,
      newStatus: json['newStatus'] == null ? null : wsMessageStatusFromJson(json['newStatus']),
      errorCode: json['errorCode'] as String?,
      errorMessage: json['errorMessage'] as String?,
    );
  }
}

