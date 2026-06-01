import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/mission_model.dart';

final missionsProvider = StateNotifierProvider<MissionsNotifier, List<MissionModel>>((ref) {
  return MissionsNotifier();
});

class MissionsNotifier extends StateNotifier<List<MissionModel>> {
  MissionsNotifier() : super([]);

  void loadTodaysMissions(bool isPremium) {
    final List<MissionModel> dailyMissions = [];
    
    dailyMissions.addAll(getDailyWorkoutMissions());
    
    if (isPremium) {
      dailyMissions.addAll(getDailyWealthMissions());
    }

    state = dailyMissions;
  }

  void completeMission(String id) {
    state = [
      for (final mission in state)
        if (mission.id == id)
          MissionModel(
            id: mission.id,
            title: mission.title,
            description: mission.description,
            category: mission.category,
            xpReward: mission.xpReward,
            isCompleted: true,
            difficulty: mission.difficulty,
            statKey: mission.statKey,
            statGain: mission.statGain,
            date: mission.date,
            isPremium: mission.isPremium,
            targetValue: mission.targetValue,
          )
        else
          mission,
    ];
  }

  List<MissionModel> getDailyWorkoutMissions() {
    // Generate 5-7 workout missions
    return [
      MissionModel(
        id: const Uuid().v4(),
        title: 'Morning Run',
        description: 'Start your day with a solid run.',
        category: 'workout',
        xpReward: 150,
        difficulty: 'medium',
        statKey: 'endurance',
        statGain: 2,
        date: DateTime.now(),
        targetValue: '3 km',
      ),
      MissionModel(
        id: const Uuid().v4(),
        title: 'Pushup Challenge',
        description: 'Complete sets of pushups.',
        category: 'workout',
        xpReward: 100,
        difficulty: 'easy',
        statKey: 'strength',
        statGain: 1,
        date: DateTime.now(),
        targetValue: '50 reps',
      ),
      MissionModel(
        id: const Uuid().v4(),
        title: 'Core Workout',
        description: '10 minutes of intense core training.',
        category: 'workout',
        xpReward: 120,
        difficulty: 'medium',
        statKey: 'endurance',
        statGain: 1,
        date: DateTime.now(),
        targetValue: '10 mins',
      ),
      MissionModel(
        id: const Uuid().v4(),
        title: 'Flexibility Routine',
        description: 'Stretching and mobility.',
        category: 'workout',
        xpReward: 80,
        difficulty: 'easy',
        statKey: 'agility',
        statGain: 1,
        date: DateTime.now(),
        targetValue: '15 mins',
      ),
      MissionModel(
        id: const Uuid().v4(),
        title: 'Pull-up Mastery',
        description: 'Perform strict pull-ups.',
        category: 'workout',
        xpReward: 200,
        difficulty: 'hard',
        statKey: 'strength',
        statGain: 3,
        date: DateTime.now(),
        targetValue: '20 reps',
      ),
    ];
  }

  List<MissionModel> getDailyWealthMissions() {
    // Generate 3-5 wealth missions (premium only)
    return [
      MissionModel(
        id: const Uuid().v4(),
        title: 'Expense Tracking',
        description: 'Log all expenses for the day.',
        category: 'wealth',
        xpReward: 100,
        difficulty: 'easy',
        statKey: 'wealth',
        statGain: 1,
        date: DateTime.now(),
        isPremium: true,
      ),
      MissionModel(
        id: const Uuid().v4(),
        title: 'Read Financial News',
        description: 'Read 2 articles about investing or finance.',
        category: 'wealth',
        xpReward: 120,
        difficulty: 'medium',
        statKey: 'knowledge',
        statGain: 2,
        date: DateTime.now(),
        isPremium: true,
        targetValue: '2 articles',
      ),
      MissionModel(
        id: const Uuid().v4(),
        title: 'Side Hustle Hour',
        description: 'Dedicate 1 hour to your side hustle.',
        category: 'wealth',
        xpReward: 250,
        difficulty: 'hard',
        statKey: 'wealth',
        statGain: 3,
        date: DateTime.now(),
        isPremium: true,
        targetValue: '1 hour',
      ),
    ];
  }
}
