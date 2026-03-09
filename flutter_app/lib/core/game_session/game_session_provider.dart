import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../networking/socket/socket_events.dart';
import '../../networking/socket/socket_provider.dart';
import '../../networking/socket/socket_service.dart';
import '../auth/auth_provider.dart';
import '../config/api_config.dart';
import 'game_session_state.dart';

final gameSessionProvider = StateNotifierProvider<GameSessionNotifier, GameSessionState>((ref) {
  return GameSessionNotifier(ref);
});

/// Expose un Listenable pour que GoRouter rafraîchisse la redirect quand la session change.
final gameSessionRefreshProvider = Provider<Listenable>((ref) {
  return ref.read(gameSessionProvider.notifier).refreshListenable;
});

class GameSessionNotifier extends StateNotifier<GameSessionState> {
  GameSessionNotifier(this._ref)
      : _refreshListenable = ValueNotifier(0),
        super(const GameSessionState()) {
    _subscribeToSocket();
  }

  final Ref _ref;
  final ValueNotifier<int> _refreshListenable;
  StreamSubscription<SocketEventData>? _eventSub;
  StreamSubscription<bool>? _connectionSub;
  String? _currentServerUrl;

  Listenable get refreshListenable => _refreshListenable;

  void _notifyRefresh() {
    _refreshListenable.value++;
  }

  void _subscribeToSocket() {
    final socket = _ref.read(socketServiceProvider);
    _eventSub?.cancel();
    _eventSub = socket.events.listen(_onSocketEvent);
    _connectionSub?.cancel();
    _connectionSub = socket.connectionState.listen((connected) {
      state = state.copyWith(isConnected: connected);
      _notifyRefresh();
    });
    state = state.copyWith(isConnected: socket.isConnected);
  }

  void _onSocketEvent(SocketEventData event) {
    final payload = event.payload is Map ? event.payload as Map<String, dynamic>? : null;
    switch (event.name) {
      case SocketEvents.roomJoined:
        _onRoomJoined(payload);
        break;
      case SocketEvents.playerJoined:
        _onPlayerJoined(payload);
        break;
      case SocketEvents.playerLeft:
        _onPlayerLeft(payload);
        break;
      case SocketEvents.phaseChanged:
        _onPhaseChanged(payload);
        break;
      case SocketEvents.roleAssigned:
        _onRoleAssigned(payload);
        break;
      case SocketEvents.elimination:
        _onElimination(payload);
        break;
      case SocketEvents.gameOver:
        _onGameOver(payload);
        break;
      case SocketEvents.gameStateSync:
        _onGameStateSync(payload);
        break;
      case SocketEvents.roomClosed:
        state = state.clearRoom().copyWith(error: 'Salle fermée');
        _notifyRefresh();
        break;
      case SocketEvents.error:
        state = state.copyWith(error: payload?['message'] as String? ?? 'Erreur');
        _notifyRefresh();
        break;
      default:
        break;
    }
  }

  void _onRoomJoined(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final roomId = payload['roomId'] as String?;
    final hostId = payload['hostId'] as String?;
    final playersList = payload['players'] as List<dynamic>?;
    final players = <GamePlayerEntry>[];
    if (playersList != null) {
      for (final p in playersList) {
        final entry = GamePlayerEntry.fromJson(p is Map ? Map<String, dynamic>.from(p) : null);
        if (entry != null) players.add(entry);
      }
    }
    state = state.copyWith(
      roomId: roomId,
      hostId: hostId,
      players: players,
      phase: 'lobby',
      pendingJoin: null,
      error: null,
    );
    _notifyRefresh();
  }

  void _onPlayerJoined(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final player = GamePlayerEntry.fromJson(payload['player'] is Map ? Map<String, dynamic>.from(payload['player'] as Map) : null);
    if (player == null) return;
    final list = List<GamePlayerEntry>.from(state.players);
    if (!list.any((e) => e.id == player.id)) list.add(player);
    state = state.copyWith(players: list);
    _notifyRefresh();
  }

  void _onPlayerLeft(Map<String, dynamic>? payload) {
    final id = payload?['playerId'] as String?;
    if (id == null) return;
    state = state.copyWith(
      players: state.players.where((p) => p.id != id).toList(),
    );
    _notifyRefresh();
  }

  void _onPhaseChanged(Map<String, dynamic>? payload) {
    final phase = payload?['phase'] as String?;
    final endTime = (payload?['endTime'] as num?)?.toInt();
    final eventType = phase == 'environment_event' || phase == 'environmentEvent'
        ? (payload?['eventType'] as String? ?? payload?['eventId'] as String?)
        : null;
    state = state.copyWith(
      phase: phase,
      phaseEndTimeMs: endTime,
      environmentEventType: eventType ?? (phase == 'environment_event' || phase == 'environmentEvent' ? state.environmentEventType : null),
    );
    _notifyRefresh();
  }

