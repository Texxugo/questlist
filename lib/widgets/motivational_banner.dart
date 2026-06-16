import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/motivational_packs.dart';
import '../providers/user_provider.dart';

class MotivationalBanner extends StatelessWidget {
  const MotivationalBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<UserProvider>().profile;
    final owned = profile.purchasedRewardIds
        .where(kMotivationalPacks.containsKey)
        .toList();

    if (owned.isEmpty) return const SizedBox.shrink();

    final allMessages = owned
        .expand((id) => kMotivationalPacks[id]!)
        .toList();

    final now = DateTime.now();
    final index = (now.day + now.month * 31) % allMessages.length;
    final message = allMessages[index];

    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cs.tertiaryContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: cs.tertiaryContainer,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('💬', style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: cs.onTertiaryContainer,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
