class Chat {
  const Chat({
    required this.id,
    required this.otherUserId,
    required this.otherUserDisplayName,
    required this.lastMessageAt,
    required this.unreadCount,
  });

  final int id;
  final int otherUserId;
  final String otherUserDisplayName;
  final DateTime? lastMessageAt;
  final int unreadCount;

  factory Chat.fromJson(Map<String, dynamic> json) {
    final last = json['lastMessageAt'];
    return Chat(
      id: (json['id'] as num).toInt(),
      otherUserId: (json['otherUserId'] as num).toInt(),
      otherUserDisplayName: (json['otherUserDisplayName'] as String?) ?? '',
      lastMessageAt: (last is String && last.isNotEmpty) ? DateTime.parse(last) : null,
      unreadCount: (json['unreadCount'] as num).toInt(),
    );
  }
}

