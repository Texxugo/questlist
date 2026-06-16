import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../providers/user_provider.dart';
import '../services/storage_service.dart';

class TaskProvider extends ChangeNotifier {
  final StorageService _storage;
  List<Task> _tasks = [];

  TaskProvider(this._storage);

  List<Task> get tasks => List.unmodifiable(_tasks);

  List<Task> filtered(TaskCategory? category) {
    final list = category == null
        ? _tasks
        : _tasks.where((t) => t.category == category).toList();
    return [
      ...list.where((t) => !t.isCompleted),
      ...list.where((t) => t.isCompleted),
    ];
  }

  List<Task> byStatus(KanbanStatus status) =>
      _tasks.where((t) => t.kanbanStatus == status).toList();

  Future<void> init() async {
    _tasks = await _storage.loadTasks();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> updateTask(Task updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<AwardResult?> toggleComplete(String id, UserProvider userProvider) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return null;

    final task = _tasks[idx];
    final nowCompleted = !task.isCompleted;

    _tasks[idx] = task.copyWith(
      isCompleted: nowCompleted,
      kanbanStatus: nowCompleted ? KanbanStatus.done : KanbanStatus.todo,
      clearCompletedAt: !nowCompleted,
      completedAt: nowCompleted ? DateTime.now() : null,
    );
    await _storage.saveTasks(_tasks);
    notifyListeners();

    if (nowCompleted) {
      return await userProvider.awardXp(task.difficulty, task.category);
    }
    return null;
  }

  Future<AwardResult?> moveToStatus(
    String id,
    KanbanStatus newStatus,
    UserProvider user,
  ) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return null;

    final task = _tasks[idx];
    final wasCompleted = task.isCompleted;
    final nowCompleted = newStatus == KanbanStatus.done;

    _tasks[idx] = task.copyWith(
      kanbanStatus: newStatus,
      isCompleted: nowCompleted,
      clearCompletedAt: !nowCompleted,
      completedAt: nowCompleted && !wasCompleted ? DateTime.now() : null,
    );
    await _storage.saveTasks(_tasks);
    notifyListeners();

    if (!wasCompleted && nowCompleted) {
      return await user.awardXp(task.difficulty, task.category);
    }
    return null;
  }
}
