import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/models/mission_model.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/providers/missions_provider.dart';
import '../../../core/providers/coach_provider.dart';
import '../../../core/services/coach_update_service.dart';
import '../../../shared/animations/level_up_overlay.dart';
import '../../../shared/animations/xp_gain_animation.dart';
import '../../../shared/animations/stat_increase_animation.dart';

class MissionCard extends ConsumerStatefulWidget {
  final MissionModel mission;
  final VoidCallback? onCompleted;

  const MissionCard({
    super.key,
    required this.mission,
    this.onCompleted,
  });

  @override
  ConsumerState<MissionCard> createState() => _MissionCardState();
}

class _MissionCardState extends ConsumerState<MissionCard> {
  bool _isCompleting = false;
  bool _completed = false;

  Color get _accentColor {
    switch (widget.mission.category) {
      case 'workout':
        return kNeonBlue;
      case 'habit':
        return kNeonViolet;
      case 'wealth':
        return kGoldAccent;
      default:
        return kNeonBlue;
    }
  }

  Color get _difficultyColor {
    switch (widget.mission.difficulty) {
      case 'easy':
        return kSuccessGreen;
      case 'medium':
        return kGoldAccent;
      case 'hard':
        return kDangerRed;
      default:
        return kSuccessGreen;
    }
  }

  String get _statEmoji {
    switch (widget.mission.statKey) {
      case 'strength':
        return '💪';
      case 'endurance':
        return '🏃';
      case 'agility':
        return '⚡';
      case 'discipline':
        return '🧠';
      case 'health':
        return '❤️';
      case 'wealth':
        return '💰';
      case 'knowledge':
        return '📚';
      default:
        return '⭐';
    }
  }

  Future<void> _handleComplete(BuildContext ctx) async {
    if (widget.mission.isCompleted || _isCompleting || _completed) return;

    HapticFeedback.mediumImpact();
    setState(() => _isCompleting = true);

    final renderBox = ctx.findRenderObject() as RenderBox?;
    final tapOffset = renderBox != null
        ? renderBox.localToGlobal(
            Offset(renderBox.size.width / 2, 0))
        : const Offset(200, 400);
    XpGainAnimation.show(ctx,
        xpAmount: widget.mission.xpReward, position: tapOffset);

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final questsBefore = ref.read(userProvider).totalQuestsCompleted;
    final result =
        ref.read(userProvider.notifier).completeQuestWithResult(widget.mission);
    ref.read(missionsProvider.notifier).completeMission(widget.mission.id);

    if (!result.levelUp.didLevelUp) {
      final user = ref.read(userProvider);
      final achievementId = questsBefore == 0 ? 'FirstQuest' : null;
      ref.read(coachMessageProvider.notifier).updateWithContext(
            CoachUpdateService.createQuestCompleteContext(user,
                achievementId: achievementId),
          );
    }

    if (!mounted) return;
    final lCtx = context;
    StatIncreaseAnimation.show(
      lCtx,
      statName: result.statName,
      gainAmount: result.statGain,
    );

    if (result.levelUp.didLevelUp && mounted) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      LevelUpOverlay.show(
        context,
        newLevel: result.levelUp.newLevel,
        newRank: result.levelUp.newRank,
        previousRank: result.levelUp.previousRank,
      );
    }

    setState(() => _completed = true);
    widget.onCompleted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDone = widget.mission.isCompleted || _completed;

