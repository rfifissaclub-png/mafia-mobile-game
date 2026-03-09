import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/stats/game_stats_provider.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../shared/widgets/glow_card.dart';

/// Statistiques : parties jouées, victoires par camp, taux de victoire.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final statsAsync = ref.watch(gameStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(locale, 'stats_title')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: GlowBackground(
        child: statsAsync.when(
          data: (stats) {
            final winRatePercent = (stats.winRate * 100).toStringAsFixed(0);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GlowCard(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.sports_esports_rounded, size: 48, color: AppTheme.primaryAmber),
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.get(locale, 'stats_games_played'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${stats.gamesPlayed}',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppTheme.primaryAmber,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlowCard(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.emoji_events_rounded, size: 48, color: AppTheme.primaryAmber),
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.get(locale, 'stats_victories'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${stats.totalWins}',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppTheme.primaryAmber,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlowCard(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.trending_up_rounded, size: 48, color: AppTheme.primaryAmber),
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.get(locale, 'stats_win_rate'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '$winRatePercent %',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppTheme.primaryAmber,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.get(locale, 'stats_victories'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppTheme.primaryAmber,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GlowCard(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(Icons.shield_rounded, color: AppTheme.primaryAmber, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.get(locale, 'stats_village_wins'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                                Text('${stats.winsVillage}', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.primaryAmber)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlowCard(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(Icons.groups_rounded, color: AppTheme.primaryAmber, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.get(locale, 'stats_mafia_wins'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                                Text('${stats.winsMafia}', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.primaryAmber)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlowCard(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(Icons.celebration_rounded, color: AppTheme.primaryAmber, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.get(locale, 'stats_joker_wins'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                                Text('${stats.winsJoker}', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.primaryAmber)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
