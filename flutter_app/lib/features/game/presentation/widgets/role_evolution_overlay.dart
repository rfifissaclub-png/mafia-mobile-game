import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../game_engine/game_engine.dart';

/// Overlay affiché quand un rôle évolue (ex. Détective → Maître Détective).
class RoleEvolutionOverlay extends StatefulWidget {
  const RoleEvolutionOverlay({
    super.key,
    required this.newRoleId,
    required this.title,
    required this.onDismiss,
  });

  final String newRoleId;
  final String title;
  final VoidCallback onDismiss;

  @override
  State<RoleEvolutionOverlay> createState() => _RoleEvolutionOverlayState();
}

class _RoleEvolutionOverlayState extends State<RoleEvolutionOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roleName = RoleRegistry.get(widget.newRoleId)?.name ?? widget.title;

    return Material(
      color: Colors.black54,
      child: Center(
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primaryAmber, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.glowAmber,
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 48, color: AppTheme.primaryAmber),
                const SizedBox(height: 16),
                Text(
                  'Évolution',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white54,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  roleName,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppTheme.primaryAmber,
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: widget.onDismiss,
                  child: const Text('Continuer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
