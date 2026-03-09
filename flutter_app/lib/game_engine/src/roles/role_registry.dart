import '../models/role.dart';
import '../models/camp.dart';

/// Registre de tous les rôles + ordre de résolution la nuit.
abstract final class RoleRegistry {
  RoleRegistry._();

  static const String mafia = 'mafia';
  static const String detective = 'detective';
  static const String masterDetective = 'master_detective';
  static const String doctor = 'doctor';
  static const String citizen = 'citizen';
  static const String spy = 'spy';
  static const String hacker = 'hacker';
  static const String illusionist = 'illusionist';
  static const String politician = 'politician';
  static const String guardian = 'guardian';
  static const String sniper = 'sniper';
  static const String joker = 'joker';
  static const String timeManipulator = 'time_manipulator';

  /// Ordre de résolution pendant la nuit (premier = exécuté en premier).
  static const List<String> nightResolutionOrder = [
    illusionist,  // 1 — modifie les résultats suivants
    mafia,        // 2 — choix de la cible
    guardian,     // 3 — protection
    doctor,       // 4 — soin
    detective,    // 5 — enquête
    spy,          // 6 — espionnage
    hacker,       // 7 — piratage
    sniper,       // 8 — tir (si utilisé)
    timeManipulator, // 9 — replay (si utilisé)
  ];

  static const Map<String, Role> all = {
    mafia: Role(
      id: mafia,
      name: 'Mafia',
      camp: Camp.mafia,
      abilityType: RoleAbilityType.kill,
      nightOrderPriority: 2,
      description: 'Choisit une cible à éliminer chaque nuit.',
    ),
    detective: Role(
      id: detective,
      name: 'Détective',
      camp: Camp.village,
      abilityType: RoleAbilityType.investigate,
      nightOrderPriority: 5,
      description: 'Enquête sur un joueur : Mafia ou pas Mafia.',
    ),
    masterDetective: Role(
      id: masterDetective,
      name: 'Maître Détective',
      camp: Camp.village,
      abilityType: RoleAbilityType.investigate,
      nightOrderPriority: 5,
      description: 'Évolution du Détective. Enquête sur un joueur : Mafia ou pas Mafia.',
    ),
    doctor: Role(
      id: doctor,
      name: 'Docteur',
      camp: Camp.village,
      abilityType: RoleAbilityType.heal,
      nightOrderPriority: 4,
      description: 'Soigne un joueur ; s\'il est ciblé par la Mafia, il survit.',
    ),
    citizen: Role(
      id: citizen,
      name: 'Citoyen',
      camp: Camp.village,
      abilityType: RoleAbilityType.none,
      activationPhase: RoleActivationPhase.none,
      nightOrderPriority: 999,
      description: 'Vote le jour pour éliminer un suspect.',
    ),
    spy: Role(
      id: spy,
      name: 'Espion',
      camp: Camp.village,
      abilityType: RoleAbilityType.spy,
      nightOrderPriority: 6,
      description: 'Voit les joueurs que la Mafia a discutés/ciblés.',
    ),
    hacker: Role(
      id: hacker,
      name: 'Hacker',
      camp: Camp.village,
      abilityType: RoleAbilityType.hack,
      nightOrderPriority: 7,
      description: 'Pirate un joueur et voit son rôle (ou « bloqué »).',
    ),
    illusionist: Role(
      id: illusionist,
      name: 'Illusionniste',
      camp: Camp.mafia,
      abilityType: RoleAbilityType.illusion,
      nightOrderPriority: 1,
      description: 'Une cible apparaît comme Mafia aux enquêtes cette nuit.',
    ),
    politician: Role(
      id: politician,
      name: 'Politicien',
      camp: Camp.village,
      abilityType: RoleAbilityType.voteDouble,
      activationPhase: RoleActivationPhase.day,
      nightOrderPriority: 999,
      description: 'Son vote compte double.',
    ),
    guardian: Role(
      id: guardian,
      name: 'Gardien',
      camp: Camp.village,
      abilityType: RoleAbilityType.protect,
      nightOrderPriority: 3,
      description: 'Protège une cible (autre que lui) ; immunité cette nuit.',
    ),
    sniper: Role(
      id: sniper,
      name: 'Tireur',
      camp: Camp.village,
      abilityType: RoleAbilityType.snipe,
      nightOrderPriority: 8,
      maxUsage: 1,
      description: 'Une fois dans la partie : élimine un joueur.',
    ),
    joker: Role(
      id: joker,
      name: 'Joker',
      camp: Camp.neutral,
      abilityType: RoleAbilityType.none,
      activationPhase: RoleActivationPhase.none,
      nightOrderPriority: 999,
      description: 'Gagne si vous êtes éliminé par le vote.',
    ),
    timeManipulator: Role(
      id: timeManipulator,
      name: 'Manipulateur du temps',
      camp: Camp.village,
      abilityType: RoleAbilityType.replay,
      nightOrderPriority: 9,
      maxUsage: 1,
      description: 'Une fois : revoir la dernière action d\'un joueur.',
    ),
  };

  static Role? get(String roleId) => all[roleId];

  static List<Role> get classicRoles => [all[mafia]!, all[detective]!, all[doctor]!, all[citizen]!];

  static List<Role> get advancedRoles => [
        all[spy]!,
        all[hacker]!,
        all[illusionist]!,
        all[politician]!,
        all[guardian]!,
        all[sniper]!,
        all[joker]!,
        all[timeManipulator]!,
      ];

  /// Index dans l’ordre de résolution (0 = premier à agir).
  static int nightOrderIndex(String roleId) {
    final i = nightResolutionOrder.indexOf(roleId);
    return i < 0 ? 999 : i;
  }
}
