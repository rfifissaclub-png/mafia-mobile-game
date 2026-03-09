import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/game_session/game_session_provider.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../shared/widgets/glow_background.dart';
import '../../../networking/socket/socket_provider.dart';

/// Lobby : connexion serveur, liste joueurs (état réel), code salle, Lancer / Prêt / Quitter.
class LobbyScreen extends ConsumerStatefulWidget {
  const LobbyScreen({
    super.key,
    required this.roomId,
    required this.isHost,
    this.serverUrl,
  });

  final String roomId;
  final bool isHost;
  final String? serverUrl;

  @override
  ConsumerState<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends ConsumerState<LobbyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final roomId = widget.roomId;
      if (roomId != 'local-host' && roomId != 'party') {
        ref.read(gameSessionProvider.notifier).ensureConnectAndJoin(
              serverUrl: widget.serverUrl,
              roomId: roomId,
              isHost: widget.isHost,
            );
      }
    });
  }

  void _startGame(BuildContext context, WidgetRef ref) {
    ref.read(socketServiceProvider).startGame();
  }

  void _copyCode(BuildContext context, String code) {
    if (code.isEmpty) return;
    Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Code copié')),
      );
    }
  }

  void _quit() {
    final session = ref.read(gameSessionProvider);
    if (session.roomId != null && session.serverUrl != null) {
      ref.read(gameSessionProvider.notifier).leaveRoom();
    }
    context.go('/${AppConstants.routeHome}');
  }

  @override
  Widget build(BuildContext context) {
    final roomId = widget.roomId;
    final isHost = widget.isHost;
    final session = ref.watch(gameSessionProvider);
    final myId = ref.watch(authUserProvider).value?.userId;

    final effectiveRoomId = session.roomId ?? roomId;
    final showCode = effectiveRoomId != 'local-host' && effectiveRoomId != 'online' && effectiveRoomId != 'party';
    String codeDisplay = effectiveRoomId == 'create' || effectiveRoomId.isEmpty
        ? (session.roomId ?? '…')
        : effectiveRoomId.toUpperCase();
    if (codeDisplay.isEmpty) codeDisplay = '…';

    final players = session.players.isEmpty && (roomId == 'local-host' || roomId == 'party')
        ? [
            _Player(name: 'Vous', isReady: true, isMe: true),
            _Player(name: 'Joueur 2', isReady: true, isMe: false),
            _Player(name: 'Joueur 3', isReady: false, isMe: false),
          ]
        : session.players
            .map((p) => _Player(
                  name: p.name,
                  isReady: p.isReady,
                  isMe: p.id == myId,
                ))
            .toList();
    if (players.isEmpty && session.pendingJoin != null) {
      players.add(_Player(name: 'Vous', isReady: true, isMe: true));
    }

    final connecting = session.pendingJoin != null && !session.isConnected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salle de jeu'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _quit,
        ),
      ),
      body: GlowBackground(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (session.error != null) ...[
                Material(
                  color: Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(child: Text(session.error!, style: const TextStyle(color: Colors.red))),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => ref.read(gameSessionProvider.notifier).clearError(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (showCode) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryAmber.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Code : ',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        codeDisplay.length > 1 ? codeDisplay : (session.roomId ?? codeDisplay),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.primaryAmber,
                              letterSpacing: (session.roomId ?? codeDisplay).length > 1 ? 4 : 0,
                            ),
                      ),
                      if (effectiveRoomId != 'create' && (session.roomId ?? effectiveRoomId).isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.copy_rounded, size: 20),
                          onPressed: () => _copyCode(context, session.roomId ?? effectiveRoomId),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
              if (connecting)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.primaryAmber),
                        const SizedBox(height: 16),
                        const Text('Connexion…'),
                      ],
                    ),
                  ),
                )
              else ...[
                Text(
                  'Joueurs (${players.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: players.length,
                    itemBuilder: (context, i) {
                      final p = players[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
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
                            child: Icon(
                              p.isReady ? Icons.check_rounded : Icons.schedule_rounded,
                              color: AppTheme.primaryAmber,
                              size: 22,
                            ),
                          ),
                          title: Text(p.name),
                          subtitle: Text(p.isReady ? 'Prêt' : 'En attente'),
                          trailing: isHost && !p.isMe
                              ? IconButton(
                                  icon: const Icon(Icons.person_remove_rounded),
                                  onPressed: () {},
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                if (isHost)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: players.length >= 2 ? () => _startGame(context, ref) : null,
                      child: Text(players.length >= 2 ? 'Lancer la partie' : 'En attente de joueurs (min. 2)'),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Vous êtes prêt')),
                        );
                      },
                      child: const Text('Prêt'),
                    ),
                  ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _quit,
                  child: const Text('Quitter'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Player {
  _Player({required this.name, required this.isReady, required this.isMe});
  final String name;
  final bool isReady;
  final bool isMe;
}