    Widget cardContent = Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.mission.title,
                      style: TextStyle(
                        fontFamily: 'Rajdhani',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDone ? kTextSecondary : kTextPrimary,
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.mission.description,
                      style: const TextStyle(
                        fontFamily: 'Rajdhani',
                        fontSize: 13,
                        color: kTextSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.mission.targetValue != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '▶ ${widget.mission.targetValue}',
                        style: TextStyle(
                          fontFamily: 'Rajdhani',
                          fontSize: 12,
                          color: _accentColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        // Difficulty badge with glow shadow
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _difficultyColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: _difficultyColor.withOpacity(0.5)),
                            boxShadow: [
                              BoxShadow(
                                color: _difficultyColor.withOpacity(0.4),
                                blurRadius: 6,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: Text(
                            widget.mission.difficulty.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontFamily: 'Orbitron',
                              color: _difficultyColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            Text(_statEmoji,
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 4),
                            Text(
                              widget.mission.statKey.toUpperCase(),
                              style: const TextStyle(
                                fontFamily: 'Rajdhani',
                                fontSize: 11,
                                color: kTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          '+${widget.mission.xpReward} XP',
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 12,
                            color: kNeonBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              GestureDetector(
                onTap: () => _handleComplete(context),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone
                        ? kSuccessGreen
                        : kNeonBlue.withOpacity(0.08),
                    border: Border.all(
                      color: isDone ? kSuccessGreen : kNeonBlue,
                      width: 2,
                    ),
                    boxShadow: isDone
                        ? [
                            BoxShadow(
                              color: kSuccessGreen.withOpacity(0.4),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: kNeonBlue.withOpacity(0.3),
                              blurRadius: 6,
                            ),
                          ],
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ),
          // Completion overlay
          if (_completed)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: kSuccessGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: kSuccessGreen.withOpacity(0.6)),
                ),
                child: const Center(
                  child: Icon(Icons.check_circle,
                      color: kSuccessGreen, size: 36),
                ),
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .scale(
                      begin: const Offset(0.5, 0.5),
                      duration: 300.ms,
                      curve: Curves.easeOutBack),
            ),
        ],
      ),
    );

    Widget card = Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          top: const BorderSide(color: kCardBorder),
          right: const BorderSide(color: kCardBorder),
          bottom: const BorderSide(color: kCardBorder),
          left: BorderSide(
            color: isDone ? kSuccessGreen.withOpacity(0.4) : _accentColor,
            width: 4,
          ),
        ),
      ),
      child: cardContent,
    );

    // Swipe-to-complete with Dismissible
    card = Dismissible(
      key: ValueKey('dismiss_${widget.mission.id}'),
      direction: DismissDirection.startToEnd,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          color: kSuccessGreen.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kSuccessGreen.withOpacity(0.4)),
        ),
        child: const Icon(Icons.check_circle_outline,
            color: kSuccessGreen, size: 28),
      ),
      confirmDismiss: (_) async {
        await _handleComplete(context);
        return false; // Don't actually remove; handled by _completed state
      },
      child: card,
    );

    if (_isCompleting && !_completed) {
      card = card
          .animate()
          .scale(end: const Offset(0.95, 0.95), duration: 300.ms)
          .fadeOut(duration: 400.ms);
    }

    return card;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Legacy overlay helpers (kept for backward compat)
// ─────────────────────────────────────────────────────────────────────────────
class QuestCompletionOverlay {
  static OverlayEntry? _xpEntry;
  static OverlayEntry? _clearedEntry;

  static void show(BuildContext context, int xp) {
    _xpEntry?.remove();
    _clearedEntry?.remove();

    final overlay = Overlay.of(context);

    _clearedEntry = OverlayEntry(builder: (_) => const _QuestClearedBanner());
    _xpEntry = OverlayEntry(builder: (_) => _XpFloatText(xp: xp));

    overlay.insert(_clearedEntry!);
    overlay.insert(_xpEntry!);

    Future.delayed(const Duration(milliseconds: 1200), () {
      _xpEntry?.remove();
      _clearedEntry?.remove();
      _xpEntry = null;
      _clearedEntry = null;
    });
  }
}

class _QuestClearedBanner extends StatelessWidget {
  const _QuestClearedBanner();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            decoration: BoxDecoration(
              color: kBgCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: kSuccessGreen, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: kSuccessGreen.withOpacity(0.35),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Text(
              'QUEST CLEARED',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 14,
                color: kSuccessGreen,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 150.ms)
              .then(delay: 600.ms)
              .fadeOut(duration: 300.ms),
        ),
      ),
    );
  }
}

class _XpFloatText extends StatelessWidget {
  final int xp;
  const _XpFloatText({required this.xp});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Positioned(
      bottom: size.height * 0.4,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Text(
            '+$xp XP',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: kNeonBlue,
              shadows: [Shadow(color: kNeonBlue, blurRadius: 12)],
            ),
          )
              .animate()
              .fadeIn(duration: 200.ms)
              .slideY(
                  begin: 0,
                  end: -1.5,
                  duration: 900.ms,
                  curve: Curves.easeOut)
              .fadeOut(begin: 0.4, duration: 500.ms),
        ),
      ),
    );
  }
}
