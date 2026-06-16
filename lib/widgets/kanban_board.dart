import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class KanbanBoard extends StatefulWidget {
  final Future<void> Function(Task, KanbanStatus) onMove;
  final ValueChanged<Task> onTap;

  const KanbanBoard({super.key, required this.onMove, required this.onTap});

  @override
  State<KanbanBoard> createState() => _KanbanBoardState();
}

class _KanbanBoardState extends State<KanbanBoard> {
  final _pageController = PageController();
  int _currentColumn = 0;

  static const _columns = KanbanStatus.values;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ColumnTabs(
          current: _currentColumn,
          onTap: (i) {
            setState(() => _currentColumn = i);
            _pageController.animateToPage(
              i,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
            );
          },
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _columns.length,
            onPageChanged: (i) => setState(() => _currentColumn = i),
            itemBuilder: (context, i) {
              final status = _columns[i];
              final tasks = context.watch<TaskProvider>().byStatus(status);
              return _KanbanColumn(
                status: status,
                tasks: tasks,
                onMove: widget.onMove,
                onTap: widget.onTap,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ColumnTabs extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;

  const _ColumnTabs({required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final columns = KanbanStatus.values;

    return Container(
      color: cs.surface,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: List.generate(columns.length, (i) {
          final col = columns[i];
          final isSelected = i == current;
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? cs.inverseSurface : cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(col.emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(
                      col.label,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? cs.onInverseSurface : cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final KanbanStatus status;
  final List<Task> tasks;
  final Future<void> Function(Task, KanbanStatus) onMove;
  final ValueChanged<Task> onTap;

  const _KanbanColumn({
    required this.status,
    required this.tasks,
    required this.onMove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              Text(status.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                status.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${tasks.length}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: tasks.isEmpty
              ? Center(
                  child: Text(
                    'Sem tarefas aqui',
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                  itemCount: tasks.length,
                  itemBuilder: (context, i) => KanbanCard(
                    task: tasks[i],
                    onMove: onMove,
                    onTap: onTap,
                  ),
                ),
        ),
      ],
    );
  }
}

class KanbanCard extends StatelessWidget {
  final Task task;
  final Future<void> Function(Task, KanbanStatus) onMove;
  final ValueChanged<Task> onTap;

  const KanbanCard({
    super.key,
    required this.task,
    required this.onMove,
    required this.onTap,
  });

  static const _categoryColors = {
    TaskCategory.work: Color(0xFFEF4444),
    TaskCategory.personal: Color(0xFF3B82F6),
    TaskCategory.health: Color(0xFF22C55E),
    TaskCategory.study: Color(0xFFF59E0B),
    TaskCategory.other: Color(0xFF8B5CF6),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final catColor = _categoryColors[task.category] ?? cs.primary;
    final canGoBack = task.kanbanStatus.previous != null;
    final canGoNext = task.kanbanStatus.next != null;

    return GestureDetector(
      onTap: () => onTap(task),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: canGoBack
                  ? IconButton(
                      icon: Icon(Icons.chevron_left, size: 18, color: cs.onSurfaceVariant),
                      onPressed: () => onMove(task, task.kanbanStatus.previous!),
                      padding: EdgeInsets.zero,
                      tooltip: task.kanbanStatus.previous!.label,
                    )
                  : null,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: catColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(task.category.emoji, style: const TextStyle(fontSize: 11)),
                        const SizedBox(width: 4),
                        Text(
                          task.category.label,
                          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task.difficulty.label,
                            style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 36,
              child: canGoNext
                  ? IconButton(
                      icon: Icon(Icons.chevron_right, size: 18, color: cs.onSurfaceVariant),
                      onPressed: () => onMove(task, task.kanbanStatus.next!),
                      padding: EdgeInsets.zero,
                      tooltip: task.kanbanStatus.next!.label,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
