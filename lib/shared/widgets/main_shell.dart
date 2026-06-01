import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/platform_utils.dart';
import '../../core/models/user_model.dart';
import '../../core/providers/user_provider.dart';
import '../../core/providers/coach_provider.dart';
import '../../core/services/coach_update_service.dart';
import '../animations/level_up_overlay.dart';
import '../animations/xp_gain_animation.dart';
import '../animations/stat_increase_animation.dart';
import 'system_notification_banner.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Global Overlay Controller
// ─────────────────────────────────────────────────────────────────────────────
class GlobalOverlayController {
  BuildContext? _context;

  void attach(BuildContext context) {
    _context = context;
  }

  void showLevelUpOverlay(int level, String rank, {String? previousRank}) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;
    LevelUpOverlay.show(ctx, newLevel: level, newRank: rank,
        previousRank: previousRank);
  }

  void showXPGain(int amount, {Offset position = const Offset(200, 400)}) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;
    XpGainAnimation.show(ctx, xpAmount: amount, position: position);
  }

  void showStatIncrease(String stat, int amount) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;
    StatIncreaseAnimation.show(ctx, statName: stat, gainAmount: amount);
  }

  void showQuestCleared() {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;
    SystemNotificationBanner.show(
      ctx,
      notification: const SystemNotification(
        icon: '⚡',
        title: 'QUEST CLEARED',
        subtitle: 'XP and stat rewards applied.',
      ),
    );
  }

  void showSystemNotification(SystemNotification notification) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;
    SystemNotificationBanner.show(ctx, notification: notification);
  }
}

final globalOverlayControllerProvider =
    Provider<GlobalOverlayController>((ref) => GlobalOverlayController());

// ─────────────────────────────────────────────────────────────────────────────
// Nav item model
// ─────────────────────────────────────────────────────────────────────────────
class _NavItem {
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool premiumOnly;

  const _NavItem({
    required this.path,
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.premiumOnly = false,
  });
}

