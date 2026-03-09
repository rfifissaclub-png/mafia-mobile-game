/// Configuration de l’API backend (REST). À remplacer par .env ou flavour en prod.
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'http://localhost:3000');

  /// App ID Agora (Console Agora). Requis pour le voice chat.
  static const String agoraAppId = String.fromEnvironment('AGORA_APP_ID', defaultValue: '');

  static String get leaderboardUrl => '$baseUrl/leaderboard';
  static String matchHistoryUrl(String userId) => '$baseUrl/leaderboard/history/$userId';
  static String get profileUrl => '$baseUrl/profile';
}
