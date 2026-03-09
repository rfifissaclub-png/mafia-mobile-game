import 'models/game_state.dart';
import 'models/phase.dart';
import 'models/camp.dart';
import 'roles/role_registry.dart';

/// Détermine le camp gagnant selon les règles.
/// Priorité : Joker (si éliminé par vote) > Mafia > Village.
Camp? checkVictory(GameState state) {
  if (state.phase != GamePhase.elimination && !state.phase.isTerminal) {
    return null;
  }

  final alive = state.alivePlayers;
  final eliminatedLast = state.eliminatedPlayerIds.isNotEmpty
      ? state.eliminatedPlayerIds.last
      : null;

  // Joker gagne s’il vient d’être éliminé par le vote (priorité max)
  if (eliminatedLast != null) {
    final roleId = state.rolesRevealed[eliminatedLast] ?? state.playerById(eliminatedLast)?.roleId;
    if (roleId == RoleRegistry.joker) return Camp.neutral;
  }

  int mafiaCount = 0;
  int villageCount = 0;
  for (final p in alive) {
    final role = p.roleId != null ? RoleRegistry.get(p.roleId!) : null;
    if (role == null) continue;
    switch (role.camp) {
      case Camp.mafia:
        mafiaCount++;
        break;
      case Camp.village:
      case Camp.neutral:
        if (role.id != RoleRegistry.joker) villageCount++;
        break;
    }
  }

  if (mafiaCount == 0) return Camp.village;
  if (villageCount == 0 || mafiaCount >= villageCount) return Camp.mafia;

  return null;
}

/// Indique si la partie est terminée (game over ou condition de victoire remplie).
bool isGameOver(GameState state) {
  if (state.phase.isTerminal) return true;
  return checkVictory(state) != null;
}
