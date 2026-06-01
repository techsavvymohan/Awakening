import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/particle_background.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _ringsController;
  late AnimationController _scanlineController;

  @override
  void initState() {
    super.initState();

    _ringsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scanlineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _startSequence();
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 800));
    _ringsController.forward();
    await Future.delayed(const Duration(milliseconds: 1000));
    await Future.delayed(const Duration(milliseconds: 1000));
    _scanlineController.forward();
    await Future.delayed(const Duration(milliseconds: 800));
    _navigate();
  }

  Future<void> _navigate() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingComplete = prefs.getBool('onboarding_complete') ?? false;

    if (mounted) {
      ref.read(onboardingStatusProvider.notifier).state = onboardingComplete;
    }

    if (!mounted) return;

    if (onboardingComplete) {
      context.go('/home/dashboard');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    _ringsController.dispose();
    _scanlineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgPrimary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Particle layer (bottommost)
          const ParticleBackground(),

          // Rings
          AnimatedBuilder(
            animation: _ringsController,
            builder: (context, child) {
              return CustomPaint(
                painter: _RingsPainter(_ringsController.value),
              );
            },
          ),

          // Center content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .then()
                    .fadeOut(duration: 400.ms),

                const SizedBox(height: AppSpacing.lg),

                // Pulsing title
                Text(
                  'AWAKENING',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 32,
                    letterSpacing: 8,
                    color: kNeonBlue,
                    shadows: [Shadow(color: kNeonBlue, blurRadius: 20)],
                  ),
                )
                    .animate(delay: 1800.ms)
                    .fadeIn(duration: 500.ms)
                    .animate(
                      onPlay: (c) => c.repeat(reverse: true),
                    )
                    .custom(
                      duration: 1500.ms,
                      builder: (ctx, val, child) => Text(
                        'AWAKENING',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 32,
                          letterSpacing: 8,
                          color: kNeonBlue,
                          shadows: [
                            Shadow(
                              color: kNeonBlue.withOpacity(0.4 + val * 0.6),
                              blurRadius: 8 + val * 24,
                            ),
                          ],
                        ),
                      ),
                    ),

                const SizedBox(height: AppSpacing.xs),

                Text(
                  'SYSTEM INITIALIZING...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        color: kTextSecondary,
                      ),
                ).animate(delay: 2000.ms).fadeIn(duration: 500.ms),
              ],
            ),
          ),

          // Scan line
          AnimatedBuilder(
            animation: _scanlineController,
            builder: (context, child) {
              if (_scanlineController.value == 0) {
                return const SizedBox.shrink();
              }
              return Positioned(
                top: MediaQuery.of(context).size.height *
                    _scanlineController.value,
                left: 0,
                right: 0,
                child: Container(
                  height: 1,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: kNeonBlue.withOpacity(0.6),
                    boxShadow: [
                      BoxShadow(
                        color: kNeonBlue.withOpacity(0.4),
                        blurRadius: 4,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  final double progress;

  _RingsPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.8;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (int i = 0; i < 3; i++) {
      final ringProgress = (progress - (i * 0.2)).clamp(0.0, 1.0);
      if (ringProgress > 0) {
        final radius = maxRadius * ringProgress;
        final opacity = (1.0 - ringProgress).clamp(0.0, 1.0);
        paint.color = kNeonBlue.withOpacity(opacity * 0.5);
        canvas.drawCircle(center, radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
