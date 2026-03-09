import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/prefs/onboarding_prefs.dart';
import '../../../shared/widgets/glow_background.dart';

/// Chemin de la voix dramatique au démarrage (optionnel).
const String _kSplashVoiceAsset = 'sounds/voice/splash_voice.ogg';

/// Écran de chargement et branding au démarrage — animations pro + voix dramatique.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _timelineController;
  late AnimationController _glowController;
  AudioPlayer? _splashPlayer;

  @override
  void initState() {
    super.initState();
    _timelineController = AnimationController(
      vsync: this,
      duration: AppConstants.splashDuration,
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _playSplashVoice();
    _timelineController.forward();
    _navigateNext();
  }

  Future<void> _playSplashVoice() async {
    try {
      _splashPlayer = AudioPlayer();
      await _splashPlayer!.play(AssetSource(_kSplashVoiceAsset));
    } catch (_) {
      // Fichier optionnel : pas d'erreur si absent
    }
  }

  Future<void> _navigateNext() async {
    await Future.delayed(AppConstants.splashDuration);
    await _splashPlayer?.stop();
    if (!mounted) return;
    final isLoggedIn = ref.read(authServiceProvider).currentUser != null;
    final onboardingDone = await isOnboardingDone();
    if (!mounted) return;
    if (isLoggedIn) {
      context.go('/${AppConstants.routeHome}');
      return;
    }
    if (onboardingDone) {
      context.go('/${AppConstants.routeLogin}');
    } else {
      context.go('/${AppConstants.routeOnboarding}');
    }
  }

  @override
  void dispose() {
    _timelineController.dispose();
    _glowController.dispose();
    _splashPlayer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlowBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Vignette sombre
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.5),
                      Colors.black.withValues(alpha: 0.85),
                    ],
                    stops: const [0.3, 0.7, 1.0],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: AnimatedBuilder(
                animation: Listenable.merge([_timelineController, _glowController]),
                builder: (context, _) {
                  final t = _timelineController.value;
                  final glow = 0.7 + 0.3 * _glowController.value;
                  final titleOpacity = _curve(t, 0.0, 0.25).clamp(0.0, 1.0);
                  final titleScale = 0.7 + 0.3 * _curve(t, 0.0, 0.3);
                  final subtitleOpacity = _curve(t, 0.2, 0.5).clamp(0.0, 1.0);
                  final subtitleSlide = (1.0 - _curve(t, 0.2, 0.5)) * 20;
                  final progressOpacity = _curve(t, 0.4, 0.65).clamp(0.0, 1.0);
                  final progressValue = t < 0.5 ? null : (t - 0.5) / 0.5;

                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Titre MAFIA — apparition + scale + lueur
                        Opacity(
                          opacity: titleOpacity,
                          child: Transform.scale(
                            scale: titleScale,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Lueur derrière le titre
                                Text(
                                  'MAFIA',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(
                                        color: AppTheme.primaryAmber
                                            .withValues(alpha: 0.25 * glow),
                                        fontSize: 52,
                                        letterSpacing: 14,
                                        fontWeight: FontWeight.w900,
                                        shadows: [
                                          Shadow(
                                            color: AppTheme.primaryAmber
                                                .withValues(alpha: 0.5),
                                            blurRadius: 24,
                                            offset: const Offset(0, 0),
                                          ),
                                        ],
                                      ),
                                ),
                                Text(
                                  'MAFIA',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(
                                        color: AppTheme.primaryAmber,
                                        fontSize: 48,
                                        letterSpacing: 12,
                                        fontWeight: FontWeight.w800,
                                        shadows: [
                                          Shadow(
                                            color: AppTheme.primaryAmber
                                                .withValues(alpha: 0.6),
                                            blurRadius: 16,
                                            offset: const Offset(0, 0),
                                          ),
                                        ],
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Sous-titre SECRET SOCIETY — fade + slide
                        Transform.translate(
                          offset: Offset(0, subtitleSlide),
                          child: Opacity(
                            opacity: subtitleOpacity,
                            child: Text(
                              'SECRET SOCIETY',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color: Colors.white.withValues(
                                        alpha: 0.85 + 0.15 * subtitleOpacity),
                                    fontSize: 16,
                                    letterSpacing: 8,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 56),
                        // Barre de chargement
                        Opacity(
                          opacity: progressOpacity,
                          child: SizedBox(
                            width: 200,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                backgroundColor: AppTheme.surfaceCard,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.primaryAmber,
                                ),
                                value: progressValue,
                                minHeight: 4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static double _curve(double t, double start, double end) {
    if (t <= start) return 0;
    if (t >= end) return 1;
    final x = (t - start) / (end - start);
    return Curves.easeOutCubic.transform(x);
  }
}
