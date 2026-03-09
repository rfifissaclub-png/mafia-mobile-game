/// Camp d’appartenance d’un rôle ou résultat de partie.
enum Camp {
  village,
  mafia,
  neutral;

  /// Identifiant string pour les événements (ex. game_over).
  String get id => name;

  /// Pour l’UI : "joker" si neutral (victoire du Joker), sinon id.
  String get winnerId => this == Camp.neutral ? 'joker' : id;

  static Camp? fromId(String id) {
    if (id == 'joker') return Camp.neutral;
    for (final c in values) {
      if (c.id == id) return c;
    }
    return null;
  }
}
