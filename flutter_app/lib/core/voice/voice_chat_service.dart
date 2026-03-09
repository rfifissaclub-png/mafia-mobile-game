/// Contrat du service de chat vocal (Agora ou WebRTC).
abstract class VoiceChatService {
  /// Rejoint le canal pour [roomId]. [token], [channel], [uid] viennent de l'API /voice/token.
  Future<void> join({required String token, required String channel, int? uid});

  /// Quitte le canal.
  Future<void> leave();

  /// Mute / unmute le micro.
  Future<void> setMuted(bool muted);

  /// Indique si le micro est actuellement coupé.
  bool get isMuted;

  /// Stream des erreurs (connexion, permission).
  Stream<VoiceChatError> get errors;
}

class VoiceChatError {
  VoiceChatError(this.code, this.message);
  final String code;
  final String message;
}
