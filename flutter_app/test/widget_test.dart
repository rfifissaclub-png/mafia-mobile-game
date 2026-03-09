// Smoke test — l'app se lance et affiche l'écran splash (MAFIA).

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mafia_secret_society/app.dart';

void main() {
  testWidgets('App affiche le splash avec le titre MAFIA', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MafiaSecretSocietyApp()));
    await tester.pump();
    expect(find.text('MAFIA'), findsWidgets);
    // Avance le temps pour que le timer du splash (3,8 s) se termine
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
  });
}
