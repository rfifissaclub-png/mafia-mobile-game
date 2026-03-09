import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'agora_voice_service.dart';
import 'voice_chat_service.dart';

/// Fournit le service de chat vocal (Agora). Utilisé par la phase jour pour PTT / mute.
final voiceChatServiceProvider = Provider<VoiceChatService>((ref) {
  return AgoraVoiceService();
});
