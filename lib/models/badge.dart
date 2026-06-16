enum BadgeId {
  firstTask,
  tenTasks,
  fiftyTasks,
  streak3,
  streak7,
  streak30,
  levelUp5,
  hardWorker,
  allCategories,
  coinCollector,
}

class Badge {
  final BadgeId id;
  final String name;
  final String description;
  final String emoji;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Badge copyWith({bool? isUnlocked, DateTime? unlockedAt}) => Badge(
        id: id,
        name: name,
        description: description,
        emoji: emoji,
        isUnlocked: isUnlocked ?? this.isUnlocked,
        unlockedAt: unlockedAt ?? this.unlockedAt,
      );

  static List<Badge> all() => [
        const Badge(
          id: BadgeId.firstTask,
          name: 'Primeiro Passo',
          description: 'Complete sua primeira tarefa',
          emoji: '🌱',
        ),
        const Badge(
          id: BadgeId.tenTasks,
          name: 'Em Ritmo',
          description: 'Complete 10 tarefas',
          emoji: '🔥',
        ),
        const Badge(
          id: BadgeId.fiftyTasks,
          name: 'Incansável',
          description: 'Complete 50 tarefas',
          emoji: '⚡',
        ),
        const Badge(
          id: BadgeId.streak3,
          name: 'Consistente',
          description: 'Mantenha uma sequência de 3 dias',
          emoji: '📅',
        ),
        const Badge(
          id: BadgeId.streak7,
          name: 'Semana Perfeita',
          description: 'Mantenha uma sequência de 7 dias',
          emoji: '🗓️',
        ),
        const Badge(
          id: BadgeId.streak30,
          name: 'Mestre da Disciplina',
          description: 'Mantenha uma sequência de 30 dias',
          emoji: '🏆',
        ),
        const Badge(
          id: BadgeId.levelUp5,
          name: 'Veterano',
          description: 'Alcance o nível 5',
          emoji: '⭐',
        ),
        const Badge(
          id: BadgeId.hardWorker,
          name: 'Desafiador',
          description: 'Complete 5 tarefas difíceis',
          emoji: '💎',
        ),
        const Badge(
          id: BadgeId.allCategories,
          name: 'Multitalentoso',
          description: 'Complete tarefas em todas as categorias',
          emoji: '🎯',
        ),
        const Badge(
          id: BadgeId.coinCollector,
          name: 'Colecionador',
          description: 'Acumule 100 moedas no total',
          emoji: '💰',
        ),
      ];
}
