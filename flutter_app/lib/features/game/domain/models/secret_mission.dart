/// Mission secrète assignée à un joueur (côté client, reçue via mission_assigned).
class SecretMission {
  const SecretMission({
    required this.missionId,
    required this.type,
    required this.title,
    required this.description,
    this.targetValue,
    this.targetPlayerId,
    this.completed = false,
    this.rewardXp,
  });

  final String missionId;
  final String type;
  final String title;
  final String description;
  final int? targetValue;
  final String? targetPlayerId;
  final bool completed;
  final int? rewardXp;

  SecretMission copyWith({
    String? missionId,
    String? type,
    String? title,
    String? description,
    int? targetValue,
    String? targetPlayerId,
    bool? completed,
    int? rewardXp,
  }) {
    return SecretMission(
      missionId: missionId ?? this.missionId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      targetValue: targetValue ?? this.targetValue,
      targetPlayerId: targetPlayerId ?? this.targetPlayerId,
      completed: completed ?? this.completed,
      rewardXp: rewardXp ?? this.rewardXp,
    );
  }

  factory SecretMission.fromJson(Map<String, dynamic> json) {
    return SecretMission(
      missionId: json['missionId'] as String? ?? '',
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      targetValue: (json['targetValue'] as num?)?.toInt(),
      targetPlayerId: json['targetPlayerId'] as String?,
      completed: json['completed'] as bool? ?? false,
      rewardXp: (json['rewardXp'] as num?)?.toInt(),
    );
  }
}
