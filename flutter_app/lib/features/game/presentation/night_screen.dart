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
import '../../../game_engine/game_engine.dart';
import '../../../networking/socket/socket_provider.dart';

/// Phase nuit : panel rôle, sélection de cible, timer. Envoie l’action au serveur via Socket.
class NightScreen extends ConsumerStatefulWidget {
  const NightScreen({super.key});

  @override
  ConsumerState<NightScreen> createState() => _NightScreenState();
}

class _NightScreenState extends ConsumerState<NightScreen> {
  static const _phaseDuration = 60;
  int _remaining = _phaseDuration;
  String? _selectedTargetId;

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
      return _remaining > 0;
    });
  }

  /// Type d’action envoyé au serveur (aligné avec le rôle).
  static String _actionTypeForRole(String roleId) {
    final role = RoleRegistry.get(roleId);
    if (role == null) return roleId;
    switch (role.abilityType.name) {
      case 'investigate': return 'investigate';
      case 'kill': return 'kill';
      case 'heal': return 'heal';
      case 'protect': return 'protect';
      case 'spy': return 'spy';
      case 'hack': return 'hack';
      case 'illusion': return 'illusion';
      case 'snipe': return 'snipe';
      case 'replay': return 'replay';
      default: return roleId;
    }
  }

  void _submitAction() {
    if (_selectedTargetId == null) return;
    final session = ref.read(gameSessionProvider);
    final roleId = session.myRoleId ?? RoleRegistry.detective;
    final socket = ref.read(socketServiceProvider);
    if (socket.isConnected) {
      socket.sendNightAction(
        actionType: _actionTypeForRole(roleId),
        targetId: _selectedTargetId,
      );
    }
    // La navigation vers le jour est gérée par le redirect (phase_changed du serveur).
    if (!mounted) return;
    context.go('/${AppConstants.routeGameDay}');
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final session = ref.watch(gameSessionProvider);
    final currentRoleId = session.myRoleId ?? RoleRegistry.detective;
    final players = session.alivePlayers.isEmpty
        ? [
            _PlayerSlot(id: '1', name: 'Joueur 1'),
            _PlayerSlot(id: '2', name: 'Joueur 2'),
            _PlayerSlot(id: '3', name: 'Joueur 3'),
          ]
        : session.alivePlayers.map((p) => _PlayerSlot(id: p.id, name: p.name)).toList();
    final remaining = session.phaseEndTimeMs != null
        ? ((session.phaseEndTimeMs! - DateTime.now().millisecondsSinceEpoch) / 1000).ceil().clamp(0, _phaseDuration)
        : _remaining;
    final isSpectator = session.isSpectator;
    final tutorialDone = ref.watch(gameTutorialDoneProvider).valueOrNull ?? true;
    final role = RoleRegistry.get(currentRoleId);
    final roleName = role?.name ?? currentRoleId;
    final nightTip = AppStrings.get(locale, 'tutorial_night_tip').replaceAll('%s', roleName);

    if (isSpectator) {
      return Scaffold(
        backgroundColor: const Color(0xFF050608),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.visibility_rounded, size: 64, color: AppTheme.primaryAmber.withValues(alpha: 0.6)),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.get(locale, 'spectator_night_title'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primaryAmber,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.get(locale, 'spectator_night_desc'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${remaining}s', style: TextStyle(color: AppTheme.primaryAmber, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF050608),
      body: SafeArea(
        child: Column(
          children: [
            if (!tutorialDone) ...[
              TutorialBanner(
                message: nightTip,
                locale: locale,
                onGotIt: () async {
                  await setGameTutorialDone(true);
                  if (mounted) ref.invalidate(gameTutorialDoneProvider);
                },
              ),
            ],
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.get(locale, 'phase_night_title'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primaryAmber,
                        ),
                  ),
                  Container(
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
            ),
            Builder(
              builder: (context) {
                final role = RoleRegistry.get(currentRoleId);
                return GlowCard(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryAmber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.shield_rounded,
                            size: 32,
                            color: AppTheme.primaryAmber,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                role?.name ?? currentRoleId,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                role?.description ?? '',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white54,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                AppStrings.get(locale, 'phase_night_subtitle'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: players.length,
                itemBuilder: (context, i) {
                  final p = players[i];
                  final selected = _selectedTargetId == p.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlowCard(
                      onTap: () => setState(() => _selectedTargetId = p.id),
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
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedTargetId != null ? _submitAction : null,
                  child: const Text('Valider'),
                ),
              ),
            ),
          ],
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
