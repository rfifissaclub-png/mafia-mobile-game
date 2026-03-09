import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/game_session/game_session_provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../shared/widgets/glow_background.dart';

/// Cinématique d’élimination : portrait, révélation du rôle, bouton Continuer.
class EliminationScreen extends ConsumerStatefulWidget {
  const EliminationScreen({
    super.key,
    required this.targetName,
    required this.roleRevealed,
  });

  final String targetName;
  final String roleRevealed;

  @override
  ConsumerState<EliminationScreen> createState() => _EliminationScreenState();
}

class _EliminationScreenState extends ConsumerState<EliminationScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _glowController;
  late Animation<double> _flipAnimation;
  late Animation<double> _glowAnimation;
  bool _roleRevealed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _roleRevealed = true);
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.get(locale, 'phase_elimination_title'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white54,
                      ),
                ),
                const SizedBox(height: 32),
                AnimatedBuilder(
                  animation: _glowAnimation,
                  builder: (context, child) {
                    return Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withValues(alpha: _glowAnimation.value * 0.5),
                            blurRadius: 24 + _glowAnimation.value * 16,
                            spreadRadius: 2 + _glowAnimation.value * 4,
                          ),
                          BoxShadow(
                            color: AppTheme.primaryAmber.withValues(alpha: _glowAnimation.value * 0.3),
                            blurRadius: 16,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 64,
                        backgroundColor: AppTheme.surfaceCard,
                        child: Icon(
                          Icons.person_rounded,
                          size: 64,
                          color: AppTheme.primaryAmber.withValues(alpha: 0.6),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  widget.targetName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.get(locale, 'elimination_was_eliminated'),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 32),
                AnimatedBuilder(
                  animation: _flipAnimation,
                  builder: (context, child) {
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(3.14159 * _flipAnimation.value),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.primaryAmber.withValues(alpha: 0.4),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.glowAmber,
                              blurRadius: 20,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: Text(
                          _roleRevealed ? '${AppStrings.get(locale, 'elimination_role_was')} ${widget.roleRevealed}' : '???',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.primaryAmber,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    );
                  },
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.glowAmber,
                          blurRadius: 12,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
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
                        } else {
                          context.go('/${AppConstants.routeGameOver}?winner=${Uri.encodeComponent(session.winnerCamp ?? 'village')}');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(AppStrings.get(locale, 'button_continue')),
                    ),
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
