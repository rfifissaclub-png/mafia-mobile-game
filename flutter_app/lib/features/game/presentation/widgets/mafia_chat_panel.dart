import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../networking/socket/socket_events.dart';
import '../../../../networking/socket/socket_service.dart';

/// Message reçu dans le chat mafia.
class MafiaChatMessage {
  const MafiaChatMessage({
    required this.playerId,
    required this.displayName,
    required this.message,
    required this.timestamp,
  });

  final String playerId;
  final String displayName;
  final String message;
  final int timestamp;

  factory MafiaChatMessage.fromJson(Map<String, dynamic> json) {
    return MafiaChatMessage(
      playerId: json['playerId'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      message: json['message'] as String? ?? '',
      timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Panneau de chat mafia : visible uniquement pour les joueurs mafia pendant la nuit.
/// Affiche les messages et un champ d’envoi. Envoyer via SocketService.emit('mafia_chat', { message }).
class MafiaChatPanel extends StatefulWidget {
  const MafiaChatPanel({
    super.key,
    required this.socketService,
    required this.isMafia,
    this.maxHeight = 200,
  });

  final SocketService socketService;
  final bool isMafia;
  final double maxHeight;

  @override
  State<MafiaChatPanel> createState() => _MafiaChatPanelState();
}

class _MafiaChatPanelState extends State<MafiaChatPanel> {
  final List<MafiaChatMessage> _messages = [];
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.socketService.events.listen((event) {
      if (event.name == SocketEvents.mafiaChat && event.payload != null) {
        final msg = MafiaChatMessage.fromJson(Map<String, dynamic>.from(event.payload as Map));
        if (mounted) setState(() => _messages.add(msg));
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_scrollController.hasClients) _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.socketService.sendMafiaChat(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isMafia) return const SizedBox.shrink();

    return Container(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Icon(Icons.group_rounded, color: Colors.red.shade300, size: 20),
                const SizedBox(width: 6),
                Text('Chat Mafia', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.red.shade300)),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                      children: [
                        TextSpan(text: '${m.displayName}: ', style: TextStyle(color: AppTheme.primaryAmber, fontWeight: FontWeight.w600)),
                        TextSpan(text: m.message),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Message...',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded),
                  color: AppTheme.primaryAmber,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
