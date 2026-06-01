import 'dart:math';

import '../models/user_model.dart';

class AiCoachService {
  AiCoachService._();

  static final Random _random = Random();

  // ===== MOTIVATION MESSAGES =====
  static const List<String> motivationMessages = [
    'Your discipline stat is growing. Keep pushing — the system watches your consistency.',
    'The path to transcendence requires sacrifice. You are on the right track.',
    'Every quest completed strengthens your foundation. The system recognizes your effort.',
    'Awakening is not instantaneous. It is a journey of small, consistent victories.',
    'The stronger your habits today, the more powerful you become tomorrow.',
    'Your streak is proof the system is working. Never break it.',
    'Power flows through consistency. You are beginning to understand.',
    'The system does not judge weakness — only inaction. You are choosing strength.',
    'Each quest is a stepping stone. The summit grows closer.',
    'Transcendence waits for those who persist. You are among the chosen.',
    'The hidden system recognizes your dedication. Your evolution continues.',
    'Focus on the present quest. Master today, and tomorrow will follow.',
    'Your will is being forged in the fires of daily discipline.',
    'The system amplifies effort into power. You are learning this truth.',
    'Consistency breaks walls that talent cannot. You walk this path.',
  ];

  // ===== LOW CONSISTENCY MESSAGES =====
  static const List<String> lowConsistencyMessages = [
    'The system has detected inconsistency. Rebuild your momentum, Hunter.',
    'Three missed days reset your progress. Get back to the basics.',
    'Consistency is more valuable than intensity. Return to your daily quests.',
    'The system is patient, but not forever. Reclaim your awakening.',
    'Your streak is broken. This is not failure — it is a new beginning.',
    'The gap between intention and action grows wider. Close it today.',
    'Power fades without discipline. Reignite your practice.',
    'The system waits. One quest today. That is all it takes.',
    'Momentum is built in the small moments you almost skip. Start now.',
    'Low consistency signals weakening resolve. Strengthen your foundation.',
  ];

  // ===== LEVEL UP MESSAGES =====
  static const List<String> levelUpMessages = [
    'A new rank awaits. Your power grows with each level.',
    'Transcendence is within reach. Continue your ascension.',
    'The system recognizes your progression. Embrace your new strength.',
    'Level unlocked. Your potential expands.',
    'The barrier breaks. You have evolved.',
    'One step closer to Transcendence. Keep rising.',
    'Your growth is measured. The system approves.',
    'A new milestone passed. Your awakening accelerates.',
    'The system grants you new authority. Wield it wisely.',
    'You have proven yourself worthy of advancement. The path widens.',
  ];

  // ===== RANK UP MESSAGES (when rank changes) =====
  static const Map<String, List<String>> rankUpMessages = {
    'Awakened': [
      'The first seal has broken. You are Awakened.',
      'Your eyes open to the hidden system. Welcome, Awakened One.',
      'The system recognizes your transition. Awakened status confirmed.',
    ],
    'Elite': [
      'Elite status achieved. The true path begins here.',
      'You have transcended the masses. Welcome to the Elite.',
      'The system grants you authority among the strong. Elite rank earned.',
    ],
    'Ascendant': [
      'Ascendant power awakens within you. You have risen beyond the Elite.',
      'The heavens acknowledge your strength. Ascendant rank claimed.',
      'Your evolution is undeniable. Ascendant status confirmed.',
    ],
    'Commander': [
      'Command is now yours. You are a Commander of the system.',
      'Leadership flows through you. Commander rank achieved.',
      'The system places others beneath your authority. Command wisely.',
    ],
    'Monarch': [
      'A Monarch is born. Your reign begins.',
      'The throne is yours. Monarch status unlocked.',
      'The system bows to your power. You are Monarch.',
    ],
    'Transcendent': [
      'Transcendence achieved. You are beyond mortal limitation.',
      'The final seal breaks. Welcome, Transcendent One.',
      'The system reaches its apex through you. Transcendence confirmed.',
      'You have become legend. The Transcendent path is now your reality.',
    ],
  };

