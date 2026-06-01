import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers/user_provider.dart';
import '../../shared/widgets/glass_card.dart';

const _statDetails = {
  'strength': {
    'emoji': '💪',
    'description': 'Physical power earned through resistance training.',
    'tip': 'Complete 3 workout quests per day to accelerate gains.',
  },
  'endurance': {
    'emoji': '🏃',
    'description': 'Cardiovascular stamina and sustained output.',
    'tip': 'Long cardio sessions give bonus endurance points.',
  },
  'agility': {
    'emoji': '⚡',
    'description': 'Speed, flexibility, and reaction time.',
    'tip': 'Stretching and HIIT quests build agility fastest.',
  },
  'discipline': {
    'emoji': '🧠',
    'description': 'Mental fortitude and habit consistency.',
    'tip': 'Maintaining streaks multiplies discipline gains.',
  },
  'health': {
    'emoji': '❤️',
    'description': 'Overall wellbeing — sleep, nutrition, hydration.',
    'tip': 'Health quests are worth 2x during morning hours.',
  },
  'wealth': {
    'emoji': '💰',
    'description': 'Financial intelligence and wealth-building skill.',
    'tip': 'Premium wealth quests give massive stat bursts.',
  },
};

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final stats = user.stats;

    return Scaffold(
      backgroundColor: kBgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(user),
              const SizedBox(height: AppSpacing.lg),
              _buildRadarChart(stats),
              const SizedBox(height: AppSpacing.sm),
              // Total XP row (enhancement 7c)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'TOTAL XP EARNED: ${user.totalXP}',
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 12,
                      color: kGoldAccent,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildStatGrid(context, stats),
              const SizedBox(height: AppSpacing.lg),
              _buildQuestHistory(),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AWAKENING STATS',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: kTextPrimary,
            letterSpacing: 2,
          ),
        ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0),
        const SizedBox(height: 4),
        const Text(
          'Track your growth across all dimensions',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 13,
            color: kTextSecondary,
          ),
        ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
      ],
    );
  }

  Widget _buildRadarChart(Map<String, int> stats) {
    final axes = [
      'Strength', 'Endurance', 'Agility',
      'Discipline', 'Health', 'Wealth'
    ];
    final values =
        axes.map((a) => (stats[a.toLowerCase()] ?? 1).toDouble()).toList();
    final normalized =
        values.map((v) => (v / 50.0 * 100).clamp(0.0, 100.0)).toList();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kCardBorder),
      ),
      child: Column(
        children: [
          const Text(
            'STAT RADAR',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 12,
              color: kNeonBlue,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 260,
            child: RadarChart(
              RadarChartData(
                radarShape: RadarShape.polygon,
                tickCount: 4,
                ticksTextStyle: const TextStyle(
                    fontSize: 0, color: Colors.transparent),
                radarBorderData:
                    const BorderSide(color: kCardBorder, width: 1),
                gridBorderData:
                    const BorderSide(color: kCardBorder, width: 1),
                tickBorderData:
                    const BorderSide(color: kCardBorder, width: 1),
                getTitle: (index, angle) {
                  return RadarChartTitle(
                    text: axes[index],
                    positionPercentageOffset: 0.1,
                  );
                },
                titleTextStyle: const TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 12,
                  color: kTextSecondary,
                  fontWeight: FontWeight.bold,
                ),
                dataSets: [
                  RadarDataSet(
                    dataEntries:
                        normalized.map((v) => RadarEntry(value: v)).toList(),
                    fillColor: kNeonBlue.withOpacity(0.2),
                    borderColor: kNeonBlue,
                    borderWidth: 2,
                    entryRadius: 3,
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 800.ms, delay: 300.ms)
                .scale(
                    begin: const Offset(0.7, 0.7),
                    end: const Offset(1, 1),
                    duration: 700.ms,
                    curve: Curves.easeOutBack),
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid(BuildContext context, Map<String, int> stats) {
    final statList = [
      {'key': 'strength', 'label': 'STRENGTH', 'emoji': '💪', 'color': kNeonBlue, 'milestone': 50},
      {'key': 'endurance', 'label': 'ENDURANCE', 'emoji': '🏃', 'color': kNeonViolet, 'milestone': 50},
      {'key': 'agility', 'label': 'AGILITY', 'emoji': '⚡', 'color': kNeonPurple, 'milestone': 50},
      {'key': 'discipline', 'label': 'DISCIPLINE', 'emoji': '🧠', 'color': kSuccessGreen, 'milestone': 50},
      {'key': 'health', 'label': 'HEALTH', 'emoji': '❤️', 'color': kDangerRed, 'milestone': 50},
      {'key': 'wealth', 'label': 'WEALTH', 'emoji': '💰', 'color': kGoldAccent, 'milestone': 50},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'STAT BREAKDOWN',
          style: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 13,
            color: kNeonBlue,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
          ),
          itemCount: statList.length,
          itemBuilder: (context, i) {
            final s = statList[i];
            final value = stats[s['key'] as String] ?? 1;
            final milestone = s['milestone'] as int;
            final progress = (value / milestone).clamp(0.0, 1.0);
            final color = s['color'] as Color;
            final key = s['key'] as String;

            return _StatCard(
              label: s['label'] as String,
              emoji: s['emoji'] as String,
              value: value,
              progress: progress,
              color: color,
              index: i,
              onTap: () => _showStatSheet(context, key, value, color),
            );
          },
        ),
      ],
    );
  }

  void _showStatSheet(BuildContext context, String key, int value, Color color) {
    final detail = _statDetails[key];
    if (detail == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: GlassCard(
          glowColor: color,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(detail['emoji']!, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                key.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 18,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Current Value: $value',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 14,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                detail['description']!,
                style: const TextStyle(
                  fontFamily: 'Rajdhani',
                  fontSize: 14,
                  color: kTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: color, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        detail['tip']!,
                        style: TextStyle(
                          fontFamily: 'Rajdhani',
                          fontSize: 13,
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestHistory() {
    final history = [
      {'title': 'Morning Pushups', 'xp': 20, 'stat': 'Strength', 'date': 'Today'},
      {'title': 'Hydration Quest', 'xp': 20, 'stat': 'Health', 'date': 'Today'},
      {'title': 'Stretching Ritual', 'xp': 20, 'stat': 'Agility', 'date': 'Today'},
      {'title': 'Morning Routine', 'xp': 35, 'stat': 'Discipline', 'date': 'Yesterday'},
      {'title': 'No Junk Food', 'xp': 35, 'stat': 'Discipline', 'date': 'Yesterday'},
      {'title': 'Reading', 'xp': 35, 'stat': 'Knowledge', 'date': 'Yesterday'},
      {'title': 'Power Walk', 'xp': 20, 'stat': 'Endurance', 'date': '2 days ago'},
      {'title': 'Plank Hold', 'xp': 20, 'stat': 'Endurance', 'date': '2 days ago'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.history, color: kNeonBlue, size: 16),
            const SizedBox(width: 8),
            const Text(
              'QUEST HISTORY',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 13,
                color: kNeonBlue,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ...history.take(8).toList().asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: 10),
            decoration: BoxDecoration(
              color: kBgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kCardBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_outline,
                    color: kSuccessGreen, size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item['title'] as String,
                    style: const TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 14,
                      color: kTextPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '+${item['xp']} XP',
                      style: const TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 11,
                        color: kNeonBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      item['date'] as String,
                      style: const TextStyle(
                        fontFamily: 'Rajdhani',
                        fontSize: 11,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(
                duration: 300.ms,
                delay: Duration(milliseconds: 600 + i * 60),
              );
        }),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stat Card — wrapped in GlassCard (enhancement 2)
// ─────────────────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String emoji;
  final int value;
  final double progress;
  final Color color;
  final int index;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.emoji,
    required this.value,
    required this.progress,
    required this.color,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        borderRadius: 12,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: kSuccessGreen.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '+1 this week',
                    style: TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 9,
                      color: kSuccessGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '$value',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 28,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 10,
                color: kTextSecondary,
                letterSpacing: 1,
              ),
            ),
            LinearPercentIndicator(
              lineHeight: 4,
              percent: progress,
              animation: true,
              animationDuration: 800 + index * 100,
              barRadius: const Radius.circular(2),
              backgroundColor: kCardBorder,
              progressColor: color,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(
            duration: 350.ms,
            delay: Duration(milliseconds: 200 + index * 80))
        .slideY(begin: 0.1, end: 0);
  }
}
