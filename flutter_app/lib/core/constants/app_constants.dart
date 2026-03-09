/// Constantes globales — MAFIA: SECRET SOCIETY
abstract final class AppConstants {
  AppConstants._();

  // Routes (noms pour go_router)
  static const String routeSplash = 'splash';
  static const String routeOnboarding = 'onboarding';
  static const String routeLogin = 'login';
  static const String routeHome = 'home';
  static const String routeLocalDiscovery = 'local-discovery';
  static const String routeOnline = 'online';
  static const String routeLobby = 'lobby';
  static const String routeCountdown = 'countdown';
  static const String routeGameNight = 'game-night';
  static const String routeGameDay = 'game-day';
  static const String routeVote = 'vote';
  static const String routeElimination = 'elimination';
  static const String routeEnvironmentEvent = 'environment-event';
  static const String routeGameOver = 'game-over';
  static const String routeProfile = 'profile';
  static const String routeLeaderboard = 'leaderboard';
  static const String routeShop = 'shop';
  static const String routeSettings = 'settings';
  static const String routeStats = 'stats';
  static const String routeAchievements = 'achievements';
  static const String routeHowToPlay = 'how-to-play';

  // Durées
  static const Duration splashDuration = Duration(milliseconds: 3800);
  static const Duration pageTransitionDuration = Duration(milliseconds: 350);
  static const Duration countdownStepDuration = Duration(seconds: 1);
  static const int countdownSteps = 3;
}
