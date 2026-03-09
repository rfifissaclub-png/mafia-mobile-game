/// État de la session de jeu (salle, joueurs, phase, rôle) — synchronisé avec le serveur.
class GameSessionState {
  const GameSessionState({
    this.serverUrl,
    this.roomId,
    this.hostId,
    this.players = const [],
    this.phase,
    this.phaseEndTimeMs,
    this.myRoleId,
    this.myPlayerId,
    this.environmentEventType,
    this.eliminatedIds = const [],
    this.lastElimination,
    this.winnerCamp,
    this.isConnected = false,
    this.pendingJoin,
    this.error,
  });

  final String? serverUrl;
  final String? roomId;
  final String? hostId;
  final List<GamePlayerEntry> players;
  final String? phase; // lobby, countdown, night, day_discussion, vote, elimination, environment_event, game_over
  final int? phaseEndTimeMs;
  final String? myRoleId;
  final String? myPlayerId; // id du joueur local (pour mode spectateur)
  final String? environmentEventType; // nuit_blanche, double_vote, etc.
  final List<String> eliminatedIds;
  final EliminationInfo? lastElimination;
  final String? winnerCamp; // village, mafia, joker
  final bool isConnected;
  final PendingJoin? pendingJoin;
  final String? error;

  List<GamePlayerEntry> get alivePlayers =>
      players.where((p) => !eliminatedIds.contains(p.id)).toList();

  bool get isSpectator => myPlayerId != null && eliminatedIds.contains(myPlayerId);

  GameSessionState copyWith({
    String? serverUrl,
    String? roomId,
    String? hostId,
    List<GamePlayerEntry>? players,
    String? phase,
    int? phaseEndTimeMs,
    String? myRoleId,
    String? myPlayerId,
    String? environmentEventType,
    List<String>? eliminatedIds,
    EliminationInfo? lastElimination,
    String? winnerCamp,
    bool? isConnected,
    PendingJoin? pendingJoin,
    String? error,
  }) {
    return GameSessionState(
      serverUrl: serverUrl ?? this.serverUrl,
      roomId: roomId ?? this.roomId,
      hostId: hostId ?? this.hostId,
      players: players ?? this.players,
      phase: phase ?? this.phase,
      phaseEndTimeMs: phaseEndTimeMs ?? this.phaseEndTimeMs,
      myRoleId: myRoleId ?? this.myRoleId,
      myPlayerId: myPlayerId ?? this.myPlayerId,
      environmentEventType: environmentEventType ?? this.environmentEventType,
      eliminatedIds: eliminatedIds ?? this.eliminatedIds,
      lastElimination: lastElimination ?? this.lastElimination,
      winnerCamp: winnerCamp ?? this.winnerCamp,
      isConnected: isConnected ?? this.isConnected,
      pendingJoin: pendingJoin ?? this.pendingJoin,
      error: error ?? this.error,
    );
  }

  GameSessionState clearRoom() => copyWith(
        roomId: null,
        hostId: null,
        players: const [],
phase: null,
    phaseEndTimeMs: null,
    myRoleId: null,
    myPlayerId: null,
    environmentEventType: null,
    eliminatedIds: const [],
        lastElimination: null,
        winnerCamp: null,
        pendingJoin: null,
      );
}

class GamePlayerEntry {
  const GamePlayerEntry({
    required this.id,
    required this.name,
    this.isHost = false,
    this.isReady = true,
  });

  final String id;
  final String name;
  final bool isHost;
  final bool isReady;

  static GamePlayerEntry? fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'] as String?;
    if (id == null) return null;
    return GamePlayerEntry(
      id: id,
      name: (json['name'] as String?) ?? id,
      isHost: json['isHost'] as bool? ?? false,
      isReady: json['isReady'] as bool? ?? true,
    );
  }
}

class EliminationInfo {
  const EliminationInfo({required this.targetId, required this.targetName, required this.roleRevealed});

  final String targetId;
  final String targetName;
  final String roleRevealed;
}

class PendingJoin {
  const PendingJoin({required this.roomId, required this.isHost});
  final String roomId;
  final bool isHost;
}
