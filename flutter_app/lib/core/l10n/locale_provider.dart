import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _localeKey = 'app_locale';

/// Locales supportés : Arabe (RTL), Français, Anglais.
abstract final class AppLocales {
  static const Locale arabic = Locale('ar');
  static const Locale french = Locale('fr');
  static const Locale english = Locale('en');

  static const List<Locale> supported = [french, english, arabic];

  static String languageCodeToDisplayName(String code) {
    switch (code) {
      case 'ar':
        return 'العربية';
      case 'fr':
        return 'Français';
      case 'en':
        return 'English';
      default:
        return code;
    }
  }
}

/// Fournit la locale courante (persistée). Défaut : français.
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(AppLocales.french) {
    _load();
  }

  static const Map<String, String> _codeToStorage = {
    'ar': 'ar',
    'fr': 'fr',
    'en': 'en',
  };

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    if (code != null && _codeToStorage.containsKey(code)) {
      state = Locale(code);
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!AppLocales.supported.contains(locale)) return;
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }
}
