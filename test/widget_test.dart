import 'package:flutter_test/flutter_test.dart';
import 'package:awakening/core/services/ai_coach_service.dart';

void main() {
  test('Awakening app services smoke test', () {
    expect(AiCoachService.getDailyQuestMessage(), isNotEmpty);
    expect(AiCoachService.getWisdomMessage(), isNotEmpty);
  });
}
