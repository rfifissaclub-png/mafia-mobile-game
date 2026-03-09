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
import '../../../shared/widgets/glow_card.dart';
import '../../../shared/widgets/tutorial_banner.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../networking/socket/socket_provider.dart';

/// Vote : liste des joueurs (état serveur), abstention, timer. Envoie le vote au serveur.
class VoteScreen extends ConsumerStatefulWidget {
  const VoteScreen({super.key});

  @override
  ConsumerState<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends ConsumerState<VoteScreen> {
  String? _selectedId;
  int _remaining = 45;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        if (_remaining > 0) _remaining--;
      });
      if (_remaining == 0) _onVoteEnd();
      return _remaining > 0;
    });
  }

  void _onVoteEnd() {
    // Fin du timer : la redirection vers élimination est gérée par le serveur (phase_changed + elimination).
    if (!mounted) return;
    final session = ref.read(gameSessionProvider);
    if (session.lastElimination != null) {
      context.go(
        '/${AppConstants.routeElimination}?name=${Uri.encodeComponent(session.lastElimination!.targetName)}&role=${Uri.encodeComponent(session.lastElimination!.roleRevealed)}',
      );
    }
  }

  void _submitVote() {
    if (_selectedId == null) return;
    final socket = ref.read(socketServiceProvider);
    if (socket.isConnected) {
      socket.sendVote(_selectedId == 'abstain' ? null : _selectedId);
    }
    // La redirection vers élimination est gérée par le redirect (serveur envoie elimination puis phase_changed).
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final session = ref.watch(gameSessionProvider);
    final players = session.alivePlayers.isEmpty
        ? [
            _PlayerSlot(id: '1', name: 'Joueur 1'),
            _PlayerSlot(id: '2', name: 'Joueur 2'),
            _PlayerSlot(id: '3', name: 'Joueur 3'),
          ]
        : session.alivePlayers.map((p) => _PlayerSlot(id: p.id, name: p.name)).toList();
    final isSpectator = session.isSpectator;
    final tutorialDone = ref.watch(gameTutorialDoneProvider).valueOrNull ?? true;

    if (isSpectator) {
      return Scaffold(
        appBar: AppBar(
          title: Text(AppStrings.get(locale, 'phase_vote_title')),
          backgroundColor: Colors.transparent,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${_remaining}s', style: TextStyle(color: AppTheme.primaryAmber, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        body: GlowBackground(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.visibility_rounded, size: 64, color: AppTheme.primaryAmber.withValues(alpha: 0.6)),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.get(locale, 'spectator_vote_desc'),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(locale, 'phase_vote_title')),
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
              '${_remaining}s',
              style: TextStyle(
                color: AppTheme.primaryAmber,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: GlowBackground(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!tutorialDone)
                TutorialBanner(
                  message: AppStrings.get(locale, 'tutorial_vote_tip'),
                  locale: locale,
                  onGotIt: () async {
                    await setGameTutorialDone(true);
                    if (mounted) ref.invalidate(gameTutorialDoneProvider);
                  },
                ),
              if (!tutorialDone) const SizedBox(height: 16),
              Text(
                'Qui souhaitez-vous éliminer ?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              GlowCard(
                onTap: () => setState(() => _selectedId = 'abstain'),
                child: ListTile(
                  leading: Icon(
                    _selectedId == 'abstain' ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
                    color: _selectedId == 'abstain' ? AppTheme.primaryAmber : null,
                  ),
                  title: const Text('Abstention'),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: players.length,
                  itemBuilder: (context, i) {
                    final p = players[i];
                    final selected = _selectedId == p.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlowCard(
                        onTap: () => setState(() => _selectedId = p.id),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: selected
                                ? AppTheme.primaryAmber
                                : AppTheme.surfaceCard,
                            child: Icon(
                              selected ? Icons.check_rounded : Icons.person_rounded,
                              color: selected ? Colors.black87 : AppTheme.primaryAmber,
                            ),
                          ),
                          title: Text(p.name),
                          trailing: selected
                              ? Icon(Icons.check_circle_rounded, color: AppTheme.primaryAmber)
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedId != null ? _submitVote : null,
                  child: const Text('Confirmer le vote'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerSlot {
  _PlayerSlot({required this.id, required this.name});
  final String id;
  final String name;
}
