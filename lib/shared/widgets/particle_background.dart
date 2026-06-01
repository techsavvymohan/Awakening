import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class _Particle {
  double x;
  double y;
  final double speed;
  final double radius;
  final Color color;

  _Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.radius,
    required this.color,
  });

  factory _Particle.random(int index) {
    final rng = Random();
    return _Particle(
      x: rng.nextDouble(),
      y: rng.nextDouble(),
      speed: 0.04 + rng.nextDouble() * 0.08,
      radius: 1.0 + rng.nextDouble() * 2.0,
      color: index.isEven
          ? kNeonBlue.withOpacity(0.15)
          : kNeonViolet.withOpacity(0.12),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;

  const _ParticlePainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final dy = (progress * p.speed * size.height) % size.height;
      final y = (p.y * size.height - dy + size.height) % size.height;
      final x = p.x * size.width;

      canvas.drawCircle(
        Offset(x, y),
        p.radius,
        Paint()..color = p.color,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}

class ParticleBackground extends StatefulWidget {
  const ParticleBackground({super.key});

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final List<_Particle> _particles =
      List.generate(20, (i) => _Particle.random(i));

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _ParticlePainter(_particles, _ctrl.value),
        child: const SizedBox.expand(),
      ),
    );
  }
}
