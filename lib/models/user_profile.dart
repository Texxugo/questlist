import 'badge.dart';
import 'task.dart';

class UserProfile {
  int totalXp;
  int currentCoins;
  int lifetimeCoins;
  int currentStreak;
  DateTime? lastCompletionDate;
  List<BadgeId> unlockedBadges;
  int totalTasksCompleted;
  int hardTasksCompleted;
  Set<TaskCategory> categoriesCompleted;
  List<String> purchasedRewardIds;
  String? activeThemeKey;
  bool isDarkMode;
  int totalPomodorosCompleted;

  UserProfile({
    this.totalXp = 0,
    this.currentCoins = 0,
    this.lifetimeCoins = 0,
    this.currentStreak = 0,
    this.lastCompletionDate,
    List<BadgeId>? unlockedBadges,
    this.totalTasksCompleted = 0,
    this.hardTasksCompleted = 0,
    Set<TaskCategory>? categoriesCompleted,
    List<String>? purchasedRewardIds,
    this.activeThemeKey,
    this.isDarkMode = false,
    this.totalPomodorosCompleted = 0,
  })  : unlockedBadges = unlockedBadges ?? [],
        categoriesCompleted = categoriesCompleted ?? {},
        purchasedRewardIds = purchasedRewardIds ?? [];

  // floor(level N) = 50 * N * (N-1)
  static int xpFloorForLevel(int level) => 50 * level * (level - 1);

  static int levelFromXp(int xp) {
    int level = 1;
    while (xpFloorForLevel(level + 1) <= xp) {
      level++;
    }
    return level;
  }

  int get level => levelFromXp(totalXp);
  int get xpForCurrentLevel => xpFloorForLevel(level);
  int get xpForNextLevel => xpFloorForLevel(level + 1);
  int get xpProgress => totalXp - xpForCurrentLevel;
  int get xpNeeded => xpForNextLevel - xpForCurrentLevel;
  double get levelProgress => xpNeeded > 0 ? xpProgress / xpNeeded : 1.0;

  Map<String, dynamic> toJson() => {
        'totalXp': totalXp,
        'currentCoins': currentCoins,
        'lifetimeCoins': lifetimeCoins,
        'currentStreak': currentStreak,
        'lastCompletionDate': lastCompletionDate?.toIso8601String(),
        'unlockedBadges': unlockedBadges.map((b) => b.index).toList(),
        'totalTasksCompleted': totalTasksCompleted,
        'hardTasksCompleted': hardTasksCompleted,
        'categoriesCompleted':
            categoriesCompleted.map((c) => c.index).toList(),
        'purchasedRewardIds': purchasedRewardIds,
        'activeThemeKey': activeThemeKey,
        'isDarkMode': isDarkMode,
        'totalPomodorosCompleted': totalPomodorosCompleted,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        totalXp: json['totalXp'] as int? ?? 0,
        currentCoins: json['currentCoins'] as int? ?? 0,
        lifetimeCoins: json['lifetimeCoins'] as int? ?? 0,
        currentStreak: json['currentStreak'] as int? ?? 0,
        lastCompletionDate: json['lastCompletionDate'] != null
            ? DateTime.parse(json['lastCompletionDate'] as String)
            : null,
        unlockedBadges: (json['unlockedBadges'] as List<dynamic>?)
                ?.map((e) => BadgeId.values[e as int])
                .toList() ??
            [],
        totalTasksCompleted: json['totalTasksCompleted'] as int? ?? 0,
        hardTasksCompleted: json['hardTasksCompleted'] as int? ?? 0,
        categoriesCompleted: (json['categoriesCompleted'] as List<dynamic>?)
                ?.map((e) => TaskCategory.values[e as int])
                .toSet() ??
            {},
        purchasedRewardIds:
            (json['purchasedRewardIds'] as List<dynamic>?)?.cast<String>() ??
                [],
        activeThemeKey: json['activeThemeKey'] as String?,
        isDarkMode: json['isDarkMode'] as bool? ?? false,
        totalPomodorosCompleted: json['totalPomodorosCompleted'] as int? ?? 0,
      );
}
