import 'package:flutter_test/flutter_test.dart';
import 'package:awakening/core/models/user_model.dart';
import 'package:awakening/core/services/ai_coach_service.dart';

void main() {
  group('AiCoachService', () {
    late UserModel mockUser;

    setUp(() {
      mockUser = UserModel(
        id: 'test',
        name: 'Hunter',
        level: 5,
        currentXP: 0,
        totalXP: 400,
        rank: 'Awakened',
        streakDays: 7,
        stats: {
          'strength': 20,
          'endurance': 18,
          'discipline': 25,
          'agility': 12,
          'knowledge': 14,
          'health': 16,
        },
      );
    });

    test('returns non-empty message for streak bonus context', () {
      final message = AiCoachService.getCoachAdvice(mockUser, {
        'daysSinceLastActive': 0,
        'completedTodaysMission': true,
      });
      expect(message, isNotEmpty);
    });

    test('returns weak stat message for endurance', () {
      final lowStreakUser = UserModel(
        id: 'test',
        name: 'Hunter',
        level: 2,
        streakDays: 1,
        totalQuestsCompleted: 10,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        stats: {
          'strength': 20,
          'endurance': 10,
          'discipline': 25,
          'agility': 12,
          'knowledge': 14,
          'health': 16,
        },
      );
      final message = AiCoachService.getCoachAdvice(lowStreakUser, {
        'weakestStat': 'endurance',
        'daysSinceLastActive': 0,
        'completedTodaysMission': true,
      });
      expect(
        message.contains('Endurance') ||
            message.contains('cardio') ||
            message.contains('endurance'),
        isTrue,
      );
    });

    test('returns rank up message when rank changes', () {
      final message = AiCoachService.getCoachAdvice(mockUser, {
        'rankChanged': true,
        'newRank': 'Elite',
      });
      expect(message.contains('Elite'), isTrue);
    });

    test('returns level up message when leveled up', () {
      final message = AiCoachService.getCoachAdvice(mockUser, {
        'leveledUp': true,
      });
      expect(message, isNotEmpty);
    });

    test('returns achievement message when unlocked', () {
      final message = AiCoachService.getCoachAdvice(mockUser, {
        'achievementUnlocked': 'FirstQuest',
        'daysSinceLastActive': 0,
        'completedTodaysMission': true,
      });
      expect(message, isNotEmpty);
      expect(
        message.contains('First Breath') ||
            message.contains('first quest') ||
            message.contains('first step') ||
            message.contains('journey begins'),
        isTrue,
      );
    });

    test('getDailyQuestMessage returns non-empty string', () {
      expect(AiCoachService.getDailyQuestMessage(), isNotEmpty);
    });

    test('getHiddenQuestMessage returns non-empty string', () {
      expect(AiCoachService.getHiddenQuestMessage(), isNotEmpty);
    });

    test('getWisdomMessage returns non-empty string', () {
      expect(AiCoachService.getWisdomMessage(), isNotEmpty);
    });
  });
}
