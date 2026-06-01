import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';

/// A pill notification that slides in from the right, displays for 2s,
/// then slides back out.
///
/// Usage:
/// ```dart
/// StatIncreaseAnimation.show(
///   context,
///   statName: 'Strength',
///   gainAmount: 2,
/// );
/// ```
class StatIncreaseAnimation extends StatefulWidget {
  final String statName;
  final int gainAmount;

  const StatIncreaseAnimation({
    super.key,
    required this.statName,
    required this.gainAmount,
  });

  static void show(
    BuildContext context, {
    required String statName,
    required int gainAmount,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        top: MediaQuery.of(context).padding.top + 80,
        right: 0,
        child: IgnorePointer(
          child: StatIncreaseAnimation(
            statName: statName,
            gainAmount: gainAmount,
          ),
        ),
      ),
    );

    overlay.insert(entry);

    // slide in 400ms + hold 2000ms + slide out 400ms
    Future.delayed(const Duration(milliseconds: 2800), entry.remove);
  }

  static String _emojiFor(String stat) {
    switch (stat.toLowerCase()) {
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

  @override
  State<StatIncreaseAnimation> createState() => _StatIncreaseAnimationState();
}

class _StatIncreaseAnimationState extends State<StatIncreaseAnimation> {
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    // Trigger exit animation after 2s hold
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (mounted) setState(() => _exiting = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final emoji = StatIncreaseAnimation._emojiFor(widget.statName);

    final pill = Container(
      margin: const EdgeInsets.only(right: 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: kBgCard,
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)),
        border: const Border(
          left: BorderSide(color: kNeonViolet, width: 3),
          top: BorderSide(color: kCardBorder),
          bottom: BorderSide(color: kCardBorder),
        ),
        boxShadow: [
          BoxShadow(
            color: kNeonViolet.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.statName.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 11,
                  color: kTextSecondary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              Text(
                '+${widget.gainAmount}',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 16,
                  color: kNeonViolet,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (_exiting) {
      // slide back out to the right
      return pill
          .animate()
          .slideX(begin: 0, end: 1.5, duration: 400.ms, curve: Curves.easeIn)
          .fadeOut(duration: 350.ms);
    }

    // slide in from the right on build
    return pill
        .animate()
        .slideX(begin: 1.5, end: 0, duration: 400.ms, curve: Curves.easeOut)
        .fadeIn(duration: 300.ms);
  }
}
