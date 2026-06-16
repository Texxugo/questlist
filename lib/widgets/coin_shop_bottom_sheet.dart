import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class CoinReward {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final int cost;
  final String? themeKey;

  const CoinReward({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.cost,
    this.themeKey,
  });
}

const kRewards = [
  CoinReward(
    id: 'msg_pack_1',
    name: 'Pack Motivacional I',
    description: 'Mensagens de motivação para o dia a dia',
    emoji: '💬',
    cost: 5,
  ),
  CoinReward(
    id: 'msg_pack_2',
    name: 'Pack Motivacional II',
    description: 'Citações de grandes líderes e pensadores',
    emoji: '📣',
    cost: 5,
  ),
  CoinReward(
    id: 'theme_ocean',
    name: 'Tema Oceano',
    description: 'Paleta azul serena do oceano',
    emoji: '🌊',
    cost: 20,
    themeKey: 'ocean',
  ),
  CoinReward(
    id: 'theme_fire',
    name: 'Tema Fogo',
    description: 'Paleta quente e enérgica',
    emoji: '🔥',
    cost: 20,
    themeKey: 'fire',
  ),
  CoinReward(
    id: 'theme_forest',
    name: 'Tema Floresta',
    description: 'Paleta verde e refrescante',
    emoji: '🌿',
    cost: 20,
    themeKey: 'forest',
  ),
];

class CoinShopBottomSheet extends StatelessWidget {
  const CoinShopBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<UserProvider>(),
        child: const CoinShopBottomSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final profile = userProvider.profile;
    final cs = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'LOJA',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: cs.onSurface,
                  ),
                ),
                Row(
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 4),
                    Text(
                      '${profile.currentCoins}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: kRewards.length,
              itemBuilder: (context, index) {
                final reward = kRewards[index];
                final owned = profile.purchasedRewardIds.contains(reward.id);
                final canAfford = profile.currentCoins >= reward.cost;

                return ListTile(
                  leading: Text(reward.emoji, style: const TextStyle(fontSize: 28)),
                  title: Text(
                    reward.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    reward.description,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  trailing: owned
                      ? Chip(
                          label: Text(
                            'POSSUÍDO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          backgroundColor: cs.surfaceContainerHighest,
                        )
                      : ElevatedButton(
                          onPressed: canAfford
                              ? () async {
                                  await userProvider.purchaseReward(
                                    reward.id,
                                    reward.cost,
                                    themeKey: reward.themeKey,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${reward.name} desbloqueado!'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cs.inverseSurface,
                            foregroundColor: cs.onInverseSurface,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          child: Text('🪙 ${reward.cost}'),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
