import '../models/phase.dart';
import '../models/camp.dart';

/// Événement de jeu reçu du serveur (ou généré localement). Réduction pure.
sealed class GameEvent {
  const GameEvent();
}

/// Changement de phase + fin prévue.
class PhaseChangedEvent extends GameEvent {
  const PhaseChangedEvent({
    required this.phase,
    required this.endTime,
    this.data,
  });

  final GamePhase phase;
  final DateTime endTime;
  final Map<String, dynamic>? data;

  factory PhaseChangedEvent.fromJson(Map<String, dynamic> json) {
    final phaseStr = json['phase'] as String?;
    final phase = GamePhase.fromId(phaseStr ?? '') ?? GamePhase.lobby;
    final endTimeMs = json['endTime'] as num?;
    final endTime = endTimeMs != null
        ? DateTime.fromMillisecondsSinceEpoch(endTimeMs.toInt())
        : DateTime.now();
    return PhaseChangedEvent(
      phase: phase,
      endTime: endTime,
      data: json['data'] as Map<String, dynamic>?,
    );
  }
}

/// Rôle assigné à un joueur (envoyé individuellement par le serveur).
class RoleAssignedEvent extends GameEvent {
  const RoleAssignedEvent({
    required this.playerId,
    required this.roleId,
    this.encrypted = true,
  });

  final String playerId;
  final String roleId;
  final bool encrypted;

  factory RoleAssignedEvent.fromJson(Map<String, dynamic> json) {
    return RoleAssignedEvent(
      playerId: json['playerId'] as String? ?? '',
      roleId: json['roleId'] as String? ?? '',
      encrypted: json['encrypted'] as bool? ?? true,
    );
  }
}

/// Action effectuée pendant la nuit (ou jour pour Politician).
class NightActionEvent extends GameEvent {
  const NightActionEvent({
    required this.sourceId,
    required this.actionType,
    this.targetId,
    this.payload,
  });

  final String sourceId;
  final String actionType;
  final String? targetId;
  final Map<String, dynamic>? payload;

  factory NightActionEvent.fromJson(Map<String, dynamic> json) {
    return NightActionEvent(
      sourceId: json['sourceId'] as String? ?? '',
      actionType: json['actionType'] as String? ?? '',
      targetId: json['targetId'] as String?,
      payload: json['payload'] as Map<String, dynamic>?,
    );
  }
}

/// Vote soumis par un joueur.
class VoteSubmittedEvent extends GameEvent {
  const VoteSubmittedEvent({
    required this.playerId,
    this.targetId,
  });

  final String playerId;
  final String? targetId;

  factory VoteSubmittedEvent.fromJson(Map<String, dynamic> json) {
    return VoteSubmittedEvent(
      playerId: json['playerId'] as String? ?? '',
      targetId: json['targetId'] as String?,
    );
  }
}

/// Résultat du vote (qui est éliminé) + révélation du rôle.
class EliminationEvent extends GameEvent {
  const EliminationEvent({
    required this.targetId,
    required this.roleRevealed,
    this.reason,
  });

  final String targetId;
  final String roleRevealed;
  final String? reason;

  factory EliminationEvent.fromJson(Map<String, dynamic> json) {
    return EliminationEvent(
      targetId: json['targetId'] as String? ?? '',
      roleRevealed: json['roleRevealed'] as String? ?? '',
      reason: json['reason'] as String?,
    );
  }
}

/// Fin de partie : camp gagnant + résumé.
class GameOverEvent extends GameEvent {
  const GameOverEvent({
    required this.winnerCamp,
    this.summary,
    this.rolesRevealed = const {},
  });

  final Camp winnerCamp;
  final GameSummaryEvent? summary;
  final Map<String, String> rolesRevealed;

  factory GameOverEvent.fromJson(Map<String, dynamic> json) {
    final winnerStr = json['winnerCamp'] as String? ?? 'village';
    final winnerCamp = Camp.fromId(winnerStr) ?? Camp.village;
    final roles = json['rolesRevealed'];
    Map<String, String> rolesMap = {};
    if (roles is Map) {
      for (final e in roles.entries) {
        rolesMap['${e.key}'] = '${e.value}';
      }
    }
    return GameOverEvent(
      winnerCamp: winnerCamp,
      summary: json['summary'] != null
          ? GameSummaryEvent.fromJson(
              json['summary'] as Map<String, dynamic>,
            )
          : null,
      rolesRevealed: rolesMap,
    );
  }
}

class GameSummaryEvent {
  const GameSummaryEvent({
    this.durationSeconds,
    this.eliminationsByPhase,
    this.rolesRevealed = const {},
  });

  final int? durationSeconds;
  final Map<String, String>? eliminationsByPhase;
  final Map<String, String> rolesRevealed;

  factory GameSummaryEvent.fromJson(Map<String, dynamic> json) {
    Map<String, String> rolesMap = {};
    final roles = json['rolesRevealed'];
    if (roles is Map) {
      for (final e in roles.entries) {
        rolesMap['${e.key}'] = '${e.value}';
      }
    }
    return GameSummaryEvent(
      durationSeconds: json['durationSeconds'] as int?,
      rolesRevealed: rolesMap,
    );
  }
}

/// Événement environnemental (tempête, blackout, chaos).
class EnvironmentEvent extends GameEvent {
  const EnvironmentEvent({
    required this.eventId,
    this.durationSeconds,
    this.effects,
  });

  final String eventId;
  final int? durationSeconds;
  final Map<String, dynamic>? effects;

  factory EnvironmentEvent.fromJson(Map<String, dynamic> json) {
    return EnvironmentEvent(
      eventId: json['eventId'] as String? ?? '',
      durationSeconds: json['durationSeconds'] as int?,
      effects: json['effects'] as Map<String, dynamic>?,
    );
  }
}

/// Joueur a rejoint / quitté (pour mise à jour de la liste en lobby).
class PlayerJoinedEvent extends GameEvent {
  const PlayerJoinedEvent({
    required this.playerId,
    required this.name,
    this.isHost = false,
  });

  final String playerId;
  final String name;
  final bool isHost;
}

class PlayerLeftEvent extends GameEvent {
  const PlayerLeftEvent({
    required this.playerId,
    this.reason,
  });

  final String playerId;
  final String? reason;
}
