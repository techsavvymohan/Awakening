import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/providers/coach_provider.dart';

class AiCoachWidget extends ConsumerWidget {
  const AiCoachWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coachMessage = ref.watch(coachMessageProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kBgCard,
        border: const Border(
          left: BorderSide(color: kNeonViolet, width: 3),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '⚙',
                style: GoogleFonts.orbitron(fontSize: 16),
              ),
              const SizedBox(width: 8),
              Text(
                'SYSTEM GUIDE',
                style: GoogleFonts.orbitron(
                  fontSize: 11,
                  color: kNeonViolet,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            coachMessage,
            style: GoogleFonts.rajdhani(
              fontSize: 15,
              color: kTextPrimary,
              height: 1.5,
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms, curve: Curves.easeOut)
              .slideY(begin: 0.1, end: 0, duration: 600.ms),
        ],
      ),
    )
        .animate(onInit: (controller) {
          controller.repeat();
        })
        .shimmer(
          duration: 3000.ms,
          color: kNeonViolet.withOpacity(0.1),
        );
  }
}
