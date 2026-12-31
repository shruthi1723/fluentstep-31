import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/auth_screen.dart';
import '../screens/call_simulation_screen.dart';
import '../screens/easy_onset_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/practice_plan_screen.dart';
import '../screens/practice_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/reading_screen.dart';
import '../screens/recorder_screen.dart';
import '../screens/slow_speech_screen.dart';
import '../screens/splash_screen.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const auth = '/auth';
  static const home = '/home';
  static const practice = '/practice';
  static const reading = '/reading';
  static const easyOnset = '/easy-onset';
  static const slowSpeech = '/slow-speech';
  static const recorder = '/recorder';
  static const calls = '/calls';
  static const plans = '/plans';
  static const progress = '/progress';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const guide = '/profile/guide';
}

CustomTransitionPage<void> _fadeSlidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.auth,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const AuthScreen()),
      ),
      GoRoute(
        path: AppRoutes.reading,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const ReadingScreen()),
      ),
      GoRoute(
        path: AppRoutes.easyOnset,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const EasyOnsetScreen()),
      ),
      GoRoute(
        path: AppRoutes.slowSpeech,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const SlowSpeechScreen()),
      ),
      GoRoute(
        path: AppRoutes.recorder,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const RecorderScreen()),
      ),
      GoRoute(
        path: AppRoutes.calls,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const CallSimulationScreen()),
      ),
      GoRoute(
        path: AppRoutes.plans,
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const PracticePlanScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.practice,
                builder: (context, state) => const PracticeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    pageBuilder: (context, state) =>
                        _fadeSlidePage(state, const EditProfileScreen()),
                  ),
                  GoRoute(
                    path: 'guide',
                    pageBuilder: (context, state) =>
                        _fadeSlidePage(state, const GuideScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _AppShellScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _AppShellScaffold({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_lesson_outlined),
            selectedIcon: Icon(Icons.play_lesson),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
