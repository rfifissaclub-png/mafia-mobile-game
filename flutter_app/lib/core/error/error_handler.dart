import 'package:flutter/foundation.dart';
import '../constants/error_codes.dart';

/// Gestionnaire d'erreurs global : capture les erreurs Flutter et les erreurs Socket.
void initErrorHandler() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kReleaseMode) {
      // En production : envoyer à Crashlytics / Sentry
      // FirebaseCrashlytics.instance.recordFlutterError(details);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kReleaseMode) {
      // FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    return true;
  };
}

/// Message utilisateur à partir du code d'erreur Socket ou REST.
String userMessageFromCode(String code, [String? fallback]) {
  return ErrorCodes.userMessage(code) ?? fallback ?? 'Une erreur est survenue.';
}
