import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StreakRing extends StatelessWidget {
  final int streakDays;

  const StreakRing({super.key, required this.streakDays});

  @override
  Widget build(BuildContext context) {
    final clamped = streakDays.clamp(0, 7);
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow when streak >= 3
          if (streakDays >= 3)
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kNeonBlue.withOpacity(0.25),
                    blurRadius: 14,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          CustomPaint(
            size: const Size(50, 50),
            painter: _StreakRingPainter(streakDays: clamped),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔥', style: TextStyle(fontSize: 10)),
              Text(
                '$streakDays',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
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
}

class _StreakRingPainter extends CustomPainter {
  final int streakDays;

  const _StreakRingPainter({required this.streakDays});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    const total = 7;
    const gapAngle = 0.15;
    final segmentAngle = (math.pi * 2 - gapAngle * total) / total;

    for (int i = 0; i < total; i++) {
      final startAngle = -math.pi / 2 + i * (segmentAngle + gapAngle);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = i < streakDays
            ? const Color(0xFF00D4FF)
            : const Color(0xFF1E1E3A);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StreakRingPainter old) => old.streakDays != streakDays;
}
