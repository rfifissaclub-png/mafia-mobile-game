import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../shared/widgets/glow_background.dart';

/// Page « Comment jouer » : règles, objectifs, phases, rôles. FR / EN / AR.
class HowToPlayScreen extends ConsumerWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(locale, 'how_to_play_title')),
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
              _section(
                context,
                locale,
                AppStrings.get(locale, 'how_to_play_intro'),
                isIntro: true,
              ),
              const SizedBox(height: 24),
              _sectionTitle(context, locale, 'section_objective'),
              const SizedBox(height: 8),
              _section(
                context,
                locale,
                AppStrings.get(locale, 'section_objective_text'),
              ),
              const SizedBox(height: 24),
              _sectionTitle(context, locale, 'section_phases'),
              const SizedBox(height: 8),
              _section(
                context,
                locale,
                AppStrings.get(locale, 'section_phases_text'),
              ),
              const SizedBox(height: 24),
              _sectionTitle(context, locale, 'section_roles'),
              const SizedBox(height: 8),
              _section(
                context,
                locale,
                AppStrings.get(locale, 'section_roles_text'),
              ),
              const SizedBox(height: 24),
              _sectionTitle(context, locale, 'section_tips'),
              const SizedBox(height: 8),
              _section(
                context,
                locale,
                AppStrings.get(locale, 'section_tips_text'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, Locale locale, String key) {
    return Text(
      AppStrings.get(locale, key),
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.primaryAmber,
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _section(
    BuildContext context,
    Locale locale,
    String text, {
    bool isIntro = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryAmber.withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              height: 1.5,
              color: Colors.white.withValues(alpha: 0.95),
              fontWeight: isIntro ? FontWeight.w500 : null,
            ),
      ),
    );
  }
}
