import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../config/api_config.dart';
import 'voice_chat_service.dart';

/// Implémentation Agora du [VoiceChatService].
/// Token récupéré via API GET /voice/token (roomId) ; App ID dans [ApiConfig.agoraAppId].
class AgoraVoiceService implements VoiceChatService {
  AgoraVoiceService() {
    _errors = StreamController<VoiceChatError>.broadcast();
  }

  @override
  bool isMuted = true;

  late final StreamController<VoiceChatError> _errors;
  RtcEngine? _engine;

  @override
  Future<void> join({
    required String token,
    required String channel,
    int? uid,
  }) async {
    if (_engine != null) await leave();
    const appId = ApiConfig.agoraAppId;
    if (appId.isEmpty) {
      _errors.add(VoiceChatError('NO_APP_ID', 'Agora App ID non configuré'));
      return;
    }
    try {
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(const RtcEngineContext(appId: ApiConfig.agoraAppId));
      await _engine!.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      await _engine!.joinChannel(
        token: token,
        channelId: channel,
        uid: uid ?? 0,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          autoSubscribeAudio: true,
        ),
      );
      isMuted = false;
    } catch (e) {
      _errors.add(VoiceChatError('JOIN_FAILED', e.toString()));
    }
  }

  @override
  Future<void> leave() async {
    await _engine?.leaveChannel();
    await _engine?.release();
    _engine = null;
  }

  @override
  Future<void> setMuted(bool muted) async {
    isMuted = muted;
    await _engine?.muteLocalAudioStream(muted);
  }

  @override
  Stream<VoiceChatError> get errors => _errors.stream;
}
