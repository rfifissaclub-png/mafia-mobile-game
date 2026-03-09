/// Codes d'erreur renvoyés par le serveur (Socket + REST) et messages utilisateur.
abstract final class ErrorCodes {
  ErrorCodes._();

  static const String roomNotFound = 'ROOM_NOT_FOUND';
  static const String joinFailed = 'JOIN_FAILED';
  static const String notHost = 'NOT_HOST';
  static const String invalidState = 'INVALID_STATE';
  static const String startFailed = 'START_FAILED';
  static const String invalidPhase = 'INVALID_PHASE';
  static const String invalidRole = 'INVALID_ROLE';
  static const String invalidTarget = 'INVALID_TARGET';
  static const String rateLimited = 'RATE_LIMITED';
  static const String unauthorized = 'UNAUTHORIZED';
  static const String badRequest = 'BAD_REQUEST';
  static const String internal = 'INTERNAL';

  static const Map<String, String> _messages = {
    roomNotFound: 'Partie introuvable.',
    joinFailed: 'Impossible de rejoindre la partie.',
    notHost: 'Seul l\'hôte peut lancer la partie.',
    invalidState: 'Action impossible dans cet état.',
    startFailed: 'Pas assez de joueurs pour lancer.',
    invalidPhase: 'Action impossible pendant cette phase.',
    invalidRole: 'Votre rôle ne peut pas faire cette action.',
    invalidTarget: 'Cible invalide.',
    rateLimited: 'Trop de requêtes. Réessayez dans un instant.',
    unauthorized: 'Session expirée. Reconnectez-vous.',
    badRequest: 'Requête invalide.',
    internal: 'Erreur serveur. Réessayez plus tard.',
  };

  static String? userMessage(String code) => _messages[code];
}
