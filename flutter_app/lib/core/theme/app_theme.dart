import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Thème sombre premium — MAFIA: SECRET SOCIETY
/// Fonds noirs/bleu très foncé, accents ambre/doré, lueur sur les éléments clés.
class AppTheme {
  AppTheme._();

  static const Color _surfaceDark = Color(0xFF0A0A0C);
  static const Color _surfaceCard = Color(0xFF14151A);
  static const Color _primaryAmber = Color(0xFFD4A012);
  static const Color _primaryAmberDim = Color(0xFF8B6914);
  static const Color _glowAmber = Color(0x33D4A012);
  static const Color _onSurface = Color(0xFFE8E6E3);
  static const Color _onSurfaceVariant = Color(0xFF9E9B97);
  static const Color _error = Color(0xFFCF6679);

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: _primaryAmber,
        onPrimary: _surfaceDark,
        primaryContainer: _primaryAmberDim,
        surface: _surfaceDark,
        onSurface: _onSurface,
        onSurfaceVariant: _onSurfaceVariant,
        error: _error,
        onError: _surfaceDark,
        outline: _onSurfaceVariant.withValues(alpha: 0.4),
      ),
      scaffoldBackgroundColor: _surfaceDark,
      textTheme: _textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          color: _onSurface,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: _onSurface),
      ),
      cardTheme: CardThemeData(
        color: _surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: _primaryAmber.withValues(alpha: 0.15), width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryAmber,
          foregroundColor: _surfaceDark,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: _textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _primaryAmber,
          side: const BorderSide(color: _primaryAmber),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceCard,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _onSurfaceVariant.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryAmber, width: 1.5),
        ),
        labelStyle: const TextStyle(color: _onSurfaceVariant),
        hintStyle: const TextStyle(color: _onSurfaceVariant),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _surfaceCard,
        selectedItemColor: _primaryAmber,
        unselectedItemColor: _onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  static TextTheme get _textTheme {
    final base = GoogleFonts.spaceGroteskTextTheme();
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: _onSurface,
        letterSpacing: -0.5,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: _primaryAmber,
      ),
      titleLarge: base.titleLarge?.copyWith(color: _onSurface, fontWeight: FontWeight.w600),
      titleMedium: base.titleMedium?.copyWith(color: _onSurface),
      bodyLarge: base.bodyLarge?.copyWith(color: _onSurface),
      bodyMedium: base.bodyMedium?.copyWith(color: _onSurfaceVariant),
      labelLarge: base.labelLarge?.copyWith(color: _onSurface, fontWeight: FontWeight.w600),
    );
  }

  /// Couleur de lueur pour effets glow
  static Color get glowAmber => _glowAmber;
  static Color get primaryAmber => _primaryAmber;
  static Color get surfaceCard => _surfaceCard;
}
