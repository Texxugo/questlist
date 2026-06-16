import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/user_provider.dart';

const _categoryColors = {
  TaskCategory.work: Color(0xFFEF4444),
  TaskCategory.personal: Color(0xFF3B82F6),
  TaskCategory.health: Color(0xFF22C55E),
  TaskCategory.study: Color(0xFFF59E0B),
  TaskCategory.other: Color(0xFF8B5CF6),
};

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onToggle,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = _categoryColors[task.category]!;
    final isDone = task.isCompleted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GestureDetector(
        onLongPress: onDelete,
        child: InkWell(
          onTap: isDone ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: isDone ? cs.surfaceContainerHighest : cs.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isDone ? cs.outlineVariant : color,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isDone ? cs.onSurfaceVariant : cs.onSurface,
                            decoration: isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            task.description,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _chip(cs, task.category.label, color, isDone),
                            const SizedBox(width: 6),
                            _chip(cs, task.difficulty.label, cs.onSurface, isDone),
                            const SizedBox(width: 6),
                            if (!isDone)
                              Text(
                                '+${task.xpValue} XP',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            if (!isDone && task.pomodorosCompleted > 0) ...[
                              const SizedBox(width: 6),
                              Text(
                                '🍅×${task.pomodorosCompleted}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Checkbox(
                  value: isDone,
                  onChanged: (_) => onToggle?.call(),
                  activeColor: cs.inverseSurface,
                  checkColor: cs.onInverseSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(ColorScheme cs, String label, Color color, bool isDone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isDone
            ? cs.outlineVariant.withValues(alpha: 0.5)
            : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: isDone ? cs.onSurfaceVariant : color,
        ),
      ),
    );
  }
}

class TaskCardContainer extends StatelessWidget {
  final Task task;
  final void Function(AwardResult? result) onCompleted;
  final VoidCallback onTap;

  const TaskCardContainer({
    super.key,
    required this.task,
    required this.onCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TaskCard(
      task: task,
      onTap: onTap,
      onToggle: () async {
        final result = await context
            .read<TaskProvider>()
            .toggleComplete(task.id, context.read<UserProvider>());
        onCompleted(result);
      },
      onDelete: () {
        final taskProvider = context.read<TaskProvider>();
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tarefa "${task.title}" removida'),
            action: SnackBarAction(
              label: 'Desfazer',
              onPressed: () => taskProvider.addTask(task),
            ),
            duration: const Duration(seconds: 4),
          ),
        );
        taskProvider.deleteTask(task.id);
      },
    );
  }
}
