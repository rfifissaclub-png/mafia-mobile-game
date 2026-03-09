import 'phase.dart';
import 'player.dart';
import 'camp.dart';

/// État immutable d’une partie. Mis à jour uniquement par réduction d’événements.
class GameState {
  const GameState({
    this.phase = GamePhase.lobby,
    this.players = const [],
    this.phaseEndTime,
    this.nightNumber = 0,
    this.dayNumber = 0,
    this.eliminatedPlayerIds = const [],
    this.votes = const {},
    this.winnerCamp,
    this.rolesRevealed = const {},
    this.environmentEventId,
    this.summary,
  });

  final GamePhase phase;
  final List<Player> players;
  final DateTime? phaseEndTime;
  final int nightNumber;
  final int dayNumber;
  final List<String> eliminatedPlayerIds;
  /// Pour la phase vote : playerId -> targetId? (null = abstention).
  final Map<String, String?> votes;
  final Camp? winnerCamp;
  /// playerId -> roleId (révélé à l’élimination ou en game over).
  final Map<String, String> rolesRevealed;
  final String? environmentEventId;
  final GameSummary? summary;

  List<Player> get alivePlayers =>
      players.where((p) => p.isAlive && !eliminatedPlayerIds.contains(p.id)).toList();

  List<Player> get deadPlayers =>
      players.where((p) => eliminatedPlayerIds.contains(p.id)).toList();

  Player? playerById(String id) {
    try {
      return players.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  GameState copyWith({
    GamePhase? phase,
    List<Player>? players,
    DateTime? phaseEndTime,
    int? nightNumber,
    int? dayNumber,
    List<String>? eliminatedPlayerIds,
    Map<String, String?>? votes,
    Camp? winnerCamp,
    Map<String, String>? rolesRevealed,
    String? environmentEventId,
    GameSummary? summary,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      players: players ?? this.players,
      phaseEndTime: phaseEndTime ?? this.phaseEndTime,
      nightNumber: nightNumber ?? this.nightNumber,
      dayNumber: dayNumber ?? this.dayNumber,
      eliminatedPlayerIds: eliminatedPlayerIds ?? this.eliminatedPlayerIds,
      votes: votes ?? this.votes,
      winnerCamp: winnerCamp ?? this.winnerCamp,
      rolesRevealed: rolesRevealed ?? this.rolesRevealed,
      environmentEventId: environmentEventId ?? this.environmentEventId,
      summary: summary ?? this.summary,
    );
  }
}

/// Résumé de fin de partie (stats, récompenses).
class GameSummary {
  const GameSummary({
    this.durationSeconds,
    this.eliminationsByPhase,
    this.rolesRevealed = const {},
  });

  final int? durationSeconds;
  final Map<String, String>? eliminationsByPhase;
  final Map<String, String> rolesRevealed;
}
