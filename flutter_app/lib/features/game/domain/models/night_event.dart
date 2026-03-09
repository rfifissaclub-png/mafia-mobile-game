/// Événement de nuit dynamique (reçu via night_event).
class NightEvent {
  const NightEvent({
    required this.eventId,
    required this.name,
    required this.description,
    required this.effect,
    this.silencedPlayerId,
  });

  final String eventId;
  final String name;
  final String description;
  final String effect;
  final String? silencedPlayerId;

  factory NightEvent.fromJson(Map<String, dynamic> json) {
    return NightEvent(
      eventId: json['eventId'] as String? ?? 'none',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      effect: json['effect'] as String? ?? 'none',
      silencedPlayerId: json['silencedPlayerId'] as String?,
    );
  }
}
