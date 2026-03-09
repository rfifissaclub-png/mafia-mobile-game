/// Phase globale de la partie (machine à états).
enum GamePhase {
  lobby,
  countdown,
  night,
  environmentEvent,
  dayDiscussion,
  vote,
  elimination,
  gameOver;

  String get id => name;

  static const Map<String, GamePhase> _byId = {
    'lobby': GamePhase.lobby,
    'countdown': GamePhase.countdown,
    'night': GamePhase.night,
    'environment_event': GamePhase.environmentEvent,
    'environmentEvent': GamePhase.environmentEvent,
    'day_discussion': GamePhase.dayDiscussion,
    'dayDiscussion': GamePhase.dayDiscussion,
    'vote': GamePhase.vote,
    'elimination': GamePhase.elimination,
    'game_over': GamePhase.gameOver,
    'gameOver': GamePhase.gameOver,
  };

  static GamePhase? fromId(String id) {
    if (_byId.containsKey(id)) return _byId[id];
    for (final p in GamePhase.values) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool get isNightPhase => this == GamePhase.night;
  bool get isDayPhase =>
      this == GamePhase.dayDiscussion || this == GamePhase.vote;
  bool get isTerminal => this == GamePhase.gameOver;
}
