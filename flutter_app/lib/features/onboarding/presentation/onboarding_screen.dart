import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/prefs/onboarding_prefs.dart';
import '../../../shared/widgets/glow_background.dart';

final _pages = [
  (
    title: 'Le village dort',
    subtitle: 'Des rôles secrets se cachent parmi les habitants. La Mafia agit la nuit, le Village se défend le jour.',
    icon: Icons.nightlight_round,
  ),
  (
    title: 'Nuit & Jour',
    subtitle: 'La nuit : pouvoirs et meurtres. Le jour : discussions et vote pour éliminer un suspect.',
    icon: Icons.wb_twilight_rounded,
  ),
  (
    title: 'Trois façons de jouer',
    subtitle: 'Local : appareils proches. En ligne : matchmaking mondial. Party : ambiance cinématique en groupe.',
    icon: Icons.groups_rounded,
  ),
];

/// Onboarding en 3 écrans + CTA vers connexion.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  void _onPageChanged(int i) => setState(() => _currentPage = i);

  void _goToLogin() {
    setOnboardingDone(true);
    context.go('/${AppConstants.routeLogin}');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _goToLogin,
                  child: const Text('Passer'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final p = _pages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            p.icon,
                            size: 80,
                            color: AppTheme.primaryAmber,
                          ),
                          const SizedBox(height: 32),
                          Text(
                            p.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            p.subtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.white70,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? AppTheme.primaryAmber
                          : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _currentPage == _pages.length - 1
                        ? _goToLogin
                        : () => _pageController.nextPage(
                              duration: AppConstants.pageTransitionDuration,
                              curve: Curves.easeInOut,
                            ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? 'Jouer' : 'Suivant',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
