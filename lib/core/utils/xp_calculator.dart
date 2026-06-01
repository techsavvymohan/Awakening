class XpCalculator {
  /// Calculate the XP required to reach the given level from level 1.
  /// Formula: (level * level * 80) + (level * 40)
  static int xpRequiredForLevel(int level) {
    return (level * level * 80) + (level * 40);
  }

  /// Returns the XP required to go from currentLevel to currentLevel + 1
  static int xpRequiredToNextLevel(int currentLevel) {
    return xpRequiredForLevel(currentLevel + 1) - xpRequiredForLevel(currentLevel);
  }

  /// Returns the rank title for the given level
  static String rankForLevel(int level) {
    if (level >= 1 && level <= 4) return 'Novice';
    if (level >= 5 && level <= 9) return 'Awakened';
    if (level >= 10 && level <= 14) return 'Elite';
    if (level >= 15 && level <= 19) return 'Ascendant';
    if (level >= 20 && level <= 24) return 'Commander';
    if (level >= 25 && level <= 29) return 'Monarch';
    return 'Transcendent'; // 30+
  }

  /// Returns value 0.0 to 1.0 for XP bar fill
  static double xpProgressPercent(int currentXP, int level) {
    final currentLevelBaseXP = xpRequiredForLevel(level);
    final nextLevelXP = xpRequiredForLevel(level + 1);
    final xpNeededForNextLevel = nextLevelXP - currentLevelBaseXP;
    
    // XP earned within the current level
    final xpEarnedThisLevel = currentXP - currentLevelBaseXP;
    
    if (xpNeededForNextLevel <= 0) return 1.0;
    
    final progress = xpEarnedThisLevel / xpNeededForNextLevel;
    return progress.clamp(0.0, 1.0);
  }

  /// Derive level from a raw XP total (iterative approach)
  static int getLevelFromXp(int totalXp) {
    int level = 1;
    while (xpRequiredForLevel(level + 1) <= totalXp) {
      level++;
    }
    return level;
  }
}
