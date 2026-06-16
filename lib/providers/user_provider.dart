import 'package:flutter/foundation.dart';
import '../models/badge.dart';
import '../models/task.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';

class AwardResult {
  final bool leveledUp;
  final int previousLevel;
  final int newLevel;
  final List<Badge> newBadges;

  const AwardResult({
    required this.leveledUp,
    required this.previousLevel,
    required this.newLevel,
    required this.newBadges,
  });
}

class UserProvider extends ChangeNotifier {
  final StorageService _storage;
  UserProfile _profile = UserProfile();

  UserProvider(this._storage);

  UserProfile get profile => _profile;

  Future<void> init() async {
    _profile = await _storage.loadProfile();
    _checkStreakLapse();
    notifyListeners();
  }

  void _checkStreakLapse() {
    final last = _profile.lastCompletionDate;
    if (last == null) return;
    final today = _today();
    final diff = today.difference(last).inDays;
    if (diff > 1) {
      _profile.currentStreak = 0;
    }
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  Future<AwardResult> awardXp(TaskDifficulty difficulty, TaskCategory category) async {
    final previousLevel = _profile.level;

    _profile.totalXp += _xpFor(difficulty);
    _profile.currentCoins += _coinsFor(difficulty);
    _profile.lifetimeCoins += _coinsFor(difficulty);
    _profile.totalTasksCompleted++;
    if (difficulty == TaskDifficulty.hard) _profile.hardTasksCompleted++;
    _profile.categoriesCompleted.add(category);

    _updateStreak();

    final newLevel = _profile.level;
    final leveledUp = newLevel > previousLevel;
    final newBadges = _checkBadges();

    await _storage.saveProfile(_profile);
    notifyListeners();

    return AwardResult(
      leveledUp: leveledUp,
      previousLevel: previousLevel,
      newLevel: newLevel,
      newBadges: newBadges,
    );
  }

  Future<bool> spendCoins(int amount) async {
    if (_profile.currentCoins < amount) return false;
    _profile.currentCoins -= amount;
    await _storage.saveProfile(_profile);
    notifyListeners();
    return true;
  }

  Future<void> toggleDarkMode() async {
    _profile.isDarkMode = !_profile.isDarkMode;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> awardPomodoro() async {
    _profile.totalXp += 15;
    _profile.currentCoins += 7;
    _profile.lifetimeCoins += 7;
    _profile.totalPomodorosCompleted++;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> purchaseReward(String rewardId, int cost, {String? themeKey}) async {
    final success = await spendCoins(cost);
    if (!success) return;
    _profile.purchasedRewardIds.add(rewardId);
    if (themeKey != null) _profile.activeThemeKey = themeKey;
    await _storage.saveProfile(_profile);
    notifyListeners();
  }

  void _updateStreak() {
    final today = _today();
    final last = _profile.lastCompletionDate;

    if (last == null) {
      _profile.currentStreak = 1;
    } else if (last == today) {
      // already counted today
    } else if (today.difference(last).inDays == 1) {
      _profile.currentStreak++;
    } else {
      _profile.currentStreak = 1;
    }
    _profile.lastCompletionDate = today;
  }

  List<Badge> _checkBadges() {
    final all = Badge.all();
    final newlyUnlocked = <Badge>[];

    for (final badge in all) {
      if (_profile.unlockedBadges.contains(badge.id)) continue;
      if (_conditionMet(badge.id)) {
        _profile.unlockedBadges.add(badge.id);
        newlyUnlocked.add(badge.copyWith(
          isUnlocked: true,
          unlockedAt: DateTime.now(),
        ));
      }
    }
    return newlyUnlocked;
  }

  bool _conditionMet(BadgeId id) => switch (id) {
        BadgeId.firstTask => _profile.totalTasksCompleted >= 1,
        BadgeId.tenTasks => _profile.totalTasksCompleted >= 10,
        BadgeId.fiftyTasks => _profile.totalTasksCompleted >= 50,
        BadgeId.streak3 => _profile.currentStreak >= 3,
        BadgeId.streak7 => _profile.currentStreak >= 7,
        BadgeId.streak30 => _profile.currentStreak >= 30,
        BadgeId.levelUp5 => _profile.level >= 5,
        BadgeId.hardWorker => _profile.hardTasksCompleted >= 5,
        BadgeId.allCategories => _profile.categoriesCompleted.length >= 5,
        BadgeId.coinCollector => _profile.lifetimeCoins >= 100,
      };

  int _xpFor(TaskDifficulty d) => switch (d) {
        TaskDifficulty.easy => 10,
        TaskDifficulty.medium => 25,
        TaskDifficulty.hard => 50,
      };

  int _coinsFor(TaskDifficulty d) => switch (d) {
        TaskDifficulty.easy => 5,
        TaskDifficulty.medium => 12,
        TaskDifficulty.hard => 25,
      };
}
