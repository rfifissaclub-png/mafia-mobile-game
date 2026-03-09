import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/achievements/achievement_definitions.dart';
import '../../../core/stats/game_stats_provider.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../shared/widgets/glow_card.dart';

/// Écran Succès : liste des achievements (débloqués et verrouillés).
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final statsAsync = ref.watch(gameStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(locale, 'achievements_title')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: GlowBackground(
        child: statsAsync.when(
          data: (stats) {
            const definitions = AchievementDefinition.all;
            final unlockedCount = definitions.where((d) => isAchievementUnlocked(d, stats)).length;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '$unlockedCount / ${definitions.length}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.primaryAmber,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ...definitions.map((def) {
                    final unlocked = isAchievementUnlocked(def, stats);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlowCard(
                        child: ListTile(
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: unlocked
                                  ? AppTheme.primaryAmber.withValues(alpha: 0.2)
                                  : AppTheme.surfaceCard,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              def.icon,
                              color: unlocked ? AppTheme.primaryAmber : Colors.white38,
                              size: 28,
                            ),
                          ),
                          title: Text(
                            AppStrings.get(locale, def.titleKey),
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: unlocked ? null : Colors.white54,
                                ),
                          ),
                          subtitle: Text(
                            AppStrings.get(locale, def.descriptionKey),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: unlocked ? Colors.white70 : Colors.white38,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: unlocked
                              ? Icon(Icons.check_circle_rounded, color: AppTheme.primaryAmber, size: 28)
                              : const Icon(Icons.lock_rounded, color: Colors.white24, size: 24),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
          loading: () => Center(child: CircularProgressIndicator(color: AppTheme.primaryAmber)),
          error: (_, __) => Center(
            child: Text(
              'Erreur',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
            ),
          ),
        ),
      ),
    );
  }
}
