import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mascot_provider.dart';
import '../providers/pomodoro_provider.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pomo = context.watch<PomodoroProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: const Text(
          'POMODORO',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.5),
        ),
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: cs.outlineVariant),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<PomodoroProvider>().reset(),
            tooltip: 'Reiniciar',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        children: [
          // Phase chips
          _PhaseChips(current: pomo.phase),
          const SizedBox(height: 32),

          // Circular timer
          Center(
            child: SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: pomo.progress,
                      strokeWidth: 10,
                      backgroundColor: cs.outlineVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(cs.inverseSurface),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        pomo.timeLabel,
                        style: TextStyle(
                          fontSize: 52,
                          fontWeight: FontWeight.w800,
                          color: cs.onSurface,
                          letterSpacing: -1,
                        ),
                      ),
                      Text(
                        pomo.phaseName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Task selector
          _TaskSelector(pomo: pomo),
          const SizedBox(height: 24),

          // Controls
          _Controls(pomo: pomo),
          const SizedBox(height: 20),

          // Cycles info
          Center(
            child: Text(
              '🍅 × ${pomo.cyclesCompleted} ciclos concluídos nesta sessão',
              style: TextStyle(
                fontSize: 13,
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Reward hint
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🎁', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text(
                  'Cada ciclo de foco: +15 XP  •  +7 🪙',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseChips extends StatelessWidget {
  final PomodoroPhase current;
  const _PhaseChips({required this.current});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final phases = [
      (PomodoroPhase.focus, 'Foco'),
      (PomodoroPhase.shortBreak, 'Pausa Curta'),
      (PomodoroPhase.longBreak, 'Pausa Longa'),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: phases.map((entry) {
        final (phase, label) = entry;
        final isSelected = current == phase;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? cs.inverseSurface : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? cs.onInverseSurface : cs.onSurfaceVariant,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _TaskSelector extends StatelessWidget {
  final PomodoroProvider pomo;
  const _TaskSelector({required this.pomo});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final allTasks = context
        .watch<TaskProvider>()
        .tasks
        .where((t) => !t.isCompleted)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TRABALHANDO EM',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String?>(
              value: pomo.selectedTask?.id,
              hint: Text(
                'Selecionar tarefa...',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
              ),
              isExpanded: true,
              dropdownColor: cs.surface,
              style: TextStyle(color: cs.onSurface, fontSize: 14),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(
                    'Sem tarefa vinculada',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
                ...allTasks.map(
                  (t) => DropdownMenuItem<String?>(
                    value: t.id,
                    child: Text(
                      t.title,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (id) {
                final task = id == null
                    ? null
                    : allTasks.firstWhere((t) => t.id == id);
                context.read<PomodoroProvider>().selectTask(task);
              },
            ),
          ),
        ),
        if (pomo.selectedTask != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('🍅', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                '${pomo.selectedTask!.pomodorosCompleted} pomodoros nesta tarefa',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  final PomodoroProvider pomo;
  const _Controls({required this.pomo});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final user = context.read<UserProvider>();
    final tasks = context.read<TaskProvider>();
    final mascot = context.read<MascotProvider>();

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: pomo.isRunning
                ? () => context.read<PomodoroProvider>().pause()
                : () => context.read<PomodoroProvider>().start(user, tasks, mascot),
            icon: Icon(pomo.isRunning ? Icons.pause : Icons.play_arrow),
            label: Text(
              pomo.isRunning ? 'PAUSAR' : 'INICIAR',
              style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.inverseSurface,
              foregroundColor: cs.onInverseSurface,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        if (pomo.phase == PomodoroPhase.focus) ...[
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () =>
                context.read<PomodoroProvider>().skipPhase(user, tasks, mascot),
            style: OutlinedButton.styleFrom(
              foregroundColor: cs.onSurface,
              side: BorderSide(color: cs.outlineVariant),
              minimumSize: const Size(52, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Icon(Icons.skip_next),
          ),
        ],
      ],
    );
  }
}
