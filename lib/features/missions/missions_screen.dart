import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/models/mission_model.dart';
import '../../core/providers/user_provider.dart';
import 'missions_logic.dart';
import 'widgets/mission_card.dart';

final _workoutMissionsProvider =
    StateProvider<List<MissionModel>>((ref) => []);
final _habitMissionsProvider = StateProvider<List<MissionModel>>((ref) => []);

class MissionsScreen extends ConsumerStatefulWidget {
  const MissionsScreen({super.key});

  @override
  ConsumerState<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends ConsumerState<MissionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _generateMissions());
  }

  void _generateMissions() {
    final user = ref.read(userProvider);
    ref.read(_workoutMissionsProvider.notifier).state =
        MissionGenerator.generateWorkoutMissions(user.level, user.stats);
    ref.read(_habitMissionsProvider.notifier).state =
        MissionGenerator.generateHabitMissions(user.level);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MISSIONS',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                      letterSpacing: 3,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 2),
                  const Text(
                    'Complete quests to gain XP and level up your stats.',
                    style: TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 13,
                      color: kTextSecondary,
                    ),
                  ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: kBgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kCardBorder),
              ),
              child: TabBar(
                controller: _tabController,
                padding: const EdgeInsets.all(4),
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                      colors: [kNeonBlue, kNeonViolet]),
                  boxShadow: [
                    BoxShadow(
                        color: kNeonBlue.withOpacity(0.3), blurRadius: 8),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: kTextSecondary,
                labelStyle: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
                unselectedLabelStyle:
                    const TextStyle(fontFamily: 'Orbitron', fontSize: 12),
                tabs: const [
                  Tab(text: 'WORKOUT QUESTS'),
                  Tab(text: 'DAILY HABITS'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _WorkoutTab(onRefresh: _generateMissions),
                  _HabitTab(onRefresh: _generateMissions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Workout Tab
// ─────────────────────────────────────────────────────────────────────────────
class _WorkoutTab extends ConsumerWidget {
  final VoidCallback onRefresh;
  const _WorkoutTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missions = ref.watch(_workoutMissionsProvider);

    if (missions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: kNeonBlue),
      );
    }

    final allDone = missions.every((m) => m.isCompleted);
    if (allDone) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('⚡', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text(
              'All missions complete!',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 16,
                color: kSuccessGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1, 1),
                duration: 500.ms,
                curve: Curves.easeOutBack),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: missions.length,
      itemBuilder: (context, index) {
        return MissionCard(
          key: ValueKey(missions[index].id),
          mission: missions[index],
          onCompleted: () {
            final updated = List<MissionModel>.from(missions);
            final m = updated[index];
            updated[index] = MissionModel(
              id: m.id,
              title: m.title,
              description: m.description,
              category: m.category,
              xpReward: m.xpReward,
              isCompleted: true,
              difficulty: m.difficulty,
              statKey: m.statKey,
              statGain: m.statGain,
              date: m.date,
              isPremium: m.isPremium,
              targetValue: m.targetValue,
            );
            ref.read(_workoutMissionsProvider.notifier).state = updated;
          },
        ).animate().fadeIn(
              duration: 350.ms,
              delay: Duration(milliseconds: index * 80),
            );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Habit Tab
// ─────────────────────────────────────────────────────────────────────────────
class _HabitTab extends ConsumerWidget {
  final VoidCallback onRefresh;
  const _HabitTab({required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missions = ref.watch(_habitMissionsProvider);

    if (missions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: kNeonViolet),
      );
    }

    final allDone = missions.every((m) => m.isCompleted);
    if (allDone) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('🧠', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text(
              'All missions complete!',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 16,
                color: kSuccessGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1, 1),
                duration: 500.ms,
                curve: Curves.easeOutBack),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: missions.length,
      itemBuilder: (context, index) {
        return MissionCard(
          key: ValueKey(missions[index].id),
          mission: missions[index],
          onCompleted: () {
            final updated = List<MissionModel>.from(missions);
            final m = updated[index];
            updated[index] = MissionModel(
              id: m.id,
              title: m.title,
              description: m.description,
              category: m.category,
              xpReward: m.xpReward,
              isCompleted: true,
              difficulty: m.difficulty,
              statKey: m.statKey,
              statGain: m.statGain,
              date: m.date,
              isPremium: m.isPremium,
              targetValue: m.targetValue,
            );
            ref.read(_habitMissionsProvider.notifier).state = updated;
          },
        ).animate().fadeIn(
              duration: 350.ms,
              delay: Duration(milliseconds: index * 80),
            );
      },
    );
  }
}
