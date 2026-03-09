/// Scripts de narration par phase (texte pour TTS ou clé d'audio).
abstract final class NarratorScripts {
  static const String nightStart = 'La nuit tombe. Chacun utilise son pouvoir.';
  static const String dayStart = 'Le jour se lève. Les discussions peuvent commencer.';
  static const String voteStart = 'Il est temps de voter. Choisissez qui éliminer.';
  static const String elimination = 'Un joueur a été éliminé.'; // + nom + rôle
  static const String gameOverVillage = 'Le village l\'emporte.';
  static const String gameOverMafia = 'La mafia a gagné.';
  static const String gameOverJoker = 'Le Joker a gagné.';
}

/// Service de narration (voix pour phases, éliminations, fin de partie).
/// Peut jouer des fichiers audio pré-enregistrés (assets/sounds/voice/) ou appeler un TTS.
abstract class NarratorService {
  /// Joue la phrase pour le début de phase [phaseId] (night, day, vote, elimination, game_over).
  Future<void> playPhase(String phaseId);

  /// Joue l'annonce d'élimination (nom du joueur, rôle révélé).
  Future<void> playElimination(String playerName, String roleName);

  /// Joue la fin de partie (camp gagnant).
  Future<void> playGameOver(String winnerCampId);

  /// Arrête toute lecture en cours.
  void stop();
}
