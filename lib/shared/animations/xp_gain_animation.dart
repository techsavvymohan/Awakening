import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';

/// Floating "+XX XP" animation that appears at a given screen position,
/// rises upward, and fades out automatically.
///
/// Usage:
/// ```dart
/// XpGainAnimation.show(context, xpAmount: 35, position: globalOffset);
/// ```
class XpGainAnimation extends StatelessWidget {
  final int xpAmount;

  const XpGainAnimation({super.key, required this.xpAmount});

  /// Inserts a floating XP animation at the given screen [position].
  static void show(
    BuildContext context, {
    required int xpAmount,
    Offset position = const Offset(0, 0),
  }) {
    final overlay = Overlay.of(context);
    final size = MediaQuery.of(context).size;
    final x = position.dx.clamp(0.0, size.width - 80);
    final y = position.dy.clamp(60.0, size.height - 60);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: x,
        top: y,
        child: IgnorePointer(
          child: XpGainAnimation(xpAmount: xpAmount),
        ),
      ),
    );

    overlay.insert(entry);

    // Auto-remove after animation completes
    Future.delayed(const Duration(milliseconds: 900), entry.remove);
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '+$xpAmount XP',
      style: const TextStyle(
        fontFamily: 'Orbitron',
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: kNeonBlue,
        shadows: [
          Shadow(color: kNeonBlue, blurRadius: 8),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 150.ms)
        .slideY(begin: 0, end: -1.2, duration: 800.ms, curve: Curves.easeOut)
        .fadeOut(begin: 0.35, duration: 500.ms);
  }
}
