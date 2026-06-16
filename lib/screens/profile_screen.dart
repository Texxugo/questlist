import 'package:flutter/material.dart' hide Badge;
import 'package:provider/provider.dart';
import '../models/badge.dart';
import '../providers/user_provider.dart';
import '../widgets/badge_chip.dart';
import '../widgets/coin_shop_bottom_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final profile = userProvider.profile;
    final cs = Theme.of(context).colorScheme;

    final allBadges = Badge.all();
    final badgesWithState = allBadges.map((b) {
      if (profile.unlockedBadges.contains(b.id)) {
        return b.copyWith(isUnlocked: true);
      }
      return b;
    }).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text(
          'PERFIL',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: cs.outlineVariant),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Dark mode toggle
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SwitchListTile(
              title: Text(
                'Modo Escuro',
                style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface),
              ),
              secondary: Icon(
                profile.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: cs.onSurface,
              ),
              value: profile.isDarkMode,
              onChanged: (_) => context.read<UserProvider>().toggleDarkMode(),
              activeThumbColor: cs.onInverseSurface,
              activeTrackColor: cs.inverseSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),
          // Level circle
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.inverseSurface,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'NÍV.',
                      style: TextStyle(
                        fontSize: 10,
                        color: cs.onInverseSurface.withValues(alpha: 0.7),
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '${profile.level}',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: cs.onInverseSurface,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Stats rows
          Row(
            children: [
              _stat(context, 'XP TOTAL', '${profile.totalXp}', '⚡'),
              _stat(context, 'MOEDAS', '${profile.currentCoins}', '🪙'),
              _stat(context, 'SEQUÊNCIA', '${profile.currentStreak}d', '🔥'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _stat(context, 'TAREFAS', '${profile.totalTasksCompleted}', '✅'),
              _stat(context, 'DIFÍCEIS', '${profile.hardTasksCompleted}', '💎'),
              _stat(context, 'POMODOROS', '${profile.totalPomodorosCompleted}', '🍅'),
            ],
          ),
          const SizedBox(height: 24),
          _SectionHeader(title: 'CONQUISTAS', cs: cs),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 8,
              childAspectRatio: 0.75,
            ),
            itemCount: badgesWithState.length,
            itemBuilder: (context, i) => BadgeChip(badge: badgesWithState[i]),
          ),
          const SizedBox(height: 24),
          _SectionHeader(title: 'LOJA DE MOEDAS', cs: cs),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => CoinShopBottomSheet.show(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: cs.onSurface,
              side: BorderSide(color: cs.outlineVariant),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🪙 ', style: TextStyle(fontSize: 16)),
                Text(
                  'Abrir Loja  •  ${profile.currentCoins} moedas disponíveis',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value, String emoji) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 0.5,
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final ColorScheme cs;
  const _SectionHeader({required this.title, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: cs.onSurfaceVariant,
      ),
    );
  }
}
