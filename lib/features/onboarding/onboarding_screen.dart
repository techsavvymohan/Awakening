import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/router/app_router.dart';
import '../../core/providers/user_provider.dart';
import '../../shared/widgets/particle_background.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  int _currentPage = 0;

  void _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    ref.read(onboardingStatusProvider.notifier).state = true;
    if (!mounted) return;
    context.go('/home/dashboard');
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgPrimary,
      body: Stack(
        children: [
          // Particle background
          const ParticleBackground(),

          PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            children: [
              const _PageOne(),
              const _PageTwo(),
              const _PageThree(),
              _PageFourNameInput(controller: _nameController),
            ],
          ),

          // Skip button (pages 0-2 only)
          if (_currentPage < 3)
            Positioned(
              top: 50,
              right: AppSpacing.md,
              child: TextButton(
                onPressed: _completeOnboarding,
                child: const Text('SKIP',
                    style: TextStyle(color: kTextSecondary)),
              ),
            ),

          // Dot indicators
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                final isActive = _currentPage == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? 20 : 6,
                  height: isActive ? 8 : 6,
                  decoration: BoxDecoration(
                    color: isActive ? kNeonBlue : kTextSecondary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),

          // CTA button on page 3
          if (_currentPage == 3)
            Positioned(
              bottom: 100,
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              child: GestureDetector(
                onTap: () {
                  final name = _nameController.text.trim();
                  if (name.isNotEmpty) {
                    ref.read(userProvider.notifier).setName(name);
                  }
                  _completeOnboarding();
                },
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kNeonBlue, kNeonViolet],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: kNeonBlue.withOpacity(0.4),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'BEGIN AWAKENING',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontFamily: 'Orbitron',
                          fontSize: 14,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                  ),
                ).animate().scale(
                      delay: 500.ms,
                      duration: 400.ms,
                      curve: Curves.easeOutBack,
                    ),
              ),
            ),

          // CTA on page 2 (existing last-page button)
          if (_currentPage == 2)
            Positioned(
              bottom: 100,
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              child: GestureDetector(
                onTap: () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                  );
                },
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kNeonBlue, kNeonViolet],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: kNeonBlue.withOpacity(0.4),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'NEXT',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontFamily: 'Orbitron',
                          fontSize: 14,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                  ),
                ).animate().scale(
                      delay: 500.ms,
                      duration: 400.ms,
                      curve: Curves.easeOutBack,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 1
// ─────────────────────────────────────────────────────────────────────────────
class _PageOne extends StatelessWidget {
  const _PageOne();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _GridPainter()),
        // Parallax glyph
        const Positioned(
          top: 80,
          left: -10,
          child: Opacity(
            opacity: 0.04,
            child: Text('⚡', style: TextStyle(fontSize: 120)),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(painter: _EyePainter())
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.05, 1.05),
                    duration: 2000.ms,
                  ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'THE SYSTEM HAS FOUND YOU',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 22,
                    color: kTextPrimary,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 600.ms, delay: 300.ms).slideY(
                  begin: 0.2,
                  end: 0,
                ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(
                'You have been selected. Your hidden potential is waiting to be unlocked.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: kTextSecondary,
                    ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 600.ms, delay: 500.ms),
            ),
          ],
        ),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kCardBorder.withOpacity(0.3)
      ..strokeWidth = 1.0;
    const step = 40.0;
    for (double i = 0; i <= size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i <= size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EyePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kNeonBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4.0);

    final path = Path();
    path.moveTo(0, size.height / 2);
    path.quadraticBezierTo(
        size.width / 2, 0, size.width, size.height / 2);
    path.quadraticBezierTo(
        size.width / 2, size.height, 0, size.height / 2);

    canvas.drawPath(path, paint);

    final innerPaint = Paint()
      ..color = kNeonBlue
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), 15, innerPaint);

    final glowPaint = Paint()
      ..color = kNeonBlue.withOpacity(0.5)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15.0);
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), 25, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 2
// ─────────────────────────────────────────────────────────────────────────────
class _PageTwo extends StatelessWidget {
  const _PageTwo();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Parallax glyph
        const Positioned(
          top: 100,
          right: -20,
          child: Opacity(
            opacity: 0.04,
            child: Text('🎯', style: TextStyle(fontSize: 120)),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard('Strength', Icons.fitness_center),
                _buildStatCard('Endurance', Icons.directions_run),
                _buildStatCard('Discipline', Icons.self_improvement),
              ],
            ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1, end: 0),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'COMPLETE QUESTS. GAIN POWER.',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 20,
                    color: kTextPrimary,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(
                'Every workout, every habit unlocks a stat upgrade. Watch yourself evolve.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: kTextSecondary,
                    ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 600.ms),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, IconData icon) {
    return Container(
      width: 100,
      height: 120,
      decoration: BoxDecoration(
        color: kBgCard.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kCardBorder),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: kNeonViolet, size: 28),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: kTextSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  '???',
                  style: TextStyle(
                    fontSize: 18,
                    color: kTextPrimary,
                    fontFamily: 'Orbitron',
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(Icons.lock, color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 3
// ─────────────────────────────────────────────────────────────────────────────
class _PageThree extends StatelessWidget {
  const _PageThree();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          bottom: 120,
          left: -20,
          child: Opacity(
            opacity: 0.04,
            child: Text('💎', style: TextStyle(fontSize: 120)),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'XP',
                    style: TextStyle(
                      color: kNeonBlue,
                      fontFamily: 'Orbitron',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    height: 12,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: kCardBorder,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: kNeonBlue,
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: kNeonBlue.withOpacity(0.5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ).animate().scaleX(
                                begin: 0,
                                end: 1,
                                duration: 1500.ms,
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.centerLeft,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'YOUR AWAKENING BEGINS NOW',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: 20,
                    color: kTextPrimary,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 500.ms),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(
                'Rise through the ranks. Novice to Transcendent.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: kTextSecondary,
                    ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 700.ms),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 4 — Name Input
// ─────────────────────────────────────────────────────────────────────────────
class _PageFourNameInput extends StatelessWidget {
  final TextEditingController controller;
  const _PageFourNameInput({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          top: 90,
          right: 20,
          child: Opacity(
            opacity: 0.04,
            child: Text('👤', style: TextStyle(fontSize: 120)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'WHAT IS YOUR NAME?',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: 22,
                      color: kTextPrimary,
                    ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 600.ms),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Every Hunter needs a name. Enter yours.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: kTextSecondary,
                    ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 600.ms, delay: 200.ms),
              const SizedBox(height: AppSpacing.xl),
              TextField(
                controller: controller,
                style: const TextStyle(
                  color: kTextPrimary,
                  fontFamily: 'Orbitron',
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
                cursorColor: kNeonBlue,
                decoration: InputDecoration(
                  hintText: 'ENTER NAME',
                  hintStyle: const TextStyle(
                      color: kTextSecondary, fontFamily: 'Orbitron', fontSize: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kCardBorder, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kNeonBlue, width: 2),
                  ),
                  filled: true,
                  fillColor: kBgCard,
                ),
              ).animate().fadeIn(duration: 500.ms, delay: 400.ms).slideY(
                    begin: 0.2,
                    end: 0,
                  ),
              // Extra space so button doesn't overlap keyboard
              const SizedBox(height: 130),
            ],
          ),
        ),
      ],
    );
  }
}
