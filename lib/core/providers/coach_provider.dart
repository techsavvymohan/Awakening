import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/coach_context_model.dart';
import '../models/user_model.dart';
import '../services/ai_coach_service.dart';
import '../services/coach_update_service.dart';
import 'user_provider.dart';

/// Holds the current coach message and refreshes on user or event changes.
class CoachNotifier extends StateNotifier<String> {
  CoachNotifier(this._ref) : super('') {
    _refreshDefault();
    _ref.listen<UserModel>(userProvider, (previous, next) {
      if (previous == null || _shouldRefreshOnUserChange(previous, next)) {
        _refreshDefault();
      }
    });
  }

  final Ref _ref;

  void updateWithContext(CoachContext context) {
    state = AiCoachService.getCoachAdvice(context.user, context.toMap());
  }

  void refresh() {
    _refreshDefault();
  }

  void _refreshDefault() {
    final user = _ref.read(userProvider);
    final context = CoachUpdateService.createDefaultContext(user);
    state = AiCoachService.getCoachAdvice(user, context.toMap());
  }

  bool _shouldRefreshOnUserChange(UserModel previous, UserModel next) {
    return previous.level != next.level ||
        previous.rank != next.rank ||
        previous.streakDays != next.streakDays ||
        previous.isPremium != next.isPremium ||
        previous.lastActiveDate != next.lastActiveDate ||
        previous.totalQuestsCompleted != next.totalQuestsCompleted;
  }
}

final coachMessageProvider =
    StateNotifierProvider<CoachNotifier, String>((ref) {
  return CoachNotifier(ref);
});

final dailyQuestAnnouncementProvider = Provider<String>((ref) {
  ref.keepAlive();
  return AiCoachService.getDailyQuestMessage();
});

final hiddenQuestMessageProvider = Provider<String>((ref) {
  ref.keepAlive();
  return AiCoachService.getHiddenQuestMessage();
});
