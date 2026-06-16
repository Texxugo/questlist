import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mascot_provider.dart';
import '../widgets/mascot/dragon_mascot.dart';
import 'home_screen.dart';
import 'pomodoro_screen.dart';
import 'profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    PomodoroScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => context.read<MascotProvider>().onUserInteraction(),
      onPanDown: (_) => context.read<MascotProvider>().onUserInteraction(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        body: Stack(
          children: [
            IndexedStack(
              index: _index,
              children: _screens,
            ),
            Positioned(
              bottom: 8,
              right: 16,
              child: const DragonMascot(),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) {
            context.read<MascotProvider>().onUserInteraction();
            setState(() => _index = i);
          },
          backgroundColor: cs.surface,
          indicatorColor: cs.inverseSurface.withValues(alpha: 0.15),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.checklist_outlined),
              selectedIcon: Icon(Icons.checklist, color: cs.inverseSurface),
              label: 'Tarefas',
            ),
            NavigationDestination(
              icon: const Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer, color: cs.inverseSurface),
              label: 'Pomodoro',
            ),
          ],
        ),
        floatingActionButton: null,
      ),
    );
  }
}

// FAB passthrough — HomeScreen's FAB still needs to appear when on index 0
// HomeScreen manages its own FAB via its Scaffold, which works with IndexedStack.

extension AppShellNav on BuildContext {
  void navigateToProfile() {
    Navigator.of(this).push(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }
}