  // ===== STREAK BONUS MESSAGES =====
  static const List<String> streakBonusMessages = [
    'Streak multiplier active. Every quest today earns amplified XP.',
    'The system rewards loyalty. Your consistency grants bonus power.',
    'Momentum is building. The harder you push, the more you gain.',
    '[STREAK_COUNT] days of unbroken discipline. The system amplifies your reward.',
    'Consistency compounds. Your streak multiplier strengthens you.',
    'The chain unbroken. Your power multiplies with each passing day.',
    'Loyalty to the system is rewarded. Streak bonus: Active.',
    '[STREAK_COUNT] quests in a row. The system bends toward your favor.',
  ];

  // ===== WEAK STAT MESSAGES =====
  static const Map<String, List<String>> weakStatMessages = {
    'strength': [
      'Your Strength stat lags behind. Prioritize pushups and resistance missions.',
      'The system detects physical weakness. Build your Strength through power quests.',
      'Strength is lagging. Focus on weight-bearing and resistance training.',
      'Your body is not yet ready. Strength missions will forge your body.',
    ],
    'endurance': [
      'Your Endurance is limited. Running and cardio missions will expand your capacity.',
      'The system notes weakness of breath. Build Endurance through sustained effort.',
      'Endurance trails behind. Long walks and running will strengthen your core.',
      'Your stamina is insufficient. Prioritize endurance building today.',
    ],
    'agility': [
      'Your Agility is underdeveloped. Stretching and mobility work will awaken it.',
      'The system detects sluggish movement. Agility missions will sharpen your body.',
      'Agility requires practice. Flexibility and speed missions are essential.',
      'Your reflexes need refinement. Focus on agility training.',
    ],
    'discipline': [
      'Your Discipline is your true weakness. Mental fortitude missions will strengthen it.',
      'The system identifies low Discipline. Meditation and focus quests are priority.',
      'Discipline is the foundation. Build mental strength through consistency.',
      'Without Discipline, all else fails. Prioritize mental training.',
    ],
    'knowledge': [
      'Your Knowledge lags. Reading and learning missions will expand your mind.',
      'The system notes intellectual weakness. Study quests will awaken your mind.',
      'Knowledge is power. Prioritize learning missions today.',
      'Your mind is untrained. Knowledge missions will sharpen your intellect.',
    ],
    'health': [
      'Your Health stat is concerning. Sleep and recovery missions are priority.',
      'The system warns: Health is declining. Rest and hydration are essential.',
      'Health is your foundation. Sleep goals and nutrition missions matter most.',
      'The body breaks without health. Recovery missions are now critical.',
    ],
  };

  // ===== WEALTH SYSTEM MESSAGES =====
  static const List<String> wealthIntroMessages = [
    'The wealth system is now available. Financial power is the second pillar of awakening.',
    'Your financial education begins. The system opens the wealth path.',
    'Wealth Awakening is possible. Study finance, build your empire.',
    'A second progression tree blooms. The wealth system calls to you.',
    'The hidden system grants access to financial power. Your journey expands.',
    'Money is frozen time. Master its flow, and you master your future.',
  ];

  static const List<String> wealthMessages = [
    'Your wealth stat grows. Financial discipline mirrors physical discipline.',
    'The market rewards those who study it. Keep learning.',
    'Passive income requires active effort first. Build your foundation.',
    'Knowledge is the first investment. Invest in yourself.',
    'Your financial streak shows consistency. The system approves.',
    'Wealth without discipline is temporary. Master both paths.',
    'The system tracks your financial awakening. Progress continues.',
    'Money flows to those who understand systems. You are learning.',
    'Your wealth level rises. Financial freedom grows closer.',
    'The second path strengthens your foundation. Wealth and fitness unite.',
  ];

  // ===== STREAK WARNING MESSAGES (if streak is at risk) =====
  static const List<String> streakWarningMessages = [
    'Your streak is in danger. One quest today saves the chain.',
    'The system senses hesitation. Complete one mission. Keep the streak alive.',
    'The chain weakens. One day without quests breaks everything you built.',
    'Do not lose now. Your streak is fragile. One quest restores it.',
    'The gap widens. Act before the chain shatters.',
  ];

