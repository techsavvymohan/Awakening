import 'package:uuid/uuid.dart';
import '../../../core/models/mission_model.dart';

class MissionGenerator {
  static const _uuid = Uuid();

  static String _difficulty(int level) {
    if (level < 5) return 'easy';
    if (level <= 10) return (level % 2 == 0) ? 'easy' : 'medium';
    return (level % 2 == 0) ? 'medium' : 'hard';
  }

  static int _xp(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return 20;
      case 'medium':
        return 35;
      case 'hard':
        return 55;
      default:
        return 20;
    }
  }

  static List<MissionModel> generateWorkoutMissions(
      int userLevel, Map<String, int> stats) {
    final d = _difficulty(userLevel);
    final today = DateTime.now();

    return [
      MissionModel(
        id: _uuid.v4(),
        title: 'Morning Pushups',
        description:
            'Complete ${10 + userLevel * 2} clean pushups. Focus on form over speed.',
        category: 'workout',
        xpReward: _xp(d),
        difficulty: d,
        statKey: 'strength',
        statGain: 1,
        date: today,
        targetValue: '${10 + userLevel * 2} reps',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Bodyweight Squats',
        description:
            'Power through ${15 + userLevel * 2} bodyweight squats. Keep your chest high.',
        category: 'workout',
        xpReward: _xp(d),
        difficulty: d,
        statKey: 'strength',
        statGain: 1,
        date: today,
        targetValue: '${15 + userLevel * 2} reps',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Plank Hold',
        description:
            'Hold the plank position for ${20 + userLevel * 5} seconds. Core of steel.',
        category: 'workout',
        xpReward: _xp(d),
        difficulty: userLevel > 10 ? 'hard' : d,
        statKey: 'endurance',
        statGain: 1,
        date: today,
        targetValue: '${20 + userLevel * 5} seconds',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Power Walk',
        description:
            'Walk at a brisk pace for ${10 + userLevel * 2} minutes. Every step counts.',
        category: 'workout',
        xpReward: _xp('easy'),
        difficulty: 'easy',
        statKey: 'endurance',
        statGain: 1,
        date: today,
        targetValue: '${10 + userLevel * 2} mins',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Stretching Ritual',
        description:
            'Spend 10 minutes on full-body stretching. Recovery is part of the grind.',
        category: 'workout',
        xpReward: _xp('easy'),
        difficulty: 'easy',
        statKey: 'agility',
        statGain: 1,
        date: today,
        targetValue: '10 mins',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Hydration Quest',
        description:
            'Drink at least 2 litres of water today. Your body is your weapon.',
        category: 'workout',
        xpReward: _xp('easy'),
        difficulty: 'easy',
        statKey: 'health',
        statGain: 1,
        date: today,
        targetValue: '2L water',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Sleep Mission',
        description:
            'Get 7 or more hours of quality sleep tonight. Rest fuels the awakening.',
        category: 'workout',
        xpReward: _xp('medium'),
        difficulty: 'medium',
        statKey: 'health',
        statGain: 2,
        date: today,
        targetValue: '7+ hours',
      ),
    ];
  }

  static List<MissionModel> generateHabitMissions(int userLevel) {
    final d = _difficulty(userLevel);
    final today = DateTime.now();

    return [
      MissionModel(
        id: _uuid.v4(),
        title: 'Morning Routine',
        description:
            'Complete your full morning routine within 1 hour of waking. Set the tone.',
        category: 'habit',
        xpReward: _xp(d),
        difficulty: d,
        statKey: 'discipline',
        statGain: 2,
        date: today,
        targetValue: 'Full routine',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'No Junk Food',
        description:
            'Avoid processed food and sugar today. Fuel your body like a champion.',
        category: 'habit',
        xpReward: _xp(d),
        difficulty: d,
        statKey: 'discipline',
        statGain: 2,
        date: today,
        targetValue: 'Full day',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Mindfulness',
        description:
            '5 minutes of focused meditation. Clear the noise — sharpen the blade.',
        category: 'habit',
        xpReward: _xp('easy'),
        difficulty: 'easy',
        statKey: 'discipline',
        statGain: 1,
        date: today,
        targetValue: '5 mins',
      ),
      MissionModel(
        id: _uuid.v4(),
        title: 'Reading',
        description:
            'Read at least 10 pages of a non-fiction or growth book. Knowledge is power.',
        category: 'habit',
        xpReward: _xp(d),
        difficulty: d,
        statKey: 'knowledge',
        statGain: 2,
        date: today,
        targetValue: '10 pages',
      ),
    ];
  }
}
