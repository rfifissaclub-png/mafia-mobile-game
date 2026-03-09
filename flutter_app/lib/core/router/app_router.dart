import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/splash/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/local_discovery/presentation/local_discovery_screen.dart';
import '../../features/online/presentation/online_screen.dart';
import '../../features/lobby/presentation/lobby_screen.dart';
import '../../features/game/presentation/countdown_screen.dart';
import '../../features/game/presentation/night_screen.dart';
import '../../features/game/presentation/day_screen.dart';
import '../../features/game/presentation/vote_screen.dart';
import '../../features/game/presentation/elimination_screen.dart';
import '../../features/game/presentation/environment_event_screen.dart';
import '../../features/game/presentation/game_over_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/leaderboard_screen.dart';
import '../../features/profile/presentation/settings_screen.dart';
import '../../features/profile/presentation/stats_screen.dart';
import '../../features/profile/presentation/achievements_screen.dart';
import '../../features/profile/presentation/how_to_play_screen.dart';
import '../../features/shop/presentation/shop_screen.dart';

import '../constants/app_constants.dart';
import '../game_session/game_session_provider.dart';
import '../game_session/game_session_state.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

String? _pathForPhase(String phase, GameSessionState session) {
  switch (phase) {
    case 'countdown':
      return '/${AppConstants.routeCountdown}';
    case 'night':
      return '/${AppConstants.routeGameNight}';
    case 'day_discussion':
      return '/${AppConstants.routeGameDay}';
    case 'vote':
      return '/${AppConstants.routeVote}';
    case 'environment_event':
    case 'environmentEvent':
      return '/${AppConstants.routeEnvironmentEvent}';
    case 'elimination':
      final e = session.lastElimination;
      if (e != null) {
        return '/${AppConstants.routeElimination}?name=${Uri.encodeComponent(e.targetName)}&role=${Uri.encodeComponent(e.roleRevealed)}';
      }
      return '/${AppConstants.routeElimination}';
    case 'game_over':
      return '/${AppConstants.routeGameOver}?winner=${Uri.encodeComponent(session.winnerCamp ?? 'village')}';
    default:
      return null;
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(gameSessionRefreshProvider);
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/${AppConstants.routeSplash}',
    debugLogDiagnostics: true,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final session = ref.read(gameSessionProvider);
      final path = state.uri.path;
      final inGame = path.contains(AppConstants.routeLobby) ||
          path.contains(AppConstants.routeCountdown) ||
          path.contains(AppConstants.routeGameNight) ||
          path.contains(AppConstants.routeGameDay) ||
          path.contains(AppConstants.routeVote) ||
          path.contains(AppConstants.routeElimination) ||
          path.contains(AppConstants.routeEnvironmentEvent) ||
          path.contains(AppConstants.routeGameOver);
      if (!inGame || session.phase == null) return null;
      final desired = _pathForPhase(session.phase!, session);
      if (desired != null) {
        final desiredPath = desired.split('?').first;
        if (!path.startsWith(desiredPath)) return desired;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/${AppConstants.routeSplash}',
        name: AppConstants.routeSplash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeOnboarding}',
        name: AppConstants.routeOnboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeLogin}',
        name: AppConstants.routeLogin,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeHome}',
        name: AppConstants.routeHome,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeLocalDiscovery}',
        name: AppConstants.routeLocalDiscovery,
        builder: (_, __) => const LocalDiscoveryScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeOnline}',
        name: AppConstants.routeOnline,
        builder: (_, __) => const OnlineScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeLobby}',
        name: AppConstants.routeLobby,
        builder: (_, state) {
          final roomId = state.uri.queryParameters['roomId'] ?? '';
          final isHost = state.uri.queryParameters['host'] == 'true';
          final serverUrl = state.uri.queryParameters['serverUrl'];
          return LobbyScreen(roomId: roomId, isHost: isHost, serverUrl: serverUrl);
        },
      ),
      GoRoute(
        path: '/${AppConstants.routeCountdown}',
        name: AppConstants.routeCountdown,
        builder: (_, __) => const CountdownScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeGameNight}',
        name: AppConstants.routeGameNight,
        builder: (_, __) => const NightScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeGameDay}',
        name: AppConstants.routeGameDay,
        builder: (_, __) => const DayScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeVote}',
        name: AppConstants.routeVote,
        builder: (_, __) => const VoteScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeElimination}',
        name: AppConstants.routeElimination,
        builder: (_, state) {
          final targetName = state.uri.queryParameters['name'] ?? 'Joueur';
          final roleName = state.uri.queryParameters['role'] ?? 'Citoyen';
          return EliminationScreen(targetName: targetName, roleRevealed: roleName);
        },
      ),
      GoRoute(
        path: '/${AppConstants.routeEnvironmentEvent}',
        name: AppConstants.routeEnvironmentEvent,
        builder: (_, __) => const EnvironmentEventScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeGameOver}',
        name: AppConstants.routeGameOver,
        builder: (_, state) {
          final winner = state.uri.queryParameters['winner'] ?? 'village';
          return GameOverScreen(winnerCamp: winner);
        },
      ),
      GoRoute(
        path: '/${AppConstants.routeProfile}',
        name: AppConstants.routeProfile,
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeLeaderboard}',
        name: AppConstants.routeLeaderboard,
        builder: (_, __) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeShop}',
        name: AppConstants.routeShop,
        builder: (_, __) => const ShopScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeSettings}',
        name: AppConstants.routeSettings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeStats}',
        name: AppConstants.routeStats,
        builder: (_, __) => const StatsScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeAchievements}',
        name: AppConstants.routeAchievements,
        builder: (_, __) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/${AppConstants.routeHowToPlay}',
        name: AppConstants.routeHowToPlay,
        builder: (_, __) => const HowToPlayScreen(),
      ),
    ],
  );
});
