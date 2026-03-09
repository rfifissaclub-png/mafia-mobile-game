import 'package:flutter/material.dart';

/// Durées et courbes d'animation standard pour l'app.
abstract final class AppAnimations {
  AppAnimations._();

  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration long = Duration(milliseconds: 500);
  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration eliminationReveal = Duration(milliseconds: 800);

  static const Curve defaultCurve = Curves.easeInOut;
  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve reverse = Curves.easeInCubic;
}
