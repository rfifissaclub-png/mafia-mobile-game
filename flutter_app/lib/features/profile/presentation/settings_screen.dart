import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/glow_background.dart';

/// Paramètres : langue (FR / EN / AR), Comment jouer, son, notifications.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get(locale, 'settings_title')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: GlowBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ListTile(
              leading: Icon(Icons.language_rounded, color: AppTheme.primaryAmber),
              title: Text(AppStrings.get(locale, 'language')),
              subtitle: Text(AppLocales.languageCodeToDisplayName(locale.languageCode)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => _showLanguagePicker(context, ref),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.menu_book_rounded, color: AppTheme.primaryAmber),
              title: Text(AppStrings.get(locale, 'how_to_play')),
              subtitle: Text(AppStrings.get(locale, 'how_to_play_subtitle')),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => context.push('/${AppConstants.routeHowToPlay}'),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.volume_up_rounded, color: AppTheme.primaryAmber),
              title: Text(AppStrings.get(locale, 'sound')),
              subtitle: Text(AppStrings.get(locale, 'sound_subtitle')),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.get(locale, 'coming_soon'))),
                );
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.notifications_rounded, color: AppTheme.primaryAmber),
              title: Text(AppStrings.get(locale, 'notifications')),
              subtitle: Text(AppStrings.get(locale, 'notifications_subtitle')),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.get(locale, 'coming_soon'))),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    final locale = ref.read(localeProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.get(locale, 'language'),
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      color: AppTheme.primaryAmber,
                    ),
              ),
              const SizedBox(height: 16),
              _langTile(ctx, ref, const Locale('fr'), 'Français', 'FR'),
              _langTile(ctx, ref, const Locale('en'), 'English', 'EN'),
              _langTile(ctx, ref, const Locale('ar'), 'العربية', 'AR'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _langTile(
    BuildContext context,
    WidgetRef ref,
    Locale value,
    String label,
    String code,
  ) {
    final current = ref.watch(localeProvider);
    final isSelected = current.languageCode == value.languageCode;
    return ListTile(
      leading: Icon(
        isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
        color: isSelected ? AppTheme.primaryAmber : Colors.white54,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppTheme.primaryAmber : null,
          fontWeight: isSelected ? FontWeight.w600 : null,
        ),
      ),
      onTap: () async {
        await ref.read(localeProvider.notifier).setLocale(value);
        if (context.mounted) Navigator.of(context).pop();
      },
    );
  }
}
