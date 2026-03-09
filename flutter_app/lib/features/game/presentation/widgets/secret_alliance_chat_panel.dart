import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../networking/socket/socket_events.dart';
import '../../../../networking/socket/socket_provider.dart';

/// Message du chat d'alliance secrète.
class AllianceChatMessage {
  const AllianceChatMessage({
    required this.playerId,
    required this.displayName,
    required this.message,
    required this.timestamp,
  });
  final String playerId;
  final String displayName;
  final String message;
  final int timestamp;

  factory AllianceChatMessage.fromJson(Map<String, dynamic> json) {
    return AllianceChatMessage(
      playerId: json['playerId'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      message: json['message'] as String? ?? '',
      timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Panneau de chat d'alliance : visible pour les membres d'une alliance (nuit ou jour selon règles).
class SecretAllianceChatPanel extends ConsumerStatefulWidget {
  const SecretAllianceChatPanel({
    super.key,
    this.allianceId,
    this.allianceName = 'Alliance',
  });

  final String? allianceId;
  final String allianceName;

  @override
  ConsumerState<SecretAllianceChatPanel> createState() => _SecretAllianceChatPanelState();
}

class _SecretAllianceChatPanelState extends ConsumerState<SecretAllianceChatPanel> {
  final List<AllianceChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _listenAllianceChat();
  }

  void _listenAllianceChat() {
    ref.read(socketServiceProvider).events.listen((e) {
      if (e.name == SocketEvents.allianceChat && mounted) {
        final m = AllianceChatMessage.fromJson(Map<String, dynamic>.from(e.payload as Map));
        setState(() => _messages.add(m));
      }
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref.read(socketServiceProvider).sendAllianceChat(text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.allianceId == null) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryAmber.withValues(alpha: 0.4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.group_rounded, color: AppTheme.primaryAmber, size: 20),
                const SizedBox(width: 8),
                Text(widget.allianceName, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.primaryAmber)),
              ],
            ),
          ),
          const Divider(height: 1),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 160),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                      children: [
                        TextSpan(text: '${m.displayName}: ', style: TextStyle(color: AppTheme.primaryAmber)),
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
                    decoration: InputDecoration(
                      hintText: 'Message alliance...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    style: const TextStyle(color: Colors.white),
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
