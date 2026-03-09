/// Joueur dans la partie (côté moteur : id, rôle assigné, vivant).
class Player {
  const Player({
    required this.id,
    required this.name,
    this.roleId,
    this.isAlive = true,
    this.isHost = false,
  });

  final String id;
  final String name;
  final String? roleId;
  final bool isAlive;
  final bool isHost;

  Player copyWith({
    String? id,
    String? name,
    String? roleId,
    bool? isAlive,
    bool? isHost,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      roleId: roleId ?? this.roleId,
      isAlive: isAlive ?? this.isAlive,
      isHost: isHost ?? this.isHost,
    );
  }
}
