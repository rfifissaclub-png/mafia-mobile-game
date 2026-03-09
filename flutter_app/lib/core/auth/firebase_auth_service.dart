import 'dart:async';
import 'auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Implémentation Firebase Auth du [AuthService]. Initialiser Firebase dans main() avant utilisation.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService() {
    _currentUser = _userFromFirebase(FirebaseAuth.instance.currentUser);
    FirebaseAuth.instance.authStateChanges().listen((u) {
      _currentUser = _userFromFirebase(u);
      _controller.add(_currentUser);
    });
  }

  @override
  AuthUser? get currentUser => _currentUser;
  AuthUser? _currentUser;

  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    final google = GoogleSignIn();
    final account = await google.signIn();
    if (account == null) throw Exception('Connexion Google annulée');
    final auth = await account.authentication;
    final cred = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    final result = await FirebaseAuth.instance.signInWithCredential(cred);
    final u = _userFromFirebase(result.user);
    if (u == null) throw Exception('Utilisateur invalide');
    _currentUser = u;
    _controller.add(u);
    return u;
  }

  @override
  Future<AuthUser> signInWithEmail(String email, String password) async {
    final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final u = _userFromFirebase(result.user);
    if (u == null) throw Exception('Utilisateur invalide');
    _currentUser = u;
    _controller.add(u);
    return u;
  }

  @override
  Future<AuthUser> signUpWithEmail(
      String email, String password, String displayName) async {
    final result =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user?.updateDisplayName(displayName);
    final u = _userFromFirebase(result.user);
    if (u == null) throw Exception('Utilisateur invalide');
    _currentUser = u;
    _controller.add(u);
    return u;
  }

  @override
  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Stream<AuthUser?> get authStateChanges => _controller.stream;

  static AuthUser? _userFromFirebase(User? user) {
    if (user == null) return null;
    return AuthUser(
      userId: user.uid,
      displayName:
          user.displayName ?? user.email ?? 'Player',
      email: user.email,
      photoUrl: user.photoURL,
    );
  }
}
