import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/game_session/game_session_provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/prefs/tutorial_prefs.dart';
import '../../../core/prefs/tutorial_provider.dart';
import '../../../core/voice/voice_provider.dart';
import '../../../shared/widgets/tutorial_banner.dart';

/// Phase jour : discussion, liste des vivants (état serveur), voice, timer.
class DayScreen extends ConsumerStatefulWidget {
  const DayScreen({super.key});

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  static const int defaultRemaining = 120;

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final voice = ref.watch(voiceChatServiceProvider);
    final session = ref.watch(gameSessionProvider);
    final playerNames = session.alivePlayers.isEmpty
        ? ['Joueur 1', 'Joueur 2', 'Joueur 3', 'Vous']
        : session.alivePlayers.map((p) => p.name).toList();
    final remaining = session.phaseEndTimeMs != null
        ? ((session.phaseEndTimeMs! - DateTime.now().millisecondsSinceEpoch) / 1000).ceil().clamp(0, defaultRemaining)
        : defaultRemaining;
    final tutorialDone = ref.watch(gameTutorialDoneProvider).valueOrNull ?? true;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1218),
      appBar: AppBar(
        title: Text(AppStrings.get(locale, 'phase_day_title')),
        backgroundColor: Colors.transparent,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.primaryAmber.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              '${remaining}s',
              style: TextStyle(
                color: AppTheme.primaryAmber,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!tutorialDone)
            TutorialBanner(
              message: AppStrings.get(locale, 'tutorial_day_tip'),
              locale: locale,
              onGotIt: () async {
                await setGameTutorialDone(true);
                if (mounted) ref.invalidate(gameTutorialDoneProvider);
              },
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  AppStrings.get(locale, 'players_alive'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ...playerNames.map(
                  (name) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppTheme.primaryAmber.withValues(alpha: 0.15),
                        ),
                      ),
                      tileColor: AppTheme.surfaceCard,
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryAmber.withValues(alpha: 0.2),
                        child: Icon(Icons.person_rounded, color: AppTheme.primaryAmber),
                      ),
                      title: Text(name),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard.withValues(alpha: 0.9),
              border: Border(
                top: BorderSide(color: AppTheme.primaryAmber.withValues(alpha: 0.2)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTapDown: (_) => voice.setMuted(false),
                    onTapUp: (_) => voice.setMuted(true),
                    onTapCancel: () => voice.setMuted(true),
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.mic_rounded),
                      label: const Text('Push-to-talk'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  onPressed: () async {
                    await voice.setMuted(!voice.isMuted);
                    if (mounted) setState(() {});
                  },
                  icon: Icon(
                    voice.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: voice.isMuted
                        ? Colors.red.withValues(alpha: 0.3)
                        : AppTheme.primaryAmber.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/${AppConstants.routeVote}'),
                child: const Text('Passer au vote'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
