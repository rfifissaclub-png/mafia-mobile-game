/// Noms des événements Socket.IO et types de payload (alignés avec le backend).
abstract final class SocketEvents {
  SocketEvents._();

  // Client → Server
  static const String createRoom = 'create_room';
  static const String joinRoom = 'join_room';
  static const String leaveRoom = 'leave_room';
  static const String startGame = 'start_game';
  static const String nightAction = 'night_action';
  static const String vote = 'vote';

  // Server → Client
  static const String roomJoined = 'room_joined';
  static const String playerJoined = 'player_joined';
  static const String playerLeft = 'player_left';
  static const String gameStarting = 'game_starting';
  static const String phaseChanged = 'phase_changed';
  static const String roleAssigned = 'role_assigned';
  static const String voteRequest = 'vote_request';
  static const String voteResult = 'vote_result';
  static const String elimination = 'elimination';
  static const String gameOver = 'game_over';
  static const String actionResult = 'action_result';
  static const String gameStateSync = 'game_state_sync';
  static const String roomClosed = 'room_closed';
  static const String error = 'error';
  static const String missionAssigned = 'mission_assigned';
  static const String missionCompleted = 'mission_completed';
  static const String nightEvent = 'night_event';
  static const String mafiaChat = 'mafia_chat';
  static const String roleEvolved = 'role_evolved';
  // Alliances secrètes
  static const String allianceInvite = 'alliance_invite';
  static const String allianceAccept = 'alliance_accept';
  static const String allianceChat = 'alliance_chat';
  static const String allianceUpdate = 'alliance_update';
  static const String missionProgress = 'mission_progress';
}

/// Payload reçu pour game_state_sync (reconnexion).
class GameStateSyncPayload {
  const GameStateSyncPayload({
    required this.stateVersion,
    required this.fullState,
  });

  final int stateVersion;
  final Map<String, dynamic> fullState;

  factory GameStateSyncPayload.fromJson(Map<String, dynamic> json) {
    return GameStateSyncPayload(
      stateVersion: (json['stateVersion'] as num?)?.toInt() ?? 0,
      fullState: (json['fullState'] as Map<String, dynamic>?) ?? {},
    );
  }
}
