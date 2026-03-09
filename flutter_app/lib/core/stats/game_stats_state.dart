/// Statistiques de jeu persistées localement (parties, victoires par camp).
class GameStatsState {
  const GameStatsState({
    this.gamesPlayed = 0,
    this.winsVillage = 0,
    this.winsMafia = 0,
    this.winsJoker = 0,
    this.unlockedAchievementIds = const [],
    this.rolesPlayedCounts = const {},
  });

  final int gamesPlayed;
  final int winsVillage;
  final int winsMafia;
  final int winsJoker;
  final List<String> unlockedAchievementIds;
  /// Nombre de parties jouées par rôle (roleId -> count).
  final Map<String, int> rolesPlayedCounts;

  int get totalWins => winsVillage + winsMafia + winsJoker;
  double get winRate => gamesPlayed > 0 ? totalWins / gamesPlayed : 0.0;

  GameStatsState copyWith({
    int? gamesPlayed,
    int? winsVillage,
    int? winsMafia,
    int? winsJoker,
    List<String>? unlockedAchievementIds,
    Map<String, int>? rolesPlayedCounts,
  }) {
    return GameStatsState(
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      winsVillage: winsVillage ?? this.winsVillage,
      winsMafia: winsMafia ?? this.winsMafia,
      winsJoker: winsJoker ?? this.winsJoker,
      unlockedAchievementIds: unlockedAchievementIds ?? this.unlockedAchievementIds,
      rolesPlayedCounts: rolesPlayedCounts ?? this.rolesPlayedCounts,
    );
  }
}
