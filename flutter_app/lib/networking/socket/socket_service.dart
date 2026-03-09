import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'socket_events.dart';

/// Événement générique émis par le service (pour réduire en GameState ou naviguer).
class SocketEventData {
  const SocketEventData({
    required this.name,
    this.payload,
  });

  final String name;
  final dynamic payload;
}

/// Service Socket.IO : connexion, reconnexion automatique, écoute des événements, game_state_sync.
class SocketService {
  SocketService._();

  static final SocketService _instance = SocketService._();
  static SocketService get instance => _instance;

  io.Socket? _socket;
  String? _url;
  String? _userId;
  String? _displayName;
  bool _disposed = false;

  static const int _maxReconnectAttempts = 10;
  static const int _initialReconnectDelayMs = 1000;
  static const int _maxReconnectDelayMs = 30000;

  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;
  final _eventController = StreamController<SocketEventData>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<SocketEventData> get events => _eventController.stream;
  Stream<bool> get connectionState => _connectionController.stream;
  bool get isConnected => _socket?.connected ?? false;

  void connect(
    String url, {
    required String userId,
    String? displayName,
    String? token,
  }) {
    if (_socket?.connected == true && _url == url) return;
    disconnect();
    _disposed = false;
    _url = url;
    _userId = userId;
    _displayName = displayName ?? 'Player';

    _socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({
        'userId': userId,
        'displayName': _displayName,
        if (token != null) 'token': token,
      })
          .build(),
    );

    _socket!.onConnect((_) {
      _reconnectAttempts = 0;
      _connectionController.add(true);
    });

    _socket!.onDisconnect((_) => _connectionController.add(false));

    _socket!.onConnectError((data) {
      _connectionController.add(false);
      _scheduleReconnect();
    });

    _socket!.onError((data) {
      _eventController.add(SocketEventData(name: SocketEvents.error, payload: data));
    });

    _registerListeners();
  }

  void _registerListeners() {
    if (_socket == null) return;
    final s = _socket!;

    void register(String event, void Function(dynamic) handler) {
      s.on(event, (data) {
        if (!_eventController.isClosed) {
          _eventController.add(SocketEventData(name: event, payload: data));
        }
        handler(data);
      });
    }

    register(SocketEvents.roomJoined, (_) {});
    register(SocketEvents.playerJoined, (_) {});
    register(SocketEvents.playerLeft, (_) {});
    register(SocketEvents.gameStarting, (_) {});
    register(SocketEvents.phaseChanged, (_) {});
    register(SocketEvents.roleAssigned, (_) {});
    register(SocketEvents.voteRequest, (_) {});
    register(SocketEvents.voteResult, (_) {});
    register(SocketEvents.elimination, (_) {});
    register(SocketEvents.gameOver, (_) {});
    register(SocketEvents.actionResult, (_) {});
    register(SocketEvents.gameStateSync, (_) {});
    register(SocketEvents.roomClosed, (_) {});
    register(SocketEvents.error, (_) {});
    register(SocketEvents.missionAssigned, (_) {});
    register(SocketEvents.missionCompleted, (_) {});
    register(SocketEvents.nightEvent, (_) {});
    register(SocketEvents.mafiaChat, (_) {});
    register(SocketEvents.roleEvolved, (_) {});
    register(SocketEvents.missionProgress, (_) {});
    register(SocketEvents.allianceUpdate, (_) {});
    register(SocketEvents.allianceChat, (_) {});
  }

  void _scheduleReconnect() {
    if (_disposed || _socket?.connected == true) return;
    if (_reconnectAttempts >= _maxReconnectAttempts) return;
    _reconnectTimer?.cancel();
    final delay = (_initialReconnectDelayMs * (1 << _reconnectAttempts.clamp(0, 15)))
        .clamp(_initialReconnectDelayMs, _maxReconnectDelayMs);
    _reconnectAttempts++;
    _reconnectTimer = Timer(Duration(milliseconds: delay), () {
      if (_disposed || _url == null) return;
      _socket?.connect();
    });
  }

  void disconnect() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = _maxReconnectAttempts;
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void createRoom({Map<String, dynamic>? settings}) {
    _socket?.emit(SocketEvents.createRoom, {
      'userId': _userId,
      'displayName': _displayName,
      if (settings != null) 'settings': settings,
    });
  }

  void joinRoom(String roomId) {
    _socket?.emit(SocketEvents.joinRoom, {
      'roomId': roomId,
      'userId': _userId,
      'displayName': _displayName,
    });
  }

  void leaveRoom() {
    _socket?.emit(SocketEvents.leaveRoom);
  }

  void startGame() {
    _socket?.emit(SocketEvents.startGame);
  }

  void sendNightAction({required String actionType, String? targetId, Map<String, dynamic>? payload}) {
    _socket?.emit(SocketEvents.nightAction, {
      'actionType': actionType,
      if (targetId != null) 'targetId': targetId,
      if (payload != null) 'payload': payload,
    });
  }

  void sendVote(String? targetId) {
    _socket?.emit(SocketEvents.vote, {'targetId': targetId});
  }

  void sendMafiaChat(String message) {
    _socket?.emit(SocketEvents.mafiaChat, {'message': message});
  }

  void createAlliance({String? name}) {
    _socket?.emit('create_alliance', {'name': name});
  }

  void inviteToAlliance({required String targetPlayerId, required String allianceId}) {
    _socket?.emit(SocketEvents.allianceInvite, {'targetPlayerId': targetPlayerId, 'allianceId': allianceId});
  }

  void acceptAllianceInvite(String allianceId) {
    _socket?.emit(SocketEvents.allianceAccept, {'allianceId': allianceId});
  }

  void sendAllianceChat(String message) {
    _socket?.emit(SocketEvents.allianceChat, {'message': message});
  }
}
