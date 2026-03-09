import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/auth/mock_auth_service.dart';
import '../../../shared/widgets/glow_background.dart';

/// Connexion Google / Email. Pour l’instant navigation directe vers Home.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _loading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'MAFIA: SECRET SOCIETY',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.primaryAmber,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Connectez-vous pour jouer en ligne et sauvegarder votre progression.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(_error!, style: TextStyle(color: Colors.red.shade300, fontSize: 14)),
                ],
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : () => _login(context, 'google'),
                    icon: _loading ? const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.g_mobiledata_rounded, size: 28),
                    label: Text(_loading ? 'Connexion...' : 'Continuer avec Google'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : () => _login(context, 'email'),
                    icon: const Icon(Icons.email_outlined),
                    label: const Text('Continuer avec Email'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: _loading ? null : () => _login(context, 'guest'),
                  child: const Text('Plus tard (invité)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _login(BuildContext context, String method) async {
    setState(() { _loading = true; _error = null; });
    try {
      final auth = ref.read(authServiceProvider);
      if (method == 'guest') {
        if (auth is MockAuthService) {
          await auth.signInGuest();
        } else {
          context.go('/${AppConstants.routeHome}');
          return;
        }
      } else if (method == 'google') {
        await auth.signInWithGoogle();
      } else {
        await auth.signInWithEmail('demo@mafia.local', 'demo');
      }
      if (!context.mounted) return;
      context.go('/${AppConstants.routeHome}');
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