  void _onRoleAssigned(Map<String, dynamic>? payload) {
    final roleId = payload?['roleId'] as String?;
    final playerId = payload?['playerId'] as String?;
    if (roleId != null || playerId != null) {
      state = state.copyWith(
        myRoleId: roleId ?? state.myRoleId,
        myPlayerId: playerId ?? state.myPlayerId,
      );
    }
    _notifyRefresh();
  }

  void _onElimination(Map<String, dynamic>? payload) {
    if (payload == null) return;
    final targetId = payload['targetId'] as String?;
    final roleRevealed = (payload['roleRevealed'] as String?) ?? 'citizen';
    if (targetId == null) return;
    String name = targetId;
    for (final p in state.players) {
      if (p.id == targetId) { name = p.name; break; }
    }
    state = state.copyWith(
      eliminatedIds: [...state.eliminatedIds, targetId],
      lastElimination: EliminationInfo(targetId: targetId, targetName: name, roleRevealed: roleRevealed),
    );
    _notifyRefresh();
  }

  void _onGameOver(Map<String, dynamic>? payload) {
    final winner = payload?['winnerCamp'] as String?;
    state = state.copyWith(winnerCamp: winner, phase: 'game_over');
    _notifyRefresh();
  }

  void _onGameStateSync(Map<String, dynamic>? payload) {
    final full = payload?['fullState'] as Map<String, dynamic>?;
    if (full == null) return;
    final phase = full['phase'] as String?;
    final roomId = full['phase'] == null ? state.roomId : (full['roomId'] as String? ?? state.roomId);
    final hostId = full['hostId'] as String?;
    final endTime = (full['phaseEndAt'] as num?)?.toInt();
    final elimIds = (full['eliminatedIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? state.eliminatedIds;
    final playersList = full['players'] as List<dynamic>?;
    final players = <GamePlayerEntry>[];
    if (playersList != null) {
      for (final p in playersList) {
        final entry = GamePlayerEntry.fromJson(p is Map ? Map<String, dynamic>.from(p) : null);
        if (entry != null) players.add(entry);
      }
    }
    String? myRole = state.myRoleId;
    String? myPlayerId = full['myPlayerId'] as String? ?? full['yourPlayerId'] as String? ?? state.myPlayerId;
    if (playersList != null) {
      for (final e in playersList) {
        final m = e is Map ? e as Map<String, dynamic> : null;
        if (m != null && m['roleId'] != null) {
          myRole = m['roleId'] as String?;
          if (myPlayerId == null && m['id'] != null) myPlayerId = m['id'] as String?;
          break;
        }
      }
    }
    state = state.copyWith(
      roomId: roomId,
      hostId: hostId,
      players: players.isEmpty ? state.players : players,
      phase: phase ?? state.phase,
      phaseEndTimeMs: endTime ?? state.phaseEndTimeMs,
      myRoleId: myRole,
      myPlayerId: myPlayerId,
      eliminatedIds: elimIds,
    );
    _notifyRefresh();
  }

  /// Connexion au serveur puis create_room ou join_room selon [roomId] et [isHost].
  Future<void> ensureConnectAndJoin({
    required String? serverUrl,
    required String roomId,
    required bool isHost,
  }) async {
    final url = serverUrl ?? ApiConfig.baseUrl;
    final auth = _ref.read(authUserProvider).value;
    final userId = auth?.userId ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
    final displayName = auth?.displayName ?? 'Joueur';
    final socket = _ref.read(socketServiceProvider);

    if (socket.isConnected && _currentServerUrl == url) {
      state = state.copyWith(serverUrl: url, pendingJoin: null);
      if (roomId == 'create') {
        socket.createRoom();
      } else {
        socket.joinRoom(roomId);
      }
      _notifyRefresh();
      return;
    }

    state = state.copyWith(
      serverUrl: url,
      pendingJoin: PendingJoin(roomId: roomId, isHost: isHost),
      error: null,
    );
    _currentServerUrl = url;
    socket.connect(url, userId: userId, displayName: displayName);

    _connectionSub?.cancel();
    _connectionSub = socket.connectionState.listen((connected) {
      if (!connected) return;
      final pending = state.pendingJoin;
      if (pending == null) return;
      if (pending.roomId == 'create') {
        socket.createRoom();
      } else {
        socket.joinRoom(pending.roomId);
      }
      state = state.copyWith(pendingJoin: null);
      _notifyRefresh();
    });
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void leaveRoom() {
    _ref.read(socketServiceProvider).leaveRoom();
    state = state.clearRoom();
    _notifyRefresh();
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _connectionSub?.cancel();
    super.dispose();
  }
}
