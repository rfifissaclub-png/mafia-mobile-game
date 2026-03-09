import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../achievements/achievement_definitions.dart';
import 'game_stats_state.dart';
import 'stats_prefs.dart';

final gameStatsProvider = AsyncNotifierProvider<GameStatsNotifier, GameStatsState>(GameStatsNotifier.new);

class GameStatsNotifier extends AsyncNotifier<GameStatsState> {
  @override
  Future<GameStatsState> build() async => loadGameStats();

  Future<void> recordGameEnd({
    required String winnerCamp,
    String? myRoleId,
  }) async {
    final current = state.valueOrNull ?? const GameStatsState();
    int gamesPlayed = current.gamesPlayed + 1;
    int winsVillage = current.winsVillage;
    int winsMafia = current.winsMafia;
    int winsJoker = current.winsJoker;
    Map<String, int> rolesCounts = Map.from(current.rolesPlayedCounts);
    if (myRoleId != null && myRoleId.isNotEmpty) {
      rolesCounts[myRoleId] = (rolesCounts[myRoleId] ?? 0) + 1;
    }
    if (winnerCamp == 'village') {
      winsVillage++;
    } else if (winnerCamp == 'mafia') {
      winsMafia++;
    } else if (winnerCamp == 'joker') {
      winsJoker++;
    }
    final next = current.copyWith(
      gamesPlayed: gamesPlayed,
      winsVillage: winsVillage,
      winsMafia: winsMafia,
      winsJoker: winsJoker,
      rolesPlayedCounts: rolesCounts,
    );
    state = AsyncData(next);
    await saveGameStats(next);
  }
}

/// Retourne true si l'achievement est débloqué selon les stats.
bool isAchievementUnlocked(AchievementDefinition def, GameStatsState stats) {
  if (stats.unlockedAchievementIds.contains(def.id)) return true;
  switch (def.conditionType) {
    case 'games_played':
      return stats.gamesPlayed >= (def.conditionValue ?? 0);
    case 'wins_village':
      return stats.winsVillage >= (def.conditionValue ?? 0);
    case 'wins_mafia':
      return stats.winsMafia >= (def.conditionValue ?? 0);
    case 'wins_joker':
      return stats.winsJoker >= (def.conditionValue ?? 0);
    case 'wins_any':
      return stats.totalWins >= (def.conditionValue ?? 0);
    case 'role_played':
      final roleId = def.conditionRoleId;
      if (roleId == null) return false;
      return (stats.rolesPlayedCounts[roleId] ?? 0) >= (def.conditionValue ?? 1);
    default:
      return false;
  }
}
