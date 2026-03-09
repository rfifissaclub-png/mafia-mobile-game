import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/game_session/game_session_provider.dart';
import '../../../core/stats/game_stats_provider.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../game_engine/game_engine.dart';

/// Game Over : camp gagnant, révélation des rôles, récompenses, Rejouer / Menu.
class GameOverScreen extends ConsumerStatefulWidget {
  const GameOverScreen({
    super.key,
    required this.winnerCamp,
  });

  final String winnerCamp;

  @override
  ConsumerState<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends ConsumerState<GameOverScreen> {
  bool _statsRecorded = false;

  String _winnerTitle() {
    final camp = Camp.fromId(widget.winnerCamp);
    if (camp == Camp.mafia) return 'La Mafia l\'emporte';
    if (camp == Camp.neutral || widget.winnerCamp == 'joker') return 'Le Joker a gagné';
    return 'Le Village a gagné';
  }

  IconData _winnerIcon() {
    final camp = Camp.fromId(widget.winnerCamp);
    if (camp == Camp.mafia) return Icons.groups_rounded;
    if (camp == Camp.neutral || widget.winnerCamp == 'joker') return Icons.celebration_rounded;
    return Icons.shield_rounded;
  }

  @override
  Widget build(BuildContext context) {
    if (!_statsRecorded) {
      _statsRecorded = true;
      final session = ref.read(gameSessionProvider);
      ref.read(gameStatsProvider.notifier).recordGameEnd(
            winnerCamp: widget.winnerCamp,
            myRoleId: session.myRoleId,
          );
    }
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 32),
                Text(
                  'Fin de partie',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white54,
                      ),
                ),
                const SizedBox(height: 24),
                Icon(
                  _winnerIcon(),
                  size: 80,
                  color: AppTheme.primaryAmber,
                ),
                const SizedBox(height: 16),
                Text(
                  _winnerTitle(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.primaryAmber,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.primaryAmber.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Révélation des rôles',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      const _RoleRow(name: 'Joueur 1', roleId: RoleRegistry.mafia),
                      const _RoleRow(name: 'Joueur 2', roleId: RoleRegistry.detective),
                      const _RoleRow(name: 'Joueur 3', roleId: RoleRegistry.citizen),
                      const _RoleRow(name: 'Vous', roleId: RoleRegistry.doctor),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star_rounded, color: AppTheme.primaryAmber, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '+ 120 XP',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.primaryAmber,
                          ),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go('/${AppConstants.routeHome}'),
                    child: const Text('Rejouer'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.go('/${AppConstants.routeHome}'),
                    child: const Text('Retour au menu'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleRow extends StatelessWidget {
  const _RoleRow({required this.name, required this.roleId});

  final String name;
  final String roleId;

  @override
  Widget build(BuildContext context) {
    final roleName = RoleRegistry.get(roleId)?.name ?? roleId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            roleName,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.primaryAmber,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
