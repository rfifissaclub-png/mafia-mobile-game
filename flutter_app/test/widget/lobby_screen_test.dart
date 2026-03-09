import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mafia_secret_society/features/lobby/presentation/lobby_screen.dart';

void main() {
  testWidgets('LobbyScreen shows title and launch button when host', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LobbyScreen(
            roomId: 'party',
            isHost: true,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Salle de jeu'), findsOneWidget);
    expect(find.text('Lancer la partie'), findsOneWidget);
  });

  testWidgets('LobbyScreen shows Prêt button when not host', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LobbyScreen(
            roomId: 'party',
            isHost: false,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.widgetWithText(OutlinedButton, 'Prêt'), findsOneWidget);
  });
}
