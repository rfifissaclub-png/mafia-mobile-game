/// Résultat de l'authentification (aligné avec le backend /auth/verify).
class AuthUser {
  const AuthUser({
    required this.userId,
    required this.displayName,
    this.email,
    this.photoUrl,
  });

  final String userId;
  final String displayName;
  final String? email;
  final String? photoUrl;
}

/// Contrat du service d'authentification (Firebase Auth ou Supabase).
abstract class AuthService {
  /// Utilisateur actuel (null si non connecté).
  AuthUser? get currentUser;

  /// Token ID pour les appels API et Socket handshake.
  Future<String?> getIdToken({bool forceRefresh = false});

  /// Connexion Google. Lance une exception en cas d'échec.
  Future<AuthUser> signInWithGoogle();

  /// Connexion email/mot de passe.
  Future<AuthUser> signInWithEmail(String email, String password);

  /// Création de compte email.
  Future<AuthUser> signUpWithEmail(String email, String password, String displayName);

  /// Déconnexion.
  Future<void> signOut();

  /// Stream des changements d'état (connexion/déconnexion).
  Stream<AuthUser?> get authStateChanges;
}
