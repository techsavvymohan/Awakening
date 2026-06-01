import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers/user_provider.dart';
import '../../core/providers/coach_provider.dart';
import '../../core/services/coach_update_service.dart';
import '../../core/providers/missions_provider.dart';
import '../../core/utils/xp_calculator.dart';

// Tracks whether the unlock animation has been played this session
final _wealthUnlockSeenProvider = StateProvider<bool>((ref) => false);

class WealthScreen extends ConsumerStatefulWidget {
  const WealthScreen({super.key});

  @override
  ConsumerState<WealthScreen> createState() => _WealthScreenState();
}

class _WealthScreenState extends ConsumerState<WealthScreen> {
  @override
  void initState() {
    super.initState();
    _checkUnlockSeen();
  }

  Future<void> _checkUnlockSeen() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('wealth_unlock_seen') ?? false;
    if (mounted && !seen) {
      // Will show the animation; mark seen after first visit
      await prefs.setBool('wealth_unlock_seen', true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    if (!user.isPremium) {
      return const _LockedState();
    }

    return const _UnlockedState();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LOCKED STATE
// ─────────────────────────────────────────────────────────────────────────────
class _LockedState extends ConsumerWidget {
  const _LockedState();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: kBgPrimary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred wealth content behind
          Opacity(
            opacity: 0.15,
            child: _buildBlurredPreview(),
          ),

          // Dark overlay
          Container(
            color: kBgPrimary.withOpacity(0.75),
          ),

          // Lock overlay
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Glowing lock icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kNeonViolet.withOpacity(0.1),
                    boxShadow: [
                      BoxShadow(
                        color: kNeonViolet.withOpacity(0.5),
                        blurRadius: 32,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.lock, color: kNeonViolet, size: 36),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(begin: const Offset(1, 1), end: const Offset(1.08, 1.08), duration: 2000.ms),

                const SizedBox(height: AppSpacing.lg),

                const Text(
                  'WEALTH SYSTEM LOCKED',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 18,
                    color: kTextPrimary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(duration: 600.ms),

                const SizedBox(height: AppSpacing.sm),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Text(
                    'Unlock the second path of awakening',
                    style: TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 14,
                      color: kTextSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ).animate().fadeIn(duration: 600.ms, delay: 200.ms),

                const SizedBox(height: AppSpacing.xl),

                GestureDetector(
                  onTap: () {
                    ref.read(userProvider.notifier).setPremium(true);
                    ref.read(missionsProvider.notifier).loadTodaysMissions(true);
                    ref.read(_wealthUnlockSeenProvider.notifier).state = false;
                    final user = ref.read(userProvider);
                    ref.read(coachMessageProvider.notifier).updateWithContext(
                          CoachUpdateService.createPremiumUnlockContext(user),
                        );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [kNeonBlue, kNeonViolet]),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: kNeonViolet.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Text(
                      'UNLOCK PREMIUM',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ).animate().scale(
                        delay: 400.ms,
                        duration: 400.ms,
                        curve: Curves.easeOutBack,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlurredPreview() {
    return Scaffold(
      backgroundColor: kBgPrimary,
      body: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Text(
              'WEALTH AWAKENING',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 20,
                color: kGoldAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: kBgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kCardBorder),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...List.generate(4, (i) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              height: 72,
              decoration: BoxDecoration(
                color: kBgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kCardBorder),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// UNLOCKED STATE
// ─────────────────────────────────────────────────────────────────────────────
class _UnlockedState extends ConsumerStatefulWidget {
  const _UnlockedState();

  @override
  ConsumerState<_UnlockedState> createState() => _UnlockedStateState();
}

class _UnlockedStateState extends ConsumerState<_UnlockedState>
    with SingleTickerProviderStateMixin {
  bool _showUnlockAnim = false;
  late AnimationController _splitController;
  late Animation<double> _leftSlide;
  late Animation<double> _rightSlide;

  @override
  void initState() {
    super.initState();
    _splitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _leftSlide = Tween(begin: 0.0, end: -1.0).animate(
        CurvedAnimation(parent: _splitController, curve: Curves.easeInOut));
    _rightSlide = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _splitController, curve: Curves.easeInOut));

    _checkFirstVisit();
  }

  Future<void> _checkFirstVisit() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('wealth_unlock_seen') ?? false;
    if (!seen && mounted) {
      setState(() => _showUnlockAnim = true);
      await prefs.setBool('wealth_unlock_seen', true);
      // Play split animation after brief delay
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      await _splitController.forward();
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      setState(() {
        _showUnlockAnim = false;
      });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _splitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final wealthStat = user.stats['wealth'] ?? 1;
    final disciplineStat = user.stats['discipline'] ?? 1;
    final knowledgeStat = user.stats['knowledge'] ?? 1;
    final wealthLevel = XpCalculator.getLevelFromXp(wealthStat * 50);
    final wealthProgress = (wealthStat % 10) / 10.0;

    return Scaffold(
      backgroundColor: kBgPrimary,
      body: Stack(
        children: [
          // ── Main Content ──
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildWealthXPBar(wealthLevel, wealthStat, wealthProgress),
                  const SizedBox(height: AppSpacing.lg),
                  _buildWealthMissions(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildWealthStats(
                    discipline: disciplineStat,
                    knowledge: knowledgeStat,
                    wealth: wealthStat,
                    streak: user.streakDays,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),

          // ── Unlock Animation ──
          if (_showUnlockAnim)
            _buildUnlockAnimation(context),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.workspace_premium, color: kGoldAccent, size: 22),
            const SizedBox(width: 8),
            const Text(
              'WEALTH AWAKENING',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: kGoldAccent,
                letterSpacing: 2,
              ),
            ),
          ],
        ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0),
        const SizedBox(height: 4),
        const Text(
          'Second Path: Financial Power',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 13,
            color: kTextSecondary,
          ),
        ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
      ],
    );
  }

  Widget _buildWealthXPBar(int wealthLevel, int wealthStat, double progress) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kGoldAccent.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: kGoldAccent.withOpacity(0.08),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'WEALTH LEVEL $wealthLevel',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 22,
              color: kGoldAccent,
              fontWeight: FontWeight.bold,
            ),
          ).animate().shimmer(duration: 2000.ms, color: Colors.white.withOpacity(0.4)),
          const SizedBox(height: AppSpacing.md),
          LinearPercentIndicator(
            lineHeight: 10.0,
            percent: progress.clamp(0.0, 1.0),
            animation: true,
            animationDuration: 1500,
            barRadius: const Radius.circular(5),
            backgroundColor: kCardBorder,
            linearGradient: LinearGradient(
              colors: [kGoldAccent, kGoldAccent.withOpacity(0.6)],
            ),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Wealth Score: $wealthStat',
                style: const TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 12,
                  color: kTextSecondary,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 12,
                  color: kGoldAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWealthMissions() {
    final missions = [
      {'title': 'Learn One Finance Concept', 'xp': 30, 'stat': 'Knowledge'},
      {'title': 'Track Today\'s Expenses', 'xp': 20, 'stat': 'Discipline'},
      {'title': 'Practice the Saving Habit', 'xp': 25, 'stat': 'Wealth'},
      {'title': 'Study a Market Topic for 10 min', 'xp': 35, 'stat': 'Knowledge'},
      {'title': 'Complete a Skill Task', 'xp': 40, 'stat': 'Wealth'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DAILY WEALTH MISSIONS',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 13,
            color: kGoldAccent,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...missions.asMap().entries.map((entry) {
          final i = entry.key;
          final m = entry.value;
          return _WealthMissionCard(
            title: m['title'] as String,
            xpReward: m['xp'] as int,
            stat: m['stat'] as String,
            index: i,
          );
        }),
      ],
    );
  }

  Widget _buildWealthStats({
    required int discipline,
    required int knowledge,
    required int wealth,
    required int streak,
  }) {
    final items = [
      {'label': 'Discipline', 'value': '$discipline', 'emoji': '🧠'},
      {'label': 'Knowledge', 'value': '$knowledge', 'emoji': '📚'},
      {'label': 'Wealth Score', 'value': '$wealth', 'emoji': '💰'},
      {'label': 'Financial Streak', 'value': '$streak days', 'emoji': '🔥'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'WEALTH STATS',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 13,
            color: kGoldAccent,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: kBgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kGoldAccent.withOpacity(0.2)),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final isLast = i == items.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: 14),
                    child: Row(
                      children: [
                        Text(item['emoji']!, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 12),
                        Text(
                          item['label']!,
                          style: const TextStyle(
                            fontFamily: 'Rajdhani',
                            fontSize: 14,
                            color: kTextSecondary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          item['value']!,
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 16,
                            color: kGoldAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: kCardBorder.withOpacity(0.6),
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                    ),
                ],
              );
            }).toList(),
          ),
        ).animate().fadeIn(duration: 400.ms, delay: 400.ms),
      ],
    );
  }

  Widget _buildUnlockAnimation(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: _splitController,
      builder: (context, _) {
        return Stack(
          children: [
            // Golden light burst behind panels
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      kGoldAccent.withOpacity(0.4 * _splitController.value),
                      Colors.transparent,
                    ],
                    radius: 0.8,
                  ),
                ),
              ),
            ),

