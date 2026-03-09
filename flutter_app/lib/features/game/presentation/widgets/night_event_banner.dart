import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/night_event.dart';

/// Bannière affichant l’événement de nuit (nom + description). Animation d’entrée optionnelle.
class NightEventBanner extends StatelessWidget {
  const NightEventBanner({
    super.key,
    required this.event,
    this.icon,
  });

  final NightEvent event;
  final IconData? icon;

  IconData _iconForEffect() {
    switch (event.effect) {
      case 'blackout':
        return Icons.dark_mode_rounded;
      case 'double_vote':
        return Icons.how_to_vote_rounded;
      case 'silence':
        return Icons.record_voice_over_rounded;
      case 'chaos':
        return Icons.warning_amber_rounded;
      default:
        return Icons.nightlight_round;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryAmber.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.glowAmber,
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon ?? _iconForEffect(), color: AppTheme.primaryAmber, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.primaryAmber,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
