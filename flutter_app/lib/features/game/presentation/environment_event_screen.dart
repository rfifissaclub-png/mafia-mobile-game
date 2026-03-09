import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/game_session/game_session_provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../shared/widgets/glow_background.dart';

/// Écran affiché lors de la phase environment_event (événement aléatoire de la Société).
class EnvironmentEventScreen extends ConsumerWidget {
  const EnvironmentEventScreen({super.key});

  static String _eventTitle(Locale locale, String? eventType) {
    switch (eventType) {
      case 'nuit_blanche':
        return AppStrings.get(locale, 'env_event_nuit_blanche');
      case 'double_vote':
        return AppStrings.get(locale, 'env_event_double_vote');
      case 'revelation':
      case 'revelation_partielle':
        return AppStrings.get(locale, 'env_event_revelation');
      case 'silence':
        return AppStrings.get(locale, 'env_event_silence');
      default:
        return AppStrings.get(locale, 'env_event_default');
    }
  }

  static String _eventDescription(Locale locale, String? eventType) {
    switch (eventType) {
      case 'nuit_blanche':
        return AppStrings.get(locale, 'env_event_nuit_blanche_desc');
      case 'double_vote':
        return AppStrings.get(locale, 'env_event_double_vote_desc');
      case 'revelation':
      case 'revelation_partielle':
        return AppStrings.get(locale, 'env_event_revelation_desc');
      case 'silence':
        return AppStrings.get(locale, 'env_event_silence_desc');
      default:
        return AppStrings.get(locale, 'env_event_default_desc');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final session = ref.watch(gameSessionProvider);
    final eventType = session.environmentEventType;
    final title = _eventTitle(locale, eventType);
    final description = _eventDescription(locale, eventType);

    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 64,
                  color: AppTheme.primaryAmber.withValues(alpha: 0.9),
                ),
                const SizedBox(height: 24),
                Text(
                  AppStrings.get(locale, 'env_event_title'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white54,
                      ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.primaryAmber,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                      ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _navigateToNextPhase(context, ref),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(AppStrings.get(locale, 'button_continue')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToNextPhase(BuildContext context, WidgetRef ref) {
    final session = ref.read(gameSessionProvider);
    final phase = session.phase;
    if (phase == 'game_over') {
      context.go(
        '/${AppConstants.routeGameOver}?winner=${Uri.encodeComponent(session.winnerCamp ?? 'village')}',
      );
    } else if (phase == 'night') {
      context.go('/${AppConstants.routeGameNight}');
    } else if (phase == 'day_discussion') {
      context.go('/${AppConstants.routeGameDay}');
    } else if (phase == 'vote') {
      context.go('/${AppConstants.routeVote}');
    } else if (phase == 'elimination' && session.lastElimination != null) {
      final e = session.lastElimination!;
      context.go(
        '/${AppConstants.routeElimination}?name=${Uri.encodeComponent(e.targetName)}&role=${Uri.encodeComponent(e.roleRevealed)}',
      );
    } else if (phase != 'environment_event' && phase != 'environmentEvent') {
      context.go('/${AppConstants.routeGameOver}?winner=${Uri.encodeComponent(session.winnerCamp ?? 'village')}');
    }
  }
}