            // Left panel
            Positioned(
              left: _leftSlide.value * size.width,
              top: 0,
              bottom: 0,
              width: size.width / 2,
              child: Container(color: kBgPrimary),
            ),

            // Right panel
            Positioned(
              left: size.width / 2 + _rightSlide.value * size.width,
              top: 0,
              bottom: 0,
              width: size.width / 2,
              child: Container(color: kBgPrimary),
            ),

            // "NEW PATH UNLOCKED" text — shows as panels open
            if (_splitController.value > 0.5)
              Center(
                child: Opacity(
                  opacity: ((_splitController.value - 0.5) * 2).clamp(0.0, 1.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.workspace_premium,
                        color: kGoldAccent,
                        size: 48,
                      )
                          .animate()
                          .scale(duration: 600.ms, curve: Curves.easeOutBack),
                      const SizedBox(height: AppSpacing.md),
                      const Text(
                        'NEW PATH UNLOCKED',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 20,
                          color: kGoldAccent,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                          shadows: [
                            Shadow(color: kGoldAccent, blurRadius: 20),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .shimmer(duration: 1200.ms, color: Colors.white),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Wealth Mission Card
// ─────────────────────────────────────────────────────────────────────────────
class _WealthMissionCard extends StatefulWidget {
  final String title;
  final int xpReward;
  final String stat;
  final int index;

  const _WealthMissionCard({
    required this.title,
    required this.xpReward,
    required this.stat,
    required this.index,
  });

  @override
  State<_WealthMissionCard> createState() => _WealthMissionCardState();
}

class _WealthMissionCardState extends State<_WealthMissionCard> {
  bool _completed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: _completed ? kSuccessGreen : kGoldAccent,
            width: 4,
          ),
          top: const BorderSide(color: kCardBorder),
          right: const BorderSide(color: kCardBorder),
          bottom: const BorderSide(color: kCardBorder),
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
        title: Text(
          widget.title,
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: _completed ? kTextSecondary : kTextPrimary,
            decoration:
                _completed ? TextDecoration.lineThrough : TextDecoration.none,
            decorationColor: kTextSecondary,
          ),
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: kGoldAccent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kGoldAccent.withOpacity(0.4)),
              ),
              child: Text(
                '+${widget.xpReward} XP',
                style: const TextStyle(
                  fontSize: 10,
                  color: kGoldAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              widget.stat,
              style: const TextStyle(
                fontFamily: 'Rajdhani',
                fontSize: 11,
                color: kTextSecondary,
              ),
            ),
          ],
        ),
        trailing: GestureDetector(
          onTap: () {
            if (!_completed) setState(() => _completed = true);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _completed
                  ? kSuccessGreen
                  : kGoldAccent.withOpacity(0.08),
              border: Border.all(
                color: _completed ? kSuccessGreen : kGoldAccent,
                width: 2,
              ),
              boxShadow: _completed
                  ? [
                      BoxShadow(
                        color: kSuccessGreen.withOpacity(0.4),
                        blurRadius: 8,
                      )
                    ]
                  : [
                      BoxShadow(
                        color: kGoldAccent.withOpacity(0.25),
                        blurRadius: 6,
                      )
                    ],
            ),
            child: _completed
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(
          duration: 400.ms,
          delay: Duration(milliseconds: 200 + widget.index * 120),
        )
        .slideX(begin: 0.1, end: 0);
  }
}
