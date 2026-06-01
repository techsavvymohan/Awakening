import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/missions/missions_screen.dart';
import '../../features/stats/stats_screen.dart';
import '../../features/wealth/wealth_screen.dart';
import '../../features/achievements/achievements_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../shared/widgets/main_shell.dart';

/// null = not yet determined, true = complete, false = not complete
final onboardingStatusProvider = StateProvider<bool?>((ref) => null);

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

// ─────────────────────────────────────────────────────────────────────────────
// Shared transition builders
// ─────────────────────────────────────────────────────────────────────────────
CustomTransitionPage<void> _shellPage({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Router
// ─────────────────────────────────────────────────────────────────────────────
final routerProvider = Provider<GoRouter>((ref) {
  final onboardingStatus = ref.watch(onboardingStatusProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: _OnboardingStatusListenable(ref),
    redirect: (context, state) async {
      final loc = state.matchedLocation;

      if (loc == '/splash') return null;
      if (onboardingStatus == null) return '/splash';

      if (!onboardingStatus) {
        if (loc.startsWith('/home') || loc == '/') return '/onboarding';
        return null;
      }

      if (loc == '/onboarding' || loc == '/') return '/home/dashboard';

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: OnboardingScreen(),
        ),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        pageBuilder: (context, state, child) => NoTransitionPage(
          child: MainShell(child: child),
        ),
        routes: [
          GoRoute(
            path: '/home/dashboard',
            pageBuilder: (context, state) =>
                _shellPage(child: const DashboardScreen(), state: state),
          ),
          GoRoute(
            path: '/home/missions',
            pageBuilder: (context, state) =>
                _shellPage(child: const MissionsScreen(), state: state),
          ),
          GoRoute(
            path: '/home/stats',
            pageBuilder: (context, state) =>
                _shellPage(child: const StatsScreen(), state: state),
          ),
          GoRoute(
            path: '/home/wealth',
            pageBuilder: (context, state) =>
                _shellPage(child: const WealthScreen(), state: state),
          ),
          GoRoute(
            path: '/home/achievements',
            pageBuilder: (context, state) =>
                _shellPage(child: const AchievementsScreen(), state: state),
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ProfileScreen(),
          transitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity:
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                  parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            ),
          ),
        ),
      ),
    ],
  );
});

class _OnboardingStatusListenable extends ChangeNotifier {
  _OnboardingStatusListenable(ProviderRef ref) {
    ref.listen<bool?>(onboardingStatusProvider, (_, __) {
      notifyListeners();
    });
  }
}
