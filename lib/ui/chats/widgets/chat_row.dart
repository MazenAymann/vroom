import 'package:flutter/material.dart';
import 'package:vroom/models/chat_preview.dart';
import 'package:vroom/ui/chats/widgets/avatar_with_online_indicator.dart';
import 'package:vroom/ui/chats/widgets/delivery_status_icon.dart';
import 'package:vroom/ui/chats/widgets/unread_badge.dart';

class ChatRow extends StatelessWidget {
  const ChatRow({
    super.key,
    required this.chat,
    required this.colorScheme,
    required this.onTap,
  });

  final ChatPreview chat;
  final ColorScheme colorScheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = colorScheme.surface.withValues(alpha: 0.08);
    final border = colorScheme.onSurface.withValues(alpha: 0.10);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              AvatarWithOnlineIndicator(
                isOnline: chat.isOnline,
                onlineColor: const Color(0xFF22C55E),
                backgroundColor: colorScheme.surfaceContainerHighest,
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chat.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          chat.timeLabel ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        DeliveryStatusIcon(status: chat.status),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            chat.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (chat.unreadCount > 0) ...[
                          const SizedBox(width: 10),
                          UnreadBadge(
                            count: chat.unreadCount,
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

