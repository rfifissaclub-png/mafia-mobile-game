import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_stats_state.dart';

const String _keyGamesPlayed = 'stats_games_played';
const String _keyWinsVillage = 'stats_wins_village';
const String _keyWinsMafia = 'stats_wins_mafia';
const String _keyWinsJoker = 'stats_wins_joker';
const String _keyUnlockedAchievements = 'stats_unlocked_achievements';
const String _keyRolesPlayedCounts = 'stats_roles_played_counts';

Future<GameStatsState> loadGameStats() async {
  final prefs = await SharedPreferences.getInstance();
  final gamesPlayed = prefs.getInt(_keyGamesPlayed) ?? 0;
  final winsVillage = prefs.getInt(_keyWinsVillage) ?? 0;
  final winsMafia = prefs.getInt(_keyWinsMafia) ?? 0;
  final winsJoker = prefs.getInt(_keyWinsJoker) ?? 0;
  final unlockedJson = prefs.getString(_keyUnlockedAchievements);
  List<String> unlocked = [];
  if (unlockedJson != null) {
    try {
      final list = jsonDecode(unlockedJson) as List<dynamic>?;
      if (list != null) unlocked = list.map((e) => e.toString()).toList();
    } catch (_) {}
  }
  final rolesJson = prefs.getString(_keyRolesPlayedCounts);
  Map<String, int> rolesCounts = {};
  if (rolesJson != null) {
    try {
      final map = jsonDecode(rolesJson) as Map<String, dynamic>?;
      if (map != null) {
        for (final e in map.entries) {
          final v = e.value;
          if (v is int) rolesCounts[e.key] = v;
        }
      }
    } catch (_) {}
  }
  return GameStatsState(
    gamesPlayed: gamesPlayed,
    winsVillage: winsVillage,
    winsMafia: winsMafia,
    winsJoker: winsJoker,
    unlockedAchievementIds: unlocked,
    rolesPlayedCounts: rolesCounts,
  );
}

Future<void> saveGameStats(GameStatsState state) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(_keyGamesPlayed, state.gamesPlayed);
  await prefs.setInt(_keyWinsVillage, state.winsVillage);
  await prefs.setInt(_keyWinsMafia, state.winsMafia);
  await prefs.setInt(_keyWinsJoker, state.winsJoker);
  await prefs.setString(_keyUnlockedAchievements, jsonEncode(state.unlockedAchievementIds));
  await prefs.setString(_keyRolesPlayedCounts, jsonEncode(state.rolesPlayedCounts));
}
