import 'package:flutter/material.dart';
import 'package:vroom/models/chat_preview.dart';

class DeliveryStatusIcon extends StatelessWidget {
  const DeliveryStatusIcon({super.key, required this.status});

  final MessageDeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    IconData icon;
    Color color;

    switch (status) {
      case MessageDeliveryStatus.sent:
        icon = Icons.check;
        color = cs.onSurfaceVariant;
        break;
      case MessageDeliveryStatus.delivered:
        icon = Icons.done_all;
        color = cs.onSurfaceVariant;
        break;
      case MessageDeliveryStatus.read:
        icon = Icons.done_all;
        color = cs.primary;
        break;
    }

    return Icon(icon, size: 18, color: color);
  }
}

