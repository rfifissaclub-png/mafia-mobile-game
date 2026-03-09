import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Carte de nuit interactive : affiche les joueurs vivants en grille, cliquable pour sélectionner une cible.
class NightMapWidget extends StatelessWidget {
  const NightMapWidget({
    super.key,
    required this.players,
    required this.selectedPlayerId,
    required this.onSelectPlayer,
    this.enabled = true,
  });

  final List<NightMapPlayer> players;
  final String? selectedPlayerId;
  final ValueChanged<String> onSelectPlayer;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const crossAxisCount = 3;
        final size = (constraints.maxWidth / crossAxisCount).clamp(72.0, 120.0);
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: players.map((p) {
            final selected = p.id == selectedPlayerId;
            return GestureDetector(
              onTap: enabled ? () => onSelectPlayer(p.id) : null,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? AppTheme.primaryAmber : AppTheme.primaryAmber.withValues(alpha: 0.2),
                    width: selected ? 2 : 1,
                  ),
                  boxShadow: selected ? [BoxShadow(color: AppTheme.primaryAmber.withValues(alpha: 0.3), blurRadius: 8)] : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: size * 0.25,
                      backgroundColor: AppTheme.primaryAmber.withValues(alpha: 0.2),
                      child: Icon(Icons.person_rounded, color: AppTheme.primaryAmber, size: size * 0.4),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        p.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class NightMapPlayer {
  const NightMapPlayer({required this.id, required this.displayName});
  final String id;
  final String displayName;
}
