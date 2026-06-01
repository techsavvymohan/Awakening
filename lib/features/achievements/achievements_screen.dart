import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/providers/user_provider.dart';
import '../../shared/widgets/glass_card.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Achievement Data
// ─────────────────────────────────────────────────────────────────────────────
enum AchievementRarity { common, rare, legendary }

class _AchievementDef {
  final String id;
  final String title;
  final String description;
  final String icon;
  final AchievementRarity rarity;
  final bool Function(dynamic user) checkUnlocked;

  const _AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.rarity,
    required this.checkUnlocked,
  });
}

final _achievements = <_AchievementDef>[
  _AchievementDef(
    id: 'first_breath',
    title: 'First Breath',
    description: 'Complete your first quest.',
    icon: '⚡',
    rarity: AchievementRarity.common,
    checkUnlocked: (u) => u.totalQuestsCompleted >= 1,
  ),
  _AchievementDef(
    id: 'rising_hunter',
    title: 'Rising Hunter',
    description: 'Reach Level 5.',
    icon: '📈',
    rarity: AchievementRarity.common,
    checkUnlocked: (u) => u.level >= 5,
  ),
  _AchievementDef(
    id: 'week_warrior',
    title: 'Week Warrior',
    description: 'Maintain a 7-day streak.',
    icon: '🔥',
    rarity: AchievementRarity.common,
    checkUnlocked: (u) => u.streakDays >= 7,
  ),
  _AchievementDef(
    id: 'century',
    title: 'Century',
    description: 'Complete 100 quests.',
    icon: '💯',
    rarity: AchievementRarity.common,
    checkUnlocked: (u) => u.totalQuestsCompleted >= 100,
  ),
  _AchievementDef(
    id: 'awakened',
    title: 'Awakened',
    description: 'Reach Level 10.',
    icon: '👁️',
    rarity: AchievementRarity.rare,
    checkUnlocked: (u) => u.level >= 10,
  ),
  _AchievementDef(
    id: 'iron_discipline',
    title: 'Iron Discipline',
    description: 'Maintain a 30-day streak.',
    icon: '🏆',
    rarity: AchievementRarity.rare,
    checkUnlocked: (u) => u.streakDays >= 30,
  ),
  _AchievementDef(
    id: 'monarch_rising',
    title: 'Monarch Rising',
    description: 'Reach Level 25.',
    icon: '👑',
    rarity: AchievementRarity.rare,
    checkUnlocked: (u) => u.level >= 25,
  ),
  _AchievementDef(
    id: 'wealth_initiate',
    title: 'Wealth Initiate',
    description: 'Complete your first wealth quest.',
    icon: '💰',
    rarity: AchievementRarity.rare,
    checkUnlocked: (u) =>
        u.isPremium &&
        u.stats['wealth'] != null &&
        u.stats['wealth']! > 1,
  ),
  _AchievementDef(
    id: 'transcendent',
    title: 'Transcendent',
    description: 'Reach Level 30.',
    icon: '✨',
    rarity: AchievementRarity.legendary,
    checkUnlocked: (u) => u.level >= 30,
  ),
  _AchievementDef(
    id: 'true_awakening',
    title: 'True Awakening',
    description: 'Bring all stats to 50 or higher.',
    icon: '🌟',
    rarity: AchievementRarity.legendary,
    checkUnlocked: (u) =>
        (u.stats as Map<String, int>).values.every((v) => v >= 50),
  ),
];