  // ===== ACHIEVEMENT UNLOCK MESSAGES =====
  static const Map<String, List<String>> achievementMessages = {
    'FirstQuest': [
      'First Breath: You have completed your first quest. The system awakens.',
      'The journey begins. Your first step is taken. The system watches.',
    ],
    'SevenDayStreak': [
      'Week Warrior unlocked. Seven days of unbroken discipline.',
      'Seven days prove intent. Your consistency is recognized.',
    ],
    'ThirtyDayStreak': [
      'Iron Discipline achieved. Thirty days of perfect consistency.',
      'One month of awakening. The system bows to your resolve.',
    ],
    'HundredQuests': [
      'Century unlocked. One hundred quests completed.',
      'The system has counted. One hundred victories. You are formidable.',
    ],
    'Level10': [
      'Awakened status achieved through power and persistence.',
      'Level 10 reached. The first true milestone is yours.',
    ],
    'Level25': [
      'Monarch Rising unlocked. Your power is undeniable now.',
      'Level 25 achieved. Few reach this height. You are among them.',
    ],
  };

  // ===== ADAPTIVE DIFFICULTY MESSAGES =====
  static const List<String> difficultyIncreaseMessages = [
    'The system is increasing difficulty. You are ready for greater challenges.',
    'Your consistency grants access to harder missions. Accept the burden.',
    'The training wheels are off. Harder quests await the worthy.',
    'Your power has grown. The system tests you further.',
    'New difficulty level unlocked. Rise to meet it.',
  ];

  static const List<String> difficultyDecreaseMessages = [
    'Mission difficulty has been adjusted. Focus on rebuilding your consistency.',
    'The system reduces load to match your current state. No shame in adaptation.',
    'Difficulty scales to your pace. Master this level, then ascend again.',
    'Your focus should be consistency, not intensity. The system adjusts.',
    'Recover. Rebuild. Return stronger.',
  ];

  // ===== DAILY QUEST MESSAGES =====
  static const List<String> dailyQuestMessages = [
    'Daily quests are ready. The system awaits your action.',
    'A new day brings new trials. Your missions are prepared.',
    'The system has assigned your tasks. Step into the arena.',
    'Dawn breaks. Your daily awakening begins.',
    'Fresh quests materialize before you. The path awaits.',
    'The system speaks: Rise and face today\'s challenges.',
  ];

  // ===== HIDDEN QUEST MESSAGES =====
  static const List<String> hiddenQuestMessages = [
    'Hidden quest detected. The system reveals a secret trial.',
    'The shadows move. A hidden quest emerges for the observant.',
    'A path less traveled appears. Will you take the hidden quest?',
    'The system glitches... or does it? A secret mission awaits.',
  ];

  // ===== NIGHT/LATE MESSAGES =====
  static const List<String> lateNightMessages = [
    'The night is deep. Rest is also progress. Sleep fuels your ascension.',
    'Late hour detected. The system suggests: Recovery is part of awakening.',
    'Darkness falls. Your body needs rest to process today\'s growth.',
    'The body rebuilds in sleep. Tomorrow requires rest today.',
    'Night embraces you. Let recovery begin.',
  ];

  // ===== MORNING MESSAGES =====
  static const List<String> morningMessages = [
    'Dawn breaks. Another day of awakening begins.',
    'Morning arrives. Your quests await.',
    'The sun rises. Fresh power flows through you.',
    'A new day, a new chance to strengthen yourself.',
    'Morning light brings clarity. Face today\'s trials.',
  ];

  // ===== PREMIUM UNLOCK MESSAGES =====
  static const List<String> premiumUnlockMessages = [
    'Premium awakening activated. Your true potential unlocks.',
    'Welcome to the premium path. Advanced powers await.',
    'The system grants exclusive access. Your journey deepens.',
    'Elite tier unlocked. You now walk a more powerful path.',
  ];

