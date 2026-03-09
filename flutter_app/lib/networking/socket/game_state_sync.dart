import '../../game_engine/game_engine.dart';

/// Construit un [GameState] à partir du payload fullState reçu lors d'un game_state_sync (reconnexion).
GameState gameStateFromSyncPayload(Map<String, dynamic> fullState) {
  final phaseStr = fullState['phase'] as String?;
  final phase = GamePhase.fromId(phaseStr ?? '') ?? GamePhase.lobby;

  final playersList = fullState['players'] as List<dynamic>? ?? [];
  final players = playersList.map((e) {
    final m = e as Map<String, dynamic>;
    return Player(
      id: m['id'] as String? ?? '',
      name: m['name'] as String? ?? '',
      roleId: m['roleId'] as String?,
      isAlive: m['isAlive'] as bool? ?? true,
      isHost: m['isHost'] as bool? ?? false,
    );
  }).toList();

  final phaseEndAt = fullState['phaseEndAt'] as num?;
  final eliminatedIds = (fullState['eliminatedIds'] as List<dynamic>?)?.cast<String>() ?? [];
  final rolesRevealed = (fullState['rolesRevealed'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v?.toString() ?? '')) ?? {};
  final votes = (fullState['votes'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as String?)) ?? {};

  return GameState(
    phase: phase,
    players: players,
    phaseEndTime: phaseEndAt != null ? DateTime.fromMillisecondsSinceEpoch(phaseEndAt.toInt()) : null,
    nightNumber: (fullState['nightNumber'] as num?)?.toInt() ?? 0,
    dayNumber: (fullState['dayNumber'] as num?)?.toInt() ?? 0,
    eliminatedPlayerIds: eliminatedIds,
    votes: votes,
    rolesRevealed: rolesRevealed,
  );
}
