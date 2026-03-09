import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_service.dart';
import 'firebase_auth_service.dart';
import 'mock_auth_service.dart';

/// Fournit le service d'auth. Firebase si initialisé, sinon Mock (dev/guest).
final authServiceProvider = Provider<AuthService>((ref) {
  if (Firebase.apps.isNotEmpty) {
    try {
      return FirebaseAuthService();
    } catch (_) {
      return MockAuthService();
    }
  }
  return MockAuthService();
});

/// État utilisateur courant (null = non connecté).
final authUserProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
