import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../shared/widgets/glow_card.dart';
import '../../../networking/socket/socket_provider.dart';
import '../../../core/auth/auth_provider.dart';

/// Page En ligne : rejoindre par code, créer une partie.
/// Salles publiques / matchmaking : à finaliser plus tard.
class OnlineScreen extends ConsumerStatefulWidget {
  const OnlineScreen({super.key});

  @override
  ConsumerState<OnlineScreen> createState() => _OnlineScreenState();
}

class _OnlineScreenState extends ConsumerState<OnlineScreen> {
  final _codeController = TextEditingController();
  final _codeFocus = FocusNode();
  bool _connecting = false;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _joinByCode() {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _error = 'Entrez un code partie');
      return;
    }
    setState(() { _error = null; _connecting = true; });
    final socket = ref.read(socketServiceProvider);
    final auth = ref.read(authUserProvider).value;
    if (auth != null && socket.isConnected) {
      socket.joinRoom(code);
    }
    if (!mounted) return;
    setState(() => _connecting = false);
    context.push('/${AppConstants.routeLobby}?roomId=${Uri.encodeComponent(code)}&host=false');
  }

  void _createParty() {
    setState(() { _error = null; _connecting = true; });
    final socket = ref.read(socketServiceProvider);
    final auth = ref.read(authUserProvider).value;
    if (auth != null && socket.isConnected) {
      socket.createRoom();
    }
    if (!mounted) return;
    setState(() => _connecting = false);
    context.push('/${AppConstants.routeLobby}?roomId=create&host=true');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jouer en ligne'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: GlowBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryAmber.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.public_rounded, size: 32, color: AppTheme.primaryAmber),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Parties en ligne',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rejoignez avec un code ou créez une salle',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              GlowCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Rejoindre avec un code',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Demandez le code à l’organisateur de la partie.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _codeController,
                        focusNode: _codeFocus,
                        decoration: InputDecoration(
                          hintText: 'Ex. ABC123',
                          border: const OutlineInputBorder(),
                          errorText: _error,
                          prefixIcon: const Icon(Icons.vpn_key_rounded),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => _joinByCode(),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _connecting ? null : _joinByCode,
                          icon: _connecting
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryAmber),
                                )
                              : const Icon(Icons.login_rounded, size: 20),
                          label: Text(_connecting ? 'Connexion…' : 'Rejoindre'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              GlowCard(
                onTap: _connecting ? null : _createParty,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryAmber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.add_circle_rounded, size: 28, color: AppTheme.primaryAmber),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Créer une partie',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Vous serez l’hôte. Partager le code aux joueurs.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Salles publiques',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              GlowCard(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.groups_rounded, size: 48, color: Colors.white24),
                      const SizedBox(height: 12),
                      Text(
                        'Liste des salles publiques',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bientôt disponible : parcourir et rejoindre des parties ouvertes.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Bientôt disponible')),
                          );
                        },
                        child: const Text('Voir les salles'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
