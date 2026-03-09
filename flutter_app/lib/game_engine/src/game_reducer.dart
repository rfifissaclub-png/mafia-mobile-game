import 'models/game_state.dart';
import 'models/player.dart';
import 'models/phase.dart';
import 'events/game_event.dart';

/// Réduit l’état du jeu à partir d’un événement. Logique pure, immuable.
GameState reduceGameState(GameState state, GameEvent event) {
  return switch (event) {
    PhaseChangedEvent e => state.copyWith(
          phase: e.phase,
          phaseEndTime: e.endTime,
        ),
    RoleAssignedEvent e => _applyRoleAssigned(state, e),
    NightActionEvent _ => state, // Côté client on ne modifie pas l’état (serveur fait la résolution)
    VoteSubmittedEvent e => state.copyWith(
          votes: {...state.votes, e.playerId: e.targetId},
        ),
    EliminationEvent e => state.copyWith(
          eliminatedPlayerIds: [...state.eliminatedPlayerIds, e.targetId],
          rolesRevealed: {...state.rolesRevealed, e.targetId: e.roleRevealed},
        ),
    GameOverEvent e => state.copyWith(
          phase: GamePhase.gameOver,
          winnerCamp: e.winnerCamp,
          rolesRevealed: e.rolesRevealed.isNotEmpty ? e.rolesRevealed : state.rolesRevealed,
          summary: e.summary != null
              ? GameSummary(
                  durationSeconds: e.summary!.durationSeconds,
                  rolesRevealed: e.summary!.rolesRevealed,
                )
              : state.summary,
        ),
    EnvironmentEvent e => state.copyWith(
          environmentEventId: e.eventId,
        ),
    PlayerJoinedEvent e => state.copyWith(
          players: [
            ...state.players,
            Player(id: e.playerId, name: e.name, isHost: e.isHost),
          ],
        ),
    PlayerLeftEvent e => state.copyWith(
          players: state.players.where((p) => p.id != e.playerId).toList(),
        ),
  };
}

GameState _applyRoleAssigned(GameState state, RoleAssignedEvent e) {
  final idx = state.players.indexWhere((p) => p.id == e.playerId);
  if (idx < 0) return state;
  final updated = state.players.toList();
  updated[idx] = updated[idx].copyWith(roleId: e.roleId);
  return state.copyWith(players: updated);
}
