import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/user_model.dart';
import '../models/mission_model.dart';
import '../utils/xp_calculator.dart';

/// Result of adding XP — used to trigger overlays in UI.
class LevelUpResult {
  final bool didLevelUp;
  final int newLevel;
  final String newRank;
  final String previousRank;

  const LevelUpResult({
    required this.didLevelUp,
    required this.newLevel,
    required this.newRank,
    required this.previousRank,
  });
}

/// Result of completing a quest.
class QuestResult {
  final LevelUpResult levelUp;
  final String statName;
  final int statGain;
  final int xpAwarded;

  const QuestResult({
    required this.levelUp,
    required this.statName,
    required this.statGain,
    required this.xpAwarded,
  });
}

final userProvider = StateNotifierProvider<UserNotifier, UserModel>((ref) {
  return UserNotifier();
});

class UserNotifier extends StateNotifier<UserModel> {
  UserNotifier()
      : super(UserModel(
          id: const Uuid().v4(),
          name: 'Player',
        )) {
    initUser();
  }

  late Box<UserModel> _userBox;

  Future<void> initUser() async {
    _userBox = await Hive.openBox<UserModel>('userBox');
    if (_userBox.isEmpty) {
      final newUser = UserModel(
        id: const Uuid().v4(),
        name: 'Player',
        createdAt: DateTime.now(),
      );
      await _userBox.put('currentUser', newUser);
      state = newUser;
    } else {
      state = _userBox.get('currentUser')!;
    }
  }

  LevelUpResult addXP(int amount) {
    final previousRank = state.rank;
    final newTotalXP = state.totalXP + amount;
    final newCurrentXP = state.currentXP + amount;

    int newLevel = state.level;
    bool leveledUp = false;

    while (newCurrentXP >= XpCalculator.xpRequiredForLevel(newLevel + 1)) {
      newLevel++;
      leveledUp = true;
    }

    final newRank = XpCalculator.rankForLevel(newLevel);

    final updatedUser = UserModel(
      id: state.id,
      name: state.name,
      level: newLevel,
      currentXP: newCurrentXP,
      totalXP: newTotalXP,
      rank: newRank,
      streakDays: state.streakDays,
      lastActiveDate: state.lastActiveDate,
      isPremium: state.isPremium,
      stats: Map.from(state.stats),
      unlockedAchievements: List.from(state.unlockedAchievements),
      totalQuestsCompleted: state.totalQuestsCompleted,
      createdAt: state.createdAt,
    );

    _saveUser(updatedUser);
    return LevelUpResult(
      didLevelUp: leveledUp,
      newLevel: newLevel,
      newRank: newRank,
      previousRank: previousRank,
    );
  }

  void completeQuest(MissionModel mission) {
    addXP(mission.xpReward);
    final updatedStats = Map<String, int>.from(state.stats);
    updatedStats[mission.statKey] =
        (updatedStats[mission.statKey] ?? 1) + mission.statGain;

    final updatedUser = UserModel(
      id: state.id,
      name: state.name,
      level: state.level,
      currentXP: state.currentXP,
      totalXP: state.totalXP,
      rank: state.rank,
      streakDays: state.streakDays,
      lastActiveDate: state.lastActiveDate,
      isPremium: state.isPremium,
      stats: updatedStats,
      unlockedAchievements: List.from(state.unlockedAchievements),
      totalQuestsCompleted: state.totalQuestsCompleted + 1,
      createdAt: state.createdAt,
    );

    _saveUser(updatedUser);
  }

  QuestResult completeQuestWithResult(MissionModel mission) {
    final levelUpResult = addXP(mission.xpReward);

    final updatedStats = Map<String, int>.from(state.stats);
    updatedStats[mission.statKey] =
        (updatedStats[mission.statKey] ?? 1) + mission.statGain;

    final updatedUser = UserModel(
      id: state.id,
      name: state.name,
      level: state.level,
      currentXP: state.currentXP,
      totalXP: state.totalXP,
      rank: state.rank,
      streakDays: state.streakDays,
      lastActiveDate: state.lastActiveDate,
      isPremium: state.isPremium,
      stats: updatedStats,
      unlockedAchievements: List.from(state.unlockedAchievements),
      totalQuestsCompleted: state.totalQuestsCompleted + 1,
      createdAt: state.createdAt,
    );

    _saveUser(updatedUser);

    return QuestResult(
      levelUp: levelUpResult,
      statName: mission.statKey,
      statGain: mission.statGain,
      xpAwarded: mission.xpReward,
    );
  }

  void updateStreak() {
    final now = DateTime.now();
    int newStreak = state.streakDays;

    if (state.lastActiveDate != null) {
      final difference = now.difference(state.lastActiveDate!).inDays;
      if (difference == 1) {
        newStreak++;
      } else if (difference > 1) {
        newStreak = 1;
      }
    } else {
      newStreak = 1;
    }

    _saveUser(UserModel(
      id: state.id,
      name: state.name,
      level: state.level,
      currentXP: state.currentXP,
      totalXP: state.totalXP,
      rank: state.rank,
      streakDays: newStreak,
      lastActiveDate: now,
      isPremium: state.isPremium,
      stats: Map.from(state.stats),
      unlockedAchievements: List.from(state.unlockedAchievements),
      totalQuestsCompleted: state.totalQuestsCompleted,
      createdAt: state.createdAt,
    ));
  }

  void setPremium(bool value) {
    _saveUser(UserModel(
      id: state.id,
      name: state.name,
      level: state.level,
      currentXP: state.currentXP,
      totalXP: state.totalXP,
      rank: state.rank,
      streakDays: state.streakDays,
      lastActiveDate: state.lastActiveDate,
      isPremium: value,
      stats: Map.from(state.stats),
      unlockedAchievements: List.from(state.unlockedAchievements),
      totalQuestsCompleted: state.totalQuestsCompleted,
      createdAt: state.createdAt,
    ));
  }

  void setName(String name) {
    _saveUser(UserModel(
      id: state.id,
      name: name,
      level: state.level,
      currentXP: state.currentXP,
      totalXP: state.totalXP,
      rank: state.rank,
      streakDays: state.streakDays,
      lastActiveDate: state.lastActiveDate,
      isPremium: state.isPremium,
      stats: Map.from(state.stats),
      unlockedAchievements: List.from(state.unlockedAchievements),
      totalQuestsCompleted: state.totalQuestsCompleted,
      createdAt: state.createdAt,
    ));
  }

  Future<void> resetProgress() async {
    await _userBox.clear();
    final freshUser = UserModel(
      id: const Uuid().v4(),
      name: 'Player',
      createdAt: DateTime.now(),
    );
    await _userBox.put('currentUser', freshUser);
    state = freshUser;
  }

  void _saveUser(UserModel user) {
    state = user;
    if (Hive.isBoxOpen('userBox')) {
      _userBox.put('currentUser', user);
    }
  }
}
