import 'package:awakening/core/models/user_model.dart';

class CoachContext {
  final UserModel user;
  final bool isFirstMessage;
  final bool justUnlockedPremium;
  final bool rankChanged;
  final String? newRank;
  final bool leveledUp;
  final String? achievementUnlocked;
  final bool wealthSystemUnlocked;
  final int daysSinceLastActive;
  final bool completedTodaysMission;
  final bool difficultyIncreased;
  final bool difficultyDecreased;
  final String? weakestStat;
  final int? wealthXP;

  CoachContext({
    required this.user,
    this.isFirstMessage = false,
    this.justUnlockedPremium = false,
    this.rankChanged = false,
    this.newRank,
    this.leveledUp = false,
    this.achievementUnlocked,
    this.wealthSystemUnlocked = false,
    this.daysSinceLastActive = 0,
    this.completedTodaysMission = false,
    this.difficultyIncreased = false,
    this.difficultyDecreased = false,
    this.weakestStat,
    this.wealthXP,
  });

  Map<String, dynamic> toMap() => {
        'isFirstMessage': isFirstMessage,
        'justUnlockedPremium': justUnlockedPremium,
        'rankChanged': rankChanged,
        'newRank': newRank,
        'leveledUp': leveledUp,
        'achievementUnlocked': achievementUnlocked,
        'wealthSystemUnlocked': wealthSystemUnlocked,
        'daysSinceLastActive': daysSinceLastActive,
        'completedTodaysMission': completedTodaysMission,
        'difficultyIncreased': difficultyIncreased,
        'difficultyDecreased': difficultyDecreased,
        'weakestStat': weakestStat,
        'wealthXP': wealthXP,
      };
}
