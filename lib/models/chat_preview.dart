enum MessageDeliveryStatus { sent, delivered, read }

class ChatPreview {
  const ChatPreview({
    required this.name,
    required this.lastMessage,
    required this.status,
    required this.isOnline,
    required this.timeLabel,
    required this.unreadCount,
  });

  final String name;
  final String lastMessage;
  final MessageDeliveryStatus status;
  final bool isOnline;
  final String? timeLabel;
  final int unreadCount;
}

