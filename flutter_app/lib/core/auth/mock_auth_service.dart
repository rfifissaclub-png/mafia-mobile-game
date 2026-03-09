import 'dart:async';
import 'auth_service.dart';

/// Implémentation mock pour développement sans Firebase : connexion "Plus tard" ou guest.
class MockAuthService implements AuthService {
  MockAuthService() {
    _controller = StreamController<AuthUser?>.broadcast();
    _controller.add(_currentUser);
  }

  @override
  AuthUser? get currentUser => _currentUser;
  AuthUser? _currentUser;
  late final StreamController<AuthUser?> _controller;

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return _currentUser?.userId;
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    _currentUser = AuthUser(userId: 'google_${DateTime.now().millisecondsSinceEpoch}', displayName: 'Player', email: null);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AuthUser> signInWithEmail(String email, String password) async {
    _currentUser = AuthUser(userId: 'email_${email.hashCode}', displayName: email.split('@').first, email: email);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AuthUser> signUpWithEmail(String email, String password, String displayName) async {
    _currentUser = AuthUser(userId: 'email_${email.hashCode}', displayName: displayName, email: email);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  /// Connexion guest (sans compte) : utilise un userId local pour Socket/API.
  Future<AuthUser> signInGuest() async {
    _currentUser = AuthUser(userId: 'guest_${DateTime.now().millisecondsSinceEpoch}', displayName: 'Joueur');
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;
}
