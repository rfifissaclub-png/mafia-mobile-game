/// API publique du moteur de jeu — MAFIA: SECRET SOCIETY
///
/// - [GameState] : état immutable de la partie.
/// - [GameEvent] : événements (PhaseChanged, RoleAssigned, Elimination, GameOver, etc.).
/// - [reduceGameState] : applique un événement à l’état.
/// - [checkVictory] / [isGameOver] : conditions de victoire.
/// - [RoleRegistry] : définitions des rôles et ordre de résolution nuit.
library;

export 'src/events/game_event.dart';
export 'src/models/camp.dart';
export 'src/models/game_state.dart';
export 'src/models/phase.dart';
export 'src/models/player.dart';
export 'src/models/role.dart';
export 'src/roles/role_registry.dart';
export 'src/game_reducer.dart';
export 'src/victory.dart';
