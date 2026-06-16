import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/mascot_provider.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/achievement_dialog.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/kanban_board.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/motivational_banner.dart';
import '../widgets/streak_banner.dart';
import '../widgets/task_card.dart';
import '../widgets/xp_progress_bar.dart';
import 'add_task_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  TaskCategory? _selectedCategory;
  bool _isKanbanView = false;

  void _onTaskCompleted(AwardResult? result) {
    if (result == null) return;
    context.read<MascotProvider>().trigger(MascotState.celebrate);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (result.leveledUp) {
        await LevelUpDialog.show(context, result.newLevel);
      }
      if (result.newBadges.isNotEmpty && mounted) {
        await AchievementDialog.show(context, result.newBadges);
      }
    });
  }

  Future<void> _moveTask(Task task, KanbanStatus newStatus) async {
    final taskProvider = context.read<TaskProvider>();
    final userProvider = context.read<UserProvider>();
    final mascot = context.read<MascotProvider>();

    mascot.onUserInteraction();
    final result = await taskProvider.moveToStatus(task.id, newStatus, userProvider);
    if (result != null) {
      _onTaskCompleted(result);
    }
  }

  void _goToAddTask({Task? task}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddTaskScreen(existingTask: task)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tasks = context.watch<TaskProvider>().filtered(_selectedCategory);

    return Scaffold(
      backgroundColor: cs.surfaceContainerHighest,
      appBar: AppBar(
        title: const Text(
          'QuestList',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5),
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
            icon: Icon(
              _isKanbanView ? Icons.checklist : Icons.view_kanban_outlined,
            ),
            tooltip: _isKanbanView ? 'Modo lista' : 'Modo kanban',
            onPressed: () => setState(() => _isKanbanView = !_isKanbanView),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: _isKanbanView
          ? KanbanBoard(
              onMove: _moveTask,
              onTap: (task) => _goToAddTask(task: task),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const XpProgressBar(),
                const StreakBanner(),
                const MotivationalBanner(),
                const SizedBox(height: 12),
                CategoryFilterBar(
                  selected: _selectedCategory,
                  onChanged: (cat) => setState(() => _selectedCategory = cat),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: tasks.isEmpty
                      ? _EmptyState(onAdd: () => _goToAddTask())
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: tasks.length,
                          itemBuilder: (context, i) {
                            final task = tasks[i];
                            return TaskCardContainer(
                              key: ValueKey(task.id),
                              task: task,
                              onCompleted: _onTaskCompleted,
                              onTap: () => _goToAddTask(task: task),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _goToAddTask(),
        backgroundColor: cs.inverseSurface,
        foregroundColor: cs.onInverseSurface,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📋', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'Nenhuma tarefa ainda',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Adicione sua primeira quest e\ncomece a ganhar XP!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.inverseSurface,
              foregroundColor: cs.onInverseSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Criar primeira tarefa'),
          ),
        ],
      ),
    );
  }
}
