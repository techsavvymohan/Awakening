import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// LevelUpOverlay
// ─────────────────────────────────────────────────────────────────────────────

class LevelUpOverlay extends StatefulWidget {
  final int newLevel;
  final String newRank;
  final String? previousRank;
  final VoidCallback? onComplete;

  const LevelUpOverlay({
    super.key,
    required this.newLevel,
    required this.newRank,
    this.previousRank,
    this.onComplete,
  });

  /// Convenience method: inserts the overlay into the nearest Navigator overlay.
  static void show(
    BuildContext context, {
    required int newLevel,
    required String newRank,
    String? previousRank,
    VoidCallback? onComplete,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => LevelUpOverlay(
        newLevel: newLevel,
        newRank: newRank,
        previousRank: previousRank,
        onComplete: () {
          entry.remove();
          onComplete?.call();
        },
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<LevelUpOverlay>
    with TickerProviderStateMixin {
  // Step 1 – dim
  late AnimationController _dimController;
  late Animation<double> _dimAnim;

  // Step 2 – ring
  late AnimationController _ringController;
  late Animation<double> _ringRadius;

  // Step 3 – "LEVEL UP" text
  late AnimationController _titleController;
  late Animation<double> _titleScale;

  // Step 4 – level counter
  late AnimationController _counterController;
  late Animation<int> _counterAnim;

  // Step 5 – rank slide
  late AnimationController _rankController;
  late Animation<Offset> _rankSlide;
  late Animation<double> _rankOpacity;

  // Step 6 – particles
  late AnimationController _particleController;

  // Step 7 – fade out
  late AnimationController _exitController;

  bool get _rankChanged =>
      widget.previousRank != null && widget.previousRank != widget.newRank;

  @override
  void initState() {
    super.initState();

    _dimController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _dimAnim = Tween(begin: 0.0, end: 0.85)
        .animate(CurvedAnimation(parent: _dimController, curve: Curves.easeIn));

    _ringController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _ringRadius = Tween(begin: 0.0, end: 160.0).animate(
        CurvedAnimation(parent: _ringController, curve: Curves.easeOutCubic));

    _titleController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _titleScale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.2), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 40),
    ]).animate(
        CurvedAnimation(parent: _titleController, curve: Curves.easeOut));

    _counterController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _counterAnim =
        IntTween(begin: widget.newLevel - 1, end: widget.newLevel).animate(
            CurvedAnimation(parent: _counterController, curve: Curves.easeIn));

    _rankController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _rankSlide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _rankController, curve: Curves.easeOut));
    _rankOpacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _rankController, curve: Curves.easeIn));

    _particleController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));

    _exitController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));

    _runSequence();
  }

  Future<void> _runSequence() async {
    // Step 1 – dim (0–300ms)
    await _dimController.forward();

    // Step 2 – ring (300–700ms)
    await _ringController.forward();

    // Step 3 – title (700–1200ms)
    await _titleController.forward();

    // Step 4 – counter (1200–1800ms)
    await _counterController.forward();

    // Step 5 – rank (1800–2400ms)
    if (_rankChanged) {
      await _rankController.forward();
    } else {
      await Future.delayed(const Duration(milliseconds: 600));
    }

    // Step 6 – particles (2400–3000ms)
    await _particleController.forward();

    // Step 7 – exit (3000ms)
    await _exitController.forward();

    widget.onComplete?.call();
  }

  @override
  void dispose() {
    _dimController.dispose();
    _ringController.dispose();
    _titleController.dispose();
    _counterController.dispose();
    _rankController.dispose();
    _particleController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final center = Offset(size.width / 2, size.height / 2);

    return AnimatedBuilder(
      animation: Listenable.merge([
        _dimController,
        _ringController,
        _titleController,
        _counterController,
        _rankController,
        _particleController,
        _exitController,
      ]),
      builder: (context, _) {
        final exitOpacity = 1.0 - _exitController.value;

        return Opacity(
          opacity: exitOpacity.clamp(0.0, 1.0),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                // ── Step 1: Dim layer ──
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(_dimAnim.value),
                  ),
                ),

                // ── Step 2: Expanding ring ──
                if (_ringController.value > 0)
                  Positioned(
                    left: center.dx - _ringRadius.value,
                    top: center.dy - _ringRadius.value,
                    child: _GradientRing(radius: _ringRadius.value),
                  ),

                // ── Step 6: Particles ──
                if (_particleController.value > 0)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ParticlePainter(
                        progress: _particleController.value,
                        center: center,
                      ),
                    ),
                  ),

                // ── Center column content ──
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Step 3: "LEVEL UP"
                      if (_titleController.value > 0)
                        Transform.scale(
                          scale: _titleScale.value,
                          child: const Text(
                            'LEVEL UP',
                            style: TextStyle(
                              fontFamily: 'Orbitron',
                              fontSize: 36,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: kNeonBlue,
                                  blurRadius: 20,
                                ),
                                Shadow(
                                  color: kNeonBlue,
                                  blurRadius: 40,
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 8),

                      // Step 4: Level counter
                      if (_counterController.value > 0)
                        Text(
                          '${_counterAnim.value}',
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            fontSize: 64,
                            color: kNeonBlue,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(color: kNeonBlue, blurRadius: 30),
                              Shadow(color: kNeonViolet, blurRadius: 50),
                            ],
                          ),
                        ),

                      const SizedBox(height: 8),

                      // Step 5: Rank badge
                      if (_rankChanged && _rankController.value > 0)
                        FadeTransition(
                          opacity: _rankOpacity,
                          child: SlideTransition(
                            position: _rankSlide,
                            child: Text(
                              widget.newRank.toUpperCase(),
                              style: const TextStyle(
                                fontFamily: 'Orbitron',
                                fontSize: 18,
                                color: kGoldAccent,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 3,
                              ),
                            )
                                .animate(
                                  onPlay: (c) => c.repeat(reverse: true),
                                )
                                .shimmer(
                                  duration: 1200.ms,
                                  color: Colors.white,
                                ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Gradient Ring
// ─────────────────────────────────────────────────────────────────────────────
class _GradientRing extends StatelessWidget {
  final double radius;

  const _GradientRing({required this.radius});

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            kNeonBlue.withOpacity(0.08),
            kNeonViolet.withOpacity(0.04),
            Colors.transparent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: kNeonBlue.withOpacity(0.6),
            blurRadius: 24,
            spreadRadius: 4,
          ),
          BoxShadow(
            color: kNeonViolet.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 8,
          ),
        ],
      ),
      child: CustomPaint(
        painter: _RingStrokePainter(),
      ),
    );
  }
}

class _RingStrokePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [kNeonBlue, kNeonViolet],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);

    canvas.drawOval(rect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Particle Painter
// ─────────────────────────────────────────────────────────────────────────────
class _ParticlePainter extends CustomPainter {
  final double progress;
  final Offset center;

  static final List<_Particle> _particles = _buildParticles();

  _ParticlePainter({required this.progress, required this.center});

  static List<_Particle> _buildParticles() {
    final rng = Random(42);
    final colors = [kNeonBlue, kNeonViolet, kGoldAccent, Colors.white];

    return List.generate(30, (i) {
      final angle = rng.nextDouble() * 2 * pi;
      final speed = 80 + rng.nextDouble() * 140;
      final size = 2.0 + rng.nextDouble() * 2;
      final color = colors[rng.nextInt(colors.length)];
      return _Particle(angle: angle, speed: speed, size: size, color: color);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final dist = p.speed * progress;
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final x = center.dx + cos(p.angle) * dist;
      final y = center.dy + sin(p.angle) * dist;

      final paint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.5);

      canvas.drawCircle(Offset(x, y), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) =>
      old.progress != progress;
}

class _Particle {
  final double angle;
  final double speed;
  final double size;
  final Color color;

  const _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
  });
}
