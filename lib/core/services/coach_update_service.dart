import '../models/coach_context_model.dart';
import '../models/user_model.dart';
import '../utils/xp_calculator.dart';

class CoachUpdateService {
  CoachUpdateService._();

  /// Call this after user levels up.
  static CoachContext createLevelUpContext(
    UserModel user,
    int previousLevel,
    int newLevel,
  ) {
    final rankChanged = _rankChanged(previousLevel, newLevel);
    return CoachContext(
      user: user,
      leveledUp: true,
      rankChanged: rankChanged,
      newRank: rankChanged ? XpCalculator.rankForLevel(newLevel) : null,
      daysSinceLastActive: _daysSinceLastActive(user),
      completedTodaysMission: _completedToday(user),
      weakestStat: _findWeakestStat(user),
    );
  }

  /// Call this after quest completion.
  static CoachContext createQuestCompleteContext(
    UserModel user, {
    String? achievementId,
  }) {
    return CoachContext(
      user: user,
      achievementUnlocked: achievementId,
      daysSinceLastActive: _daysSinceLastActive(user),
      completedTodaysMission: true,
      weakestStat: _findWeakestStat(user),
    );
  }

  /// Call when premium is unlocked.
  static CoachContext createPremiumUnlockContext(UserModel user) {
    return CoachContext(
      user: user,
      justUnlockedPremium: true,
      wealthSystemUnlocked: true,
      daysSinceLastActive: _daysSinceLastActive(user),
      completedTodaysMission: _completedToday(user),
      weakestStat: _findWeakestStat(user),
    );
  }

  /// Call when difficulty adapts.
  static CoachContext createDifficultyContext(
    UserModel user,
    bool increased,
  ) {
    return CoachContext(
      user: user,
      difficultyIncreased: increased,
      difficultyDecreased: !increased,
      daysSinceLastActive: _daysSinceLastActive(user),
      completedTodaysMission: _completedToday(user),
      weakestStat: _findWeakestStat(user),
    );
  }

  /// Default context for dashboard display.
  static CoachContext createDefaultContext(UserModel user) {
    return CoachContext(
      user: user,
      isFirstMessage:
          user.totalQuestsCompleted == 0 && user.level <= 1,
      daysSinceLastActive: _daysSinceLastActive(user),
      completedTodaysMission: _completedToday(user),
      weakestStat: _findWeakestStat(user),
      wealthXP: user.isPremium ? user.stats['wealth'] : null,
    );
  }

  static bool _rankChanged(int oldLevel, int newLevel) {
    final oldRank = XpCalculator.rankForLevel(oldLevel);
    final newRank = XpCalculator.rankForLevel(newLevel);
    return oldRank != newRank;
  }

  static int _daysSinceLastActive(UserModel user) {
    if (user.lastActiveDate == null) return 100;
    return DateTime.now().difference(user.lastActiveDate!).inDays;
  }

  static bool _completedToday(UserModel user) {
    if (user.lastActiveDate == null) return false;
    final today = DateTime.now();
    final lastActive = user.lastActiveDate!;
    return lastActive.year == today.year &&
        lastActive.month == today.month &&
        lastActive.day == today.day;
  }

  static String? _findWeakestStat(UserModel user) {
    if (user.stats.isEmpty) return null;

    final physicalStats = Map<String, int>.from(user.stats)
      ..remove('wealth');

    if (physicalStats.isEmpty) return null;

    final entry = physicalStats.entries.reduce(
      (a, b) => a.value < b.value ? a : b,
    );
    return entry.value < 15 ? entry.key : null;
  }
}
