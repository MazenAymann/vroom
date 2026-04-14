import 'package:flutter/material.dart';

class FancyBackground extends StatelessWidget {
  const FancyBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0B0F19),
            const Color(0xFF0B0F19),
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
          ],
          stops: const [0, 0.65, 1],
        ),
      ),
    );
  }
}

