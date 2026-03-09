import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../shared/widgets/glow_background.dart';

/// Rituel d'entrée puis countdown 3–2–1 et redirection vers Nuit.
class CountdownScreen extends ConsumerStatefulWidget {
  const CountdownScreen({super.key});

  @override
  ConsumerState<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends ConsumerState<CountdownScreen>
    with SingleTickerProviderStateMixin {
  static const _ritualVoiceAsset = 'sounds/voice/ritual_voice.ogg';
  static const _ritualFallbackVoiceAsset = 'sounds/voice/splash_voice.ogg';

  bool _ritualDone = false;
  late AnimationController _controller;
  late Animation<double> _scale;
  int _currentNumber = 3;
  AudioPlayer? _ritualPlayer;

  @override
  void initState() {
    super.initState();
    _playRitualVoice();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.countdownStepDuration,
    );
    _scale = Tween<double>(begin: 0.5, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  Future<void> _playRitualVoice() async {
    try {
      _ritualPlayer = AudioPlayer();
      await _ritualPlayer!.play(AssetSource(_ritualVoiceAsset));
    } catch (_) {
      try {
        await _ritualPlayer?.play(AssetSource(_ritualFallbackVoiceAsset));
      } catch (_) {}
    }
  }

  void _enterGame() {
    if (_ritualDone) return;
    _ritualPlayer?.stop();
    setState(() => _ritualDone = true);
    _runCountdown();
  }

  Future<void> _runCountdown() async {
    for (int i = AppConstants.countdownSteps; i >= 1; i--) {
      if (!mounted) return;
      setState(() => _currentNumber = i);
      _controller.forward(from: 0);
      await Future.delayed(AppConstants.countdownStepDuration);
    }
    if (!mounted) return;
    context.go('/${AppConstants.routeGameNight}');
  }

  @override
  void dispose() {
    _ritualPlayer?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (!_ritualDone) {
      return Scaffold(
        backgroundColor: const Color(0xFF050608),
        body: GlowBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Text(
                    AppStrings.get(locale, 'ritual_welcome'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.primaryAmber,
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppStrings.get(locale, 'ritual_role'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white70,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.get(locale, 'ritual_trust'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.primaryAmber.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _enterGame,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(AppStrings.get(locale, 'ritual_enter')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: GlowBackground(
        child: Center(
          child: AnimatedBuilder(
            animation: _scale,
            builder: (context, child) {
              return Transform.scale(
                scale: _scale.value,
                child: Text(
                  '$_currentNumber',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 120,
                        color: AppTheme.primaryAmber,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
