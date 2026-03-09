import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/secret_mission.dart';

/// Carte compacte affichant la mission secrète (titre + description). Affiche un check si complétée.
class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.mission,
    this.onTap,
  });

  final SecretMission mission;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: mission.completed
                  ? Colors.green.withValues(alpha: 0.5)
                  : AppTheme.primaryAmber.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                mission.completed ? Icons.check_circle_rounded : Icons.assignment_rounded,
                color: mission.completed ? Colors.green : AppTheme.primaryAmber,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mission.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: mission.completed ? Colors.green : null,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mission.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white54,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (mission.completed && mission.rewardXp != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '+${mission.rewardXp} XP',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppTheme.primaryAmber,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