enum _AchievementFilter { all, unlocked, locked }

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────
class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  _AchievementFilter _filter = _AchievementFilter.all;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final unlocked = _achievements.where((a) => a.checkUnlocked(user)).length;

    final visible = _achievements.where((a) {
      switch (_filter) {
        case _AchievementFilter.all:
          return true;
        case _AchievementFilter.unlocked:
          return a.checkUnlocked(user);
        case _AchievementFilter.locked:
          return !a.checkUnlocked(user);
      }
    }).toList();

    return Scaffold(
      backgroundColor: kBgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ACHIEVEMENTS',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                      letterSpacing: 3,
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 4),
                  // Progress summary (enhancement 8c)
                  Text(
                    '$unlocked / ${_achievements.length} ACHIEVEMENTS UNLOCKED',
                    style: const TextStyle(
                      fontFamily: 'Rajdhani',
                      fontSize: 13,
                      color: kTextSecondary,
                    ),
                  ).animate().fadeIn(duration: 500.ms, delay: 100.ms),
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearPercentIndicator(
                      lineHeight: 5,
                      percent: unlocked / _achievements.length,
                      animation: true,
                      animationDuration: 800,
                      barRadius: const Radius.circular(4),
                      backgroundColor: kCardBorder,
                      linearGradient: const LinearGradient(
                          colors: [kNeonBlue, kNeonViolet]),
                      padding: EdgeInsets.zero,
                    ),
                  ).animate().fadeIn(duration: 600.ms, delay: 200.ms),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // ── Filter Tab Bar (enhancement 8a) ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Container(
                decoration: BoxDecoration(
                  color: kBgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kCardBorder),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: _AchievementFilter.values.map((f) {
                    final isActive = _filter == f;
                    final label = f == _AchievementFilter.all
                        ? 'ALL'
                        : f == _AchievementFilter.unlocked
                            ? 'UNLOCKED'
                            : 'LOCKED';
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _filter = f),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding:
                              const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            gradient: isActive
                                ? const LinearGradient(
                                    colors: [kNeonBlue, kNeonViolet])
                                : null,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: kNeonBlue.withOpacity(0.3),
                                      blurRadius: 8,
                                    )
                                  ]
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            label,
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 10,
                              color: isActive
                                  ? Colors.white
                                  : kTextSecondary,
                              fontWeight: isActive
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Grid ──
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md),
                physics: const BouncingScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 0.78,
                ),
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final def = visible[index];
                  final isUnlocked = def.checkUnlocked(user);
                  return _AchievementCard(
                    def: def,
                    isUnlocked: isUnlocked,
                    index: index,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Achievement Card
// ─────────────────────────────────────────────────────────────────────────────
class _AchievementCard extends StatefulWidget {
  final _AchievementDef def;
  final bool isUnlocked;
  final int index;

  const _AchievementCard({
    required this.def,
    required this.isUnlocked,
    required this.index,
  });

  @override
  State<_AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<_AchievementCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnim;
  bool _showFront = true;
  bool _hasFlipped = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _flipAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    _flipAnim.addListener(() {
      if (_flipAnim.value >= 0.5 && _showFront) {
        setState(() => _showFront = false);
      }
    });

    if (widget.isUnlocked) {
      Future.delayed(
          Duration(milliseconds: 400 + widget.index * 80), _doFlip);
    }
  }

  void _doFlip() {
    if (!mounted || _hasFlipped) return;
    _hasFlipped = true;
    _flipController.forward();
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  Color get _borderColor {
    if (!widget.isUnlocked) return kCardBorder;
    switch (widget.def.rarity) {
      case AchievementRarity.legendary:
        return kGoldAccent;
      case AchievementRarity.rare:
        return kNeonViolet;
      case AchievementRarity.common:
        return kNeonBlue;
    }
  }

  String get _rarityLabel {
    switch (widget.def.rarity) {
      case AchievementRarity.legendary:
        return 'LEGENDARY';
      case AchievementRarity.rare:
        return 'RARE';
      case AchievementRarity.common:
        return 'COMMON';
    }
  }

  Color get _rarityColor {
    switch (widget.def.rarity) {
      case AchievementRarity.legendary:
        return kGoldAccent;
      case AchievementRarity.rare:
        return kNeonViolet;
      case AchievementRarity.common:
        return kTextSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flipAnim,
      builder: (context, _) {
        final angle = _flipAnim.value * 3.14159;
        final isDisplayingFront = _flipAnim.value < 0.5;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: isDisplayingFront
              ? _buildLockedFace()
              : Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(3.14159),
                  child: _buildUnlockedFace(),
                ),
        );
      },
    ).animate().fadeIn(
          duration: 350.ms,
          delay: Duration(milliseconds: widget.index * 60),
        );
  }

  Widget _buildLockedFace() {
    // Locked: apply 0.4 opacity, show lock badge (enhancement Enh 14)
    return Opacity(
      opacity: 0.4,
      child: GlassCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        borderRadius: 12,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: kBgSecondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(widget.def.icon,
                            style: const TextStyle(
                                fontSize: 22, color: Colors.grey)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _rarityColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: _rarityColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        _rarityLabel,
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 7,
                          color: _rarityColor.withOpacity(0.6),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  widget.def.title,
                  style: const TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 14,
                    color: kTextSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.def.description,
                  style: TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 11,
                    color: kTextSecondary.withOpacity(0.5),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            // Lock badge top-right
            const Positioned(
              top: 0,
              right: 0,
              child: Icon(Icons.lock, color: kTextSecondary, size: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlockedFace() {
    final isLegendary = widget.def.rarity == AchievementRarity.legendary;

    Widget card = GlassCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      borderRadius: 12,
      glowColor: _borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _borderColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: _borderColor.withOpacity(0.4),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(widget.def.icon,
                      style: const TextStyle(fontSize: 24)),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _rarityColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                  border:
                      Border.all(color: _rarityColor.withOpacity(0.6)),
                ),
                child: Text(
                  _rarityLabel,
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 7,
                    color: _rarityColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            widget.def.title,
            style: const TextStyle(
              fontFamily: 'Rajdhani',
              fontSize: 14,
              color: kTextPrimary,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            widget.def.description,
            style: const TextStyle(
              fontFamily: 'Rajdhani',
              fontSize: 11,
              color: kTextSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          const Text(
            '✓ UNLOCKED',
            style: TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 9,
              color: kSuccessGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );

    // Shimmer for unlocked + scale (enhancement 8b)
    card = card
        .animate(target: 1)
        .shimmer(duration: 1200.ms, color: _rarityColor.withOpacity(0.4))
        .scale(
            begin: const Offset(0.95, 0.95),
            end: const Offset(1, 1),
            duration: 400.ms);

    if (isLegendary) {
      card = card
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .shimmer(duration: 2000.ms, color: kGoldAccent.withOpacity(0.4));
    }

    return card;
  }
}
