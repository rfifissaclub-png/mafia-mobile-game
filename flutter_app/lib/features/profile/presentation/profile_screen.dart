import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../shared/widgets/glow_card.dart';
import '../../../core/auth/auth_provider.dart';

/// Profil : avatar, pseudo, niveau/XP, Stats, Amis, Achievements, Paramètres, Déconnexion.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: GlowBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppTheme.surfaceCard,
                child: Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: AppTheme.primaryAmber,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Joueur',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                'Niveau 1 • 0 / 500 XP',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white54,
                    ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: 0.2,
                  minHeight: 8,
                  backgroundColor: AppTheme.surfaceCard,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryAmber),
                ),
              ),
              const SizedBox(height: 32),
              GlowCard(
                onTap: () => context.push('/${AppConstants.routeStats}'),
                child: ListTile(
                  leading: Icon(Icons.bar_chart_rounded, color: AppTheme.primaryAmber),
                  title: const Text('Statistiques'),
                  subtitle: const Text('Parties, victoires, rôles préférés'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ),
              const SizedBox(height: 12),
              GlowCard(
                onTap: () => context.push('/${AppConstants.routeLeaderboard}'),
                child: ListTile(
                  leading: Icon(Icons.emoji_events_rounded, color: AppTheme.primaryAmber),
                  title: const Text('Classement'),
                  subtitle: const Text('Classement ELO et classement mondial'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ),
              const SizedBox(height: 12),
              GlowCard(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bientôt disponible')),
                  );
                },
                child: ListTile(
                  leading: Icon(Icons.people_rounded, color: AppTheme.primaryAmber),
                  title: const Text('Amis'),
                  subtitle: const Text('Liste et invitations'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ),
              const SizedBox(height: 12),
              GlowCard(
                onTap: () => context.push('/${AppConstants.routeAchievements}'),
                child: ListTile(
                  leading: Icon(Icons.emoji_events_rounded, color: AppTheme.primaryAmber),
                  title: const Text('Succès'),
                  subtitle: const Text('Achievements débloqués'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ),
              const SizedBox(height: 12),
              GlowCard(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bientôt disponible')),
                  );
                },
                child: ListTile(
                  leading: Icon(Icons.history_rounded, color: AppTheme.primaryAmber),
                  title: const Text('Historique des parties'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => context.push('/${AppConstants.routeSettings}'),
                icon: const Icon(Icons.settings_rounded, size: 20),
                label: const Text('Paramètres'),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () async {
                  await ref.read(authServiceProvider).signOut();
                  if (context.mounted) context.go('/${AppConstants.routeLogin}');
                },
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text('Déconnexion'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
