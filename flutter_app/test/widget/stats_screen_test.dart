import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mafia_secret_society/core/stats/game_stats_provider.dart';
import 'package:mafia_secret_society/core/stats/game_stats_state.dart';
import 'package:mafia_secret_society/features/profile/presentation/stats_screen.dart';

class FakeGameStatsNotifier extends AsyncNotifier<GameStatsState> {
  @override
  Future<GameStatsState> build() async => const GameStatsState(
        gamesPlayed: 10,
        winsVillage: 4,
        winsMafia: 2,
        winsJoker: 1,
      );
}

void main() {
  testWidgets('StatsScreen shows title', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameStatsProvider.overrideWith(() => FakeGameStatsNotifier()),
        ],
        child: const MaterialApp(
          home: StatsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StatsScreen), findsOneWidget);
    expect(find.text('Statistiques'), findsOneWidget);
  });

  testWidgets('StatsScreen shows games played and victories', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameStatsProvider.overrideWith(() => FakeGameStatsNotifier()),
        ],
        child: const MaterialApp(
          home: StatsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('10'), findsWidgets);
    expect(find.text('7'), findsOneWidget);
  });
}
