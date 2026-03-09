import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_provider.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../shared/widgets/glow_card.dart';

/// Classement ELO : rang, pseudo, rating, parties. Données depuis GET /leaderboard.
class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  List<LeaderboardEntry>? _entries;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final client = ref.read(apiClientProvider);
      final list = await client.getLeaderboard();
      if (mounted) setState(() { _entries = list; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classement'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: GlowBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Classement ELO',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.primaryAmber,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les joueurs sont classés par rating.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white54,
                  ),
            ),
            const SizedBox(height: 24),
            if (_loading)
              Center(child: Padding(padding: const EdgeInsets.all(24), child: CircularProgressIndicator(color: AppTheme.primaryAmber)))
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(_error!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.red)),
                    const SizedBox(height: 16),
                    OutlinedButton(onPressed: _load, child: const Text('Réessayer')),
                  ],
                ),
              )
            else
              _LeaderboardList(entries: _entries ?? []),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardList extends StatelessWidget {
  const _LeaderboardList({required this.entries});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text('Aucun joueur au classement.', style: Theme.of(context).textTheme.bodyMedium),
      );
    }
    return Column(
      children: entries.map((e) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GlowCard(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: e.rank <= 3 ? AppTheme.primaryAmber.withValues(alpha: 0.3) : AppTheme.surfaceCard,
              child: Text(
                '${e.rank}',
                style: TextStyle(
                  color: e.rank <= 3 ? AppTheme.primaryAmber : Colors.white54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(e.displayName ?? 'Joueur ${e.userId.length > 6 ? e.userId.substring(0, 6) : e.userId}'),
            subtitle: Text('${e.gamesPlayed} parties'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${e.rating}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.primaryAmber,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text('ELO', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white54)),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }
}