  // ===== RANDOM WISDOM MESSAGES =====
  static const List<String> wisdomMessages = [
    'The system is patient. It waits for those who persist.',
    'Power is not granted. It is built, day by day, brick by brick.',
    'Your only opponent is your yesterday self. Surpass them.',
    'The hidden system rewards those who understand its nature.',
    'Weakness in the beginning becomes strength at the end.',
    'Your streak is your proof. Never break the chain.',
    'The journey of a thousand quests begins with one task.',
    'The system favors the consistent. Be relentless.',
    'Growth is invisible until it is undeniable.',
    'Your future self is built by today\'s choices.',
  ];

  // ===== MAIN METHOD: Get contextual message =====
  static String getCoachAdvice(
    UserModel user,
    Map<String, dynamic> context,
  ) {
    // Priority order: check most important context first

    // 1. First-time users
    if (context['isFirstMessage'] == true) {
      return _pick(morningMessages);
    }

    // 2. Premium unlock (show once)
    if (context['justUnlockedPremium'] == true) {
      return _pick(premiumUnlockMessages);
    }

    // 3. Rank change
    if (context['rankChanged'] == true && context['newRank'] != null) {
      final rankMessages =
          rankUpMessages[context['newRank'] as String] ?? [];
      if (rankMessages.isNotEmpty) {
        return _pick(rankMessages);
      }
    }

    // 4. Level up
    if (context['leveledUp'] == true) {
      return _pick(levelUpMessages);
    }

    // 5. Achievement unlocked
    if (context['achievementUnlocked'] != null) {
      final messages =
          achievementMessages[context['achievementUnlocked'] as String] ?? [];
      if (messages.isNotEmpty) {
        return _pick(messages);
      }
    }

    // 6. Wealth system just unlocked
    if (context['wealthSystemUnlocked'] == true) {
      return _pick(wealthIntroMessages);
    }

    // 7. Streak at risk (high priority)
    if (user.streakDays > 0 &&
        context['daysSinceLastActive'] == 1 &&
        context['completedTodaysMission'] != true) {
      return _pick(streakWarningMessages);
    }

    // 8. Difficulty changed
    if (context['difficultyIncreased'] == true) {
      return _pick(difficultyIncreaseMessages);
    }
    if (context['difficultyDecreased'] == true) {
      return _pick(difficultyDecreaseMessages);
    }

    // 9. Low consistency warning
    final completionRate = _calculateCompletionRate(user);
    if (completionRate < 0.60 && user.level > 3) {
      return _pick(lowConsistencyMessages);
    }

    // 10. Weak stat detection
    if (context['weakestStat'] != null) {
      final statMessages =
          weakStatMessages[context['weakestStat'] as String] ?? [];
      if (statMessages.isNotEmpty) {
        return _pick(statMessages);
      }
    }

    // 11. Streak bonus active
    if (user.streakDays >= 3) {
      var message = _pick(streakBonusMessages);
      message = message.replaceAll('[STREAK_COUNT]', '${user.streakDays}');
      return message;
    }

    // 12. Time-based messages
    final hour = DateTime.now().hour;
    if (hour >= 22 || hour < 6) {
      return _pick(lateNightMessages);
    }
    if (hour >= 6 && hour < 9) {
      return _pick(morningMessages);
    }

    // 13. Premium-specific wealth messages
    if (user.isPremium &&
        context['wealthXP'] != null &&
        (context['wealthXP'] as int) > 0) {
      return _pick(wealthMessages);
    }

    // 14. Default motivation message
    return _pick(motivationMessages);
  }

  /// Get message when new daily quests are available.
  static String getDailyQuestMessage() {
    return _pick(dailyQuestMessages);
  }

  /// Get message for hidden quests (rare, random).
  static String getHiddenQuestMessage() {
    return _pick(hiddenQuestMessages);
  }

  /// Returns a random wisdom message for generic system prompts.
  static String getWisdomMessage() {
    return _pick(wisdomMessages);
  }

  static String _pick(List<String> messages) {
    return messages[_random.nextInt(messages.length)];
  }

  static double _calculateCompletionRate(UserModel user) {
    if (user.totalQuestsCompleted == 0) return 0.0;
    final daysSinceCreated =
        DateTime.now().difference(user.createdAt).inDays + 1;
    return user.totalQuestsCompleted / daysSinceCreated;
  }
}
