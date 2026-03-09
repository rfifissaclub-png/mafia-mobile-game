import 'camp.dart';

/// Type d’action possible pour un rôle (nuit ou jour).
enum RoleAbilityType {
  none,
  kill,       // Mafia
  investigate, // Detective
  heal,       // Doctor
  spy,        // Spy
  hack,       // Hacker
  illusion,   // Illusionist
  protect,    // Guardian
  snipe,      // Sniper (one-shot)
  replay,     // Time Manipulator (one-shot)
  voteDouble, // Politician (passive day)
}

/// Définition d’un rôle : camp, phase d’activation, pouvoir, priorité nuit.
class Role {
  const Role({
    required this.id,
    required this.name,
    required this.camp,
    required this.abilityType,
    this.activationPhase = RoleActivationPhase.night,
    this.nightOrderPriority = 999,
    this.maxUsage = -1,
    this.description = '',
  });

  final String id;
  final String name;
  final Camp camp;
  final RoleAbilityType abilityType;
  final RoleActivationPhase activationPhase;
  /// Ordre de résolution pendant la nuit (plus petit = plus tôt).
  final int nightOrderPriority;
  /// -1 = illimité, sinon nombre d’utilisations max (ex. 1 pour Sniper).
  final int maxUsage;
  final String description;

  bool get hasNightAction =>
      activationPhase == RoleActivationPhase.night &&
      abilityType != RoleAbilityType.none;

  bool get hasDayAction =>
      activationPhase == RoleActivationPhase.day &&
      abilityType != RoleAbilityType.none;

  bool get isOneShot => maxUsage == 1;
}

/// Phase où le rôle agit (nuit ou jour).
enum RoleActivationPhase {
  night,
  day,
  none,
}
