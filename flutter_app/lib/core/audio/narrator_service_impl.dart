import 'dart:convert';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'narrator_service.dart';

/// Minimal WAV (silence) en base64 — fallback quand les assets voix sont absents.
const String _kSilentWavBase64 =
    'UklGRjIAAABXQVZFZm10IBIAAAABAAEAQB8AAEAfAAABAAgAAABmYWN0BAAAAAAAAABkYXRhAAAAAA==';

class NarratorServiceImpl implements NarratorService {
  NarratorServiceImpl() {
    _player = AudioPlayer();
    _player.setReleaseMode(ReleaseMode.stop);
    _silentWavBytes = Uint8List.fromList(base64Decode(_kSilentWavBase64));
  }

  late final AudioPlayer _player;
  late final Uint8List _silentWavBytes;
  static const String _basePath = 'sounds/voice/';

  Future<void> _playAsset(String path) async {
    try {
      await _player.play(AssetSource(path));
    } catch (_) {
      await _playSilentFallback();
    }
  }

  Future<void> _playSilentFallback() async {
    try {
      await _player.play(BytesSource(_silentWavBytes));
    } catch (_) {}
  }

  @override
  Future<void> playPhase(String phaseId) async {
    final path = _pathForPhase(phaseId);
    if (path == null) return;
    await _playAsset(path);
  }

  String? _pathForPhase(String phaseId) {
    switch (phaseId) {
      case 'night':
        return '${_basePath}night_start.ogg';
      case 'day_discussion':
      case 'day':
        return '${_basePath}day_start.ogg';
      case 'vote':
        return '${_basePath}vote_start.ogg';
      case 'elimination':
        return '${_basePath}elimination.ogg';
      case 'game_over':
        return '${_basePath}game_over_village.ogg';
      default:
        return null;
    }
  }

  @override
  Future<void> playElimination(String playerName, String roleName) async {
    await _playAsset('${_basePath}elimination.ogg');
  }

  @override
  Future<void> playGameOver(String winnerCampId) async {
    String? path;
    if (winnerCampId == 'village') path = '${_basePath}game_over_village.ogg';
    if (winnerCampId == 'mafia') path = '${_basePath}game_over_mafia.ogg';
    if (winnerCampId == 'joker') path = '${_basePath}game_over_joker.ogg';
    if (path != null) await _playAsset(path);
  }

  @override
  void stop() {
    _player.stop();
  }
}
