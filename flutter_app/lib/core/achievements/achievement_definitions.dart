import 'package:flutter/material.dart';

/// Définition d'un succès (achievement).
class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.titleKey,
    required this.descriptionKey,
    this.icon = Icons.emoji_events_rounded,
    this.conditionType,
    this.conditionValue,
    this.conditionRoleId,
  });

  final String id;
  final String titleKey;
  final String descriptionKey;
  final IconData icon;
  /// Type de condition : games_played, wins_village, wins_mafia, wins_joker, wins_any, role_played.
  final String? conditionType;
  final num? conditionValue;
  /// Pour conditionType == role_played : id du rôle (ex. detective, doctor).
  final String? conditionRoleId;

  /// Liste de tous les succès du jeu.
  static const List<AchievementDefinition> all = [
    AchievementDefinition(
      id: 'first_game',
      titleKey: 'ach_first_game',
      descriptionKey: 'ach_first_game_desc',
      icon: Icons.play_arrow_rounded,
      conditionType: 'games_played',
      conditionValue: 1,
    ),
    AchievementDefinition(
      id: 'first_win',
      titleKey: 'ach_first_win',
      descriptionKey: 'ach_first_win_desc',
      icon: Icons.emoji_events_rounded,
      conditionType: 'wins_any',
      conditionValue: 1,
    ),
    AchievementDefinition(
      id: 'village_win',
      titleKey: 'ach_village_win',
      descriptionKey: 'ach_village_win_desc',
      icon: Icons.shield_rounded,
      conditionType: 'wins_village',
      conditionValue: 1,
    ),
    AchievementDefinition(
      id: 'mafia_win',
      titleKey: 'ach_mafia_win',
      descriptionKey: 'ach_mafia_win_desc',
      icon: Icons.groups_rounded,
      conditionType: 'wins_mafia',
      conditionValue: 1,
    ),
    AchievementDefinition(
      id: 'joker_win',
      titleKey: 'ach_joker_win',
      descriptionKey: 'ach_joker_win_desc',
      icon: Icons.celebration_rounded,
      conditionType: 'wins_joker',
      conditionValue: 1,
    ),
    AchievementDefinition(
      id: 'ten_games',
      titleKey: 'ach_ten_games',
      descriptionKey: 'ach_ten_games_desc',
      icon: Icons.star_rounded,
      conditionType: 'games_played',
      conditionValue: 10,
    ),
    AchievementDefinition(
      id: 'detective',
      titleKey: 'ach_detective',
      descriptionKey: 'ach_detective_desc',
      icon: Icons.search_rounded,
      conditionType: 'role_played',
      conditionValue: 1,
      conditionRoleId: 'detective',
    ),
    AchievementDefinition(
      id: 'doctor',
      titleKey: 'ach_doctor',
      descriptionKey: 'ach_doctor_desc',
      icon: Icons.medical_services_rounded,
      conditionType: 'role_played',
      conditionValue: 1,
      conditionRoleId: 'doctor',
    ),
    AchievementDefinition(
      id: 'survivor',
      titleKey: 'ach_survivor',
      descriptionKey: 'ach_survivor_desc',
      icon: Icons.nights_stay_rounded,
      conditionType: 'games_played',
      conditionValue: 5,
    ),
  ];
}
