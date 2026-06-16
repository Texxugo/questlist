import 'package:flutter/material.dart' hide Badge;
import '../models/badge.dart';

class BadgeChip extends StatelessWidget {
  final Badge badge;

  const BadgeChip({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locked = !badge.isUnlocked;

    return Tooltip(
      message: badge.description,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              if (locked)
                ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0,      0,      0,      0.4, 0,
                  ]),
                  child: Text(badge.emoji, style: const TextStyle(fontSize: 32)),
                )
              else
                Text(badge.emoji, style: const TextStyle(fontSize: 32)),
              if (locked)
                const Positioned(
                  bottom: 0,
                  right: 0,
                  child: Text('🔒', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            badge.name,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: locked ? cs.onSurfaceVariant : cs.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
