import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers/user_provider.dart';
import '../../core/providers/missions_provider.dart';
import '../../core/utils/xp_calculator.dart';
import '../../core/models/mission_model.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/streak_ring.dart';
import 'widgets/ai_coach_widget.dart';
import '../missions/widgets/mission_card.dart';
import '../../core/providers/coach_provider.dart';
import '../../core/services/coach_update_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isPremium = ref.read(userProvider).isPremium;
      ref.read(missionsProvider.notifier).loadTodaysMissions(isPremium);
      ref.read(dailyQuestAnnouncementProvider);
    });
  }

  Future<void> _onRefresh() async {
    ref.invalidate(missionsProvider);
    final isPremium = ref.read(userProvider).isPremium;
    ref.read(missionsProvider.notifier).loadTodaysMissions(isPremium);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'GOOD MORNING';
    if (hour < 17) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final missions = ref.watch(missionsProvider);
    final completedCount = missions.where((m) => m.isCompleted).length;

    return Scaffold(
      backgroundColor: kBgPrimary,
      body: SafeArea(
        child: RefreshIndicator(
          color: kNeonBlue,
          backgroundColor: kBgCard,
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                Text(
                  _greeting(),
                  style: const TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 11,
                    color: kTextSecondary,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                _buildStatusHeader(user),
                const SizedBox(height: 8),
                _buildXpProgress(user),
                const SizedBox(height: AppSpacing.lg),
                if (user.streakDays >= 3) ...[
                  _buildConsistencyBanner(),
                  const SizedBox(height: AppSpacing.lg),
                ],
                _buildStatsRow(user.stats),
                const SizedBox(height: AppSpacing.lg),
                _buildDailyMissions(missions, completedCount),
                const AiCoachWidget(),
                const SizedBox(height: AppSpacing.lg),
                if (!user.isPremium) _buildPremiumUpsell(),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader(user) {
    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [kNeonBlue, kNeonViolet]),
          ),
          padding: const EdgeInsets.all(2),
          child: Container(
            decoration: const BoxDecoration(
              color: kBgCard,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: kTextPrimary, size: 32),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 16,
                  color: kTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [kNeonViolet, kNeonPurple]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  user.rank,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        // StreakRing (enhancement 12)
        StreakRing(streakDays: user.streakDays),
        if (user.isPremium) ...[
          const SizedBox(width: 8),
          const Icon(Icons.workspace_premium, color: kGoldAccent, size: 20),
        ],
      ],
    );
  }

  Widget _buildXpProgress(user) {
    final xpPercent =
        XpCalculator.xpProgressPercent(user.currentXP, user.level);
    final nextLevelXP = XpCalculator.xpRequiredForLevel(user.level + 1);

    // Wrapped in GlassCard (enhancement 2)
    return GlassCard(
      glowColor: kNeonBlue,
      child: Column(
        children: [
          Text(
            'LEVEL ${user.level}',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 28,
              color: kNeonBlue,
              fontWeight: FontWeight.bold,
            ),
          ).animate().shimmer(
                duration: 3000.ms,
                color: kNeonBlue.withOpacity(0.8),
              ),
          const SizedBox(height: AppSpacing.md),
          LinearPercentIndicator(
            lineHeight: 8.0,
            percent: xpPercent,
            animation: true,
            animationDuration: 1500,
            barRadius: const Radius.circular(4),
            backgroundColor: kCardBorder,
            linearGradient:
                const LinearGradient(colors: [kNeonBlue, kNeonViolet]),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${user.currentXP} / $nextLevelXP XP',
                style: const TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 12,
                  color: kTextSecondary,
                ),
              ),
              Text(
                '${(xpPercent * 100).toInt()}%',
                style: const TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 12,
                  color: kNeonBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(Map<String, int> stats) {
    final statList = [
      {'name': 'Strength', 'icon': '💪', 'key': 'strength'},
      {'name': 'Endurance', 'icon': '🏃', 'key': 'endurance'},
      {'name': 'Agility', 'icon': '⚡', 'key': 'agility'},
      {'name': 'Discipline', 'icon': '🧠', 'key': 'discipline'},
      {'name': 'Health', 'icon': '❤️', 'key': 'health'},
      {'name': 'Wealth', 'icon': '💰', 'key': 'wealth'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: statList.asMap().entries.map((entry) {
          final i = entry.key;
          final s = entry.value;
          final val = stats[s['key']] ?? 1;
          return Container(
            width: 80,
            height: 80,
            margin: const EdgeInsets.only(right: AppSpacing.sm),
            decoration: BoxDecoration(
              color: kBgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kCardBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(s['icon'] as String,
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  s['name'] as String,
                  style: const TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 10,
                    color: kTextSecondary,
                  ),
                ),
                Text(
                  '$val',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 18,
                    color: kTextPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(
                  duration: 350.ms,
                  delay: Duration(milliseconds: 100 + i * 60))
              .slideY(begin: 0.1, end: 0);
        }).toList(),
      ),
    );
  }

  Widget _buildConsistencyBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          vertical: 12, horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          colors: [
            kNeonViolet.withOpacity(0.2),
            kNeonBlue.withOpacity(0.2),
          ],
        ),
        border: Border.all(color: kNeonViolet.withOpacity(0.5)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '🔥 STREAK BONUS ACTIVE — +10% XP',
            style: TextStyle(
              color: kTextPrimary,
              fontFamily: 'Orbitron',
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.02, 1.02),
          duration: 2000.ms,
        );
  }

  Widget _buildDailyMissions(List<MissionModel> missions, int completedCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  'DAILY MISSIONS',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 13,
                    color: kNeonBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                // Mission chip (enhancement 5e)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: kNeonBlue.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: kNeonBlue.withOpacity(0.4)),
                  ),
                  child: Text(
                    '$completedCount/${missions.isEmpty ? 0 : missions.length > 3 ? 3 : missions.length}',
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 9,
                      color: kNeonBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () => context.go('/home/missions'),
              child: const Text('View All',
                  style: TextStyle(
                      color: kTextSecondary, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (missions.isEmpty)
          const Text('No missions available.',
              style: TextStyle(color: kTextSecondary))
        else
          ...missions.take(3).map((mission) => MissionCard(mission: mission)),
      ],
    );
  }

  Widget _buildPremiumUpsell() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ref.read(userProvider.notifier).setPremium(true);
        ref.read(missionsProvider.notifier).loadTodaysMissions(true);
        final user = ref.read(userProvider);
        ref.read(coachMessageProvider.notifier).updateWithContext(
              CoachUpdateService.createPremiumUnlockContext(user),
            );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [kNeonBlue, kNeonViolet],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(17),
        ),
        padding: const EdgeInsets.all(1),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: kBgCard,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: kNeonViolet.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock, color: kNeonViolet, size: 16)
                    .animate(
                        onPlay: (controller) =>
                            controller.repeat(reverse: true))
                    .shimmer(
                        duration: 1500.ms,
                        color: kNeonBlue),
                const SizedBox(width: 8),
                const Text(
                  'UNLOCK THE WEALTH SYSTEM',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 14,
                    color: kTextPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Premium members access the wealth creation path.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Rajdhani',
                fontSize: 13,
                color: kTextSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [kNeonBlue, kNeonViolet]),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text(
                'AWAKEN PREMIUM',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
