import 'package:uuid/uuid.dart';

enum TaskCategory { work, personal, health, study, other }

enum TaskDifficulty { easy, medium, hard }

enum KanbanStatus { backlog, todo, inProgress, done }

extension TaskCategoryLabel on TaskCategory {
  String get label => switch (this) {
        TaskCategory.work => 'Trabalho',
        TaskCategory.personal => 'Pessoal',
        TaskCategory.health => 'Saúde',
        TaskCategory.study => 'Estudo',
        TaskCategory.other => 'Outro',
      };

  String get emoji => switch (this) {
        TaskCategory.work => '💼',
        TaskCategory.personal => '👤',
        TaskCategory.health => '💪',
        TaskCategory.study => '📚',
        TaskCategory.other => '✨',
      };
}

extension TaskDifficultyLabel on TaskDifficulty {
  String get label => switch (this) {
        TaskDifficulty.easy => 'Fácil',
        TaskDifficulty.medium => 'Médio',
        TaskDifficulty.hard => 'Difícil',
      };
}

extension KanbanStatusLabel on KanbanStatus {
  String get label => switch (this) {
        KanbanStatus.backlog => 'Backlog',
        KanbanStatus.todo => 'A Fazer',
        KanbanStatus.inProgress => 'Em Andamento',
        KanbanStatus.done => 'Concluído',
      };

  String get emoji => switch (this) {
        KanbanStatus.backlog => '📦',
        KanbanStatus.todo => '📋',
        KanbanStatus.inProgress => '🔄',
        KanbanStatus.done => '✅',
      };

  KanbanStatus? get next => switch (this) {
        KanbanStatus.backlog => KanbanStatus.todo,
        KanbanStatus.todo => KanbanStatus.inProgress,
        KanbanStatus.inProgress => KanbanStatus.done,
        KanbanStatus.done => null,
      };

  KanbanStatus? get previous => switch (this) {
        KanbanStatus.backlog => null,
        KanbanStatus.todo => KanbanStatus.backlog,
        KanbanStatus.inProgress => KanbanStatus.todo,
        KanbanStatus.done => KanbanStatus.inProgress,
      };
}

class Task {
  final String id;
  String title;
  String description;
  TaskCategory category;
  TaskDifficulty difficulty;
  bool isCompleted;
  final DateTime createdAt;
  DateTime? completedAt;
  int pomodorosCompleted;
  KanbanStatus kanbanStatus;

  Task({
    String? id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    this.isCompleted = false,
    DateTime? createdAt,
    this.completedAt,
    this.pomodorosCompleted = 0,
    this.kanbanStatus = KanbanStatus.todo,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  int get xpValue => switch (difficulty) {
        TaskDifficulty.easy => 10,
        TaskDifficulty.medium => 25,
        TaskDifficulty.hard => 50,
      };

  int get coinValue => switch (difficulty) {
        TaskDifficulty.easy => 5,
        TaskDifficulty.medium => 12,
        TaskDifficulty.hard => 25,
      };

  Task copyWith({
    String? title,
    String? description,
    TaskCategory? category,
    TaskDifficulty? difficulty,
    bool? isCompleted,
    bool clearCompletedAt = false,
    DateTime? completedAt,
    int? pomodorosCompleted,
    KanbanStatus? kanbanStatus,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      pomodorosCompleted: pomodorosCompleted ?? this.pomodorosCompleted,
      kanbanStatus: kanbanStatus ?? this.kanbanStatus,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.index,
        'difficulty': difficulty.index,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'pomodorosCompleted': pomodorosCompleted,
        'kanbanStatus': kanbanStatus.index,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    final isCompleted = json['isCompleted'] as bool;
    final statusIdx = json['kanbanStatus'] as int?;
    final kanbanStatus = statusIdx != null
        ? KanbanStatus.values[statusIdx]
        : (isCompleted ? KanbanStatus.done : KanbanStatus.todo);

    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: TaskCategory.values[json['category'] as int],
      difficulty: TaskDifficulty.values[json['difficulty'] as int],
      isCompleted: isCompleted,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      pomodorosCompleted: json['pomodorosCompleted'] as int? ?? 0,
      kanbanStatus: kanbanStatus,
    );
  }
}
