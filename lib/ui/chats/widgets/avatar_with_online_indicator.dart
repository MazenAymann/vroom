import 'package:flutter/material.dart';

class AvatarWithOnlineIndicator extends StatelessWidget {
  const AvatarWithOnlineIndicator({
    super.key,
    required this.isOnline,
    required this.onlineColor,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final bool isOnline;
  final Color onlineColor;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.85),
                Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.85),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(2),
          child: CircleAvatar(
            backgroundColor: backgroundColor,
            child: Icon(Icons.person, color: foregroundColor),
          ),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onlineColor,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