const _navItems = [
  _NavItem(
    path: '/home/dashboard',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'Home',
  ),
  _NavItem(
    path: '/home/missions',
    icon: Icons.assignment_outlined,
    activeIcon: Icons.assignment,
    label: 'Missions',
  ),
  _NavItem(
    path: '/home/stats',
    icon: Icons.bar_chart_outlined,
    activeIcon: Icons.bar_chart,
    label: 'Stats',
  ),
  _NavItem(
    path: '/home/wealth',
    icon: Icons.diamond_outlined,
    activeIcon: Icons.diamond,
    label: 'Wealth',
    premiumOnly: true,
  ),
  _NavItem(
    path: '/home/achievements',
    icon: Icons.emoji_events_outlined,
    activeIcon: Icons.emoji_events,
    label: 'Awards',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Main Shell
// ─────────────────────────────────────────────────────────────────────────────
class MainShell extends ConsumerStatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _previousLevel = 1;
  String _previousRank = 'Novice';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(globalOverlayControllerProvider).attach(context);

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        final dailyMessage = ref.read(dailyQuestAnnouncementProvider);
        ref.read(globalOverlayControllerProvider).showSystemNotification(
          SystemNotification(
            icon: '⚡',
            title: 'DAILY QUEST AVAILABLE',
            subtitle: dailyMessage,
          ),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    ref.listen<UserModel>(userProvider, (previous, next) {
      if (previous == null) return;
      if (next.level > _previousLevel) {
        ref.read(coachMessageProvider.notifier).updateWithContext(
              CoachUpdateService.createLevelUpContext(
                next,
                _previousLevel,
                next.level,
              ),
            );
        final controller = ref.read(globalOverlayControllerProvider);
        controller.showLevelUpOverlay(
          next.level,
          next.rank,
          previousRank: _previousRank,
        );
        if (next.streakDays >= 3) {
          Future.delayed(const Duration(milliseconds: 3500), () {
            if (!mounted) return;
            controller.showSystemNotification(
              const SystemNotification(
                icon: '🔥',
                title: 'STREAK BONUS ACTIVATED',
                subtitle: '+10% XP on all quests today.',
              ),
            );
          });
        }
      }
      _previousLevel = next.level;
      _previousRank = next.rank;
    });

    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = _indexForLocation(location);

    return Scaffold(
      backgroundColor: kBgPrimary,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context, user),
      body: widget.child,
      bottomNavigationBar: _buildBottomNav(context, currentIndex, user.isPremium),
    );
  }

  int _indexForLocation(String location) {
    for (int i = 0; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].path)) return i;
    }
    return 0;
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, UserModel user) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 16,
      title: const Text(
        'AWAKENING',
        style: TextStyle(
          fontFamily: 'Orbitron',
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: kNeonBlue,
          letterSpacing: 3,
          shadows: [Shadow(color: kNeonBlue, blurRadius: 8)],
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            final hiddenMessage = ref.read(hiddenQuestMessageProvider);
            ref.read(globalOverlayControllerProvider).showSystemNotification(
              SystemNotification(
                icon: '👁️',
                title: 'HIDDEN QUEST DETECTED',
                subtitle: hiddenMessage,
              ),
            );
          },
          icon: const Icon(Icons.notifications_outlined,
              color: kTextSecondary, size: 22),
        ),
        GestureDetector(
          onTap: () => context.push('/profile'),
          child: Container(
            margin: const EdgeInsets.only(right: 16),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [kNeonBlue, kNeonViolet]),
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration:
                  const BoxDecoration(color: kBgCard, shape: BoxShape.circle),
              child: const Icon(Icons.person, color: kTextPrimary, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav(
      BuildContext context, int currentIndex, bool isPremium) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: PlatformUtils.bottomNavHeight(context),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: kBgSecondary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Shimmer shimmer top line
          Container(height: 1, color: Colors.transparent)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .shimmer(
                  duration: 2500.ms,
                  color: kNeonBlue.withOpacity(0.4)),
          Expanded(
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_navItems.length, (i) {
                  final item = _navItems[i];
                  final isActive = i == currentIndex;
                  final isLocked = item.premiumOnly && !isPremium;

                  return _NavButton(
                    item: item,
                    isActive: isActive,
                    isLocked: isLocked,
                    onTap: () => context.go(item.path),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual Nav Button
// ─────────────────────────────────────────────────────────────────────────────
class _NavButton extends StatefulWidget {
  final _NavItem item;
  final bool isActive;
  final bool isLocked;
  final VoidCallback onTap;

  const _NavButton({
    required this.item,
    required this.isActive,
    required this.isLocked,
    required this.onTap,
  });

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _tapCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _tapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween(begin: 1.0, end: 0.85)
        .animate(CurvedAnimation(parent: _tapCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    super.dispose();
  }

  void _handleTap() async {
    HapticFeedback.selectionClick();
    await _tapCtrl.forward();
    await _tapCtrl.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (context, child) =>
            Transform.scale(scale: _scaleAnim.value, child: child),
        child: SizedBox(
          width: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  if (widget.isActive)
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(shape: BoxShape.circle),
                    )
                        .animate(
                            onPlay: (c) => c.repeat(reverse: true))
                        .custom(
                          duration: 1800.ms,
                          builder: (context, value, child) => Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: kNeonBlue.withOpacity(
                                      0.15 + value * 0.25),
                                  blurRadius: 10 + value * 8,
                                  spreadRadius: value * 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      widget.isActive
                          ? widget.item.activeIcon
                          : widget.item.icon,
                      key: ValueKey(widget.isActive),
                      size: widget.isActive ? 26 : 22,
                      color:
                          widget.isActive ? kNeonBlue : kTextSecondary,
                    ),
                  ),
                  if (widget.isLocked)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: kBgPrimary,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: kNeonViolet, width: 1),
                        ),
                        child: const Icon(Icons.lock,
                            color: kNeonViolet, size: 7),
                      ),
                    ),
                ],
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 200),
                firstChild: Column(
                  children: [
                    const SizedBox(height: 3),
                    Text(
                      widget.item.label,
                      style: const TextStyle(
                        fontFamily: 'Rajdhani',
                        fontSize: 10,
                        color: kNeonBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: kNeonBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                secondChild: const SizedBox(height: 18),
                crossFadeState: widget.isActive
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
