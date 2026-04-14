enum ChatMessageType { text }

enum ChatMessageStatus { sent, delivered, read }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderDisplayName,
    required this.content,
    required this.type,
    required this.status,
    required this.messageClientId,
    required this.createdAt,
  });

  final int id;
  final int chatId;
  final int senderId;
  final String senderDisplayName;
  final String content;
  final ChatMessageType type;
  final ChatMessageStatus status;
  final String messageClientId;
  final DateTime createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] as num).toInt(),
      chatId: (json['chatId'] as num).toInt(),
      senderId: (json['senderId'] as num).toInt(),
      senderDisplayName: (json['senderDisplayName'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      type: _parseType(json['messageType']),
      status: _parseStatus(json['status']),
      messageClientId: (json['messageClientId'] as String?) ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static ChatMessageType _parseType(Object? raw) {
    switch ((raw as String?)?.toUpperCase()) {
      case 'TEXT':
      default:
        return ChatMessageType.text;
    }
  }

  static ChatMessageStatus _parseStatus(Object? raw) {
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
}

