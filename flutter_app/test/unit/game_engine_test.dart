import 'package:flutter_test/flutter_test.dart';
import 'package:mafia_secret_society/game_engine/game_engine.dart';

void main() {
  group('Camp', () {
    test('fromId village returns village', () {
      expect(Camp.fromId('village'), Camp.village);
    });
    test('fromId mafia returns mafia', () {
      expect(Camp.fromId('mafia'), Camp.mafia);
    });
    test('fromId joker returns neutral', () {
      expect(Camp.fromId('joker'), Camp.neutral);
    });
  });

  group('GamePhase', () {
    test('fromId day_discussion returns dayDiscussion', () {
      expect(GamePhase.fromId('day_discussion'), GamePhase.dayDiscussion);
    });
    test('fromId game_over returns gameOver', () {
      expect(GamePhase.fromId('game_over'), GamePhase.gameOver);
    });
  });

  group('RoleRegistry', () {
    test('get returns role for known id', () {
      final r = RoleRegistry.get('detective');
      expect(r, isNotNull);
      expect(r!.id, 'detective');
      expect(r.camp, Camp.village);
    });
    test('get returns null for unknown id', () {
      expect(RoleRegistry.get('unknown_role'), isNull);
    });
  });

  group('checkVictory', () {
    test('all mafia dead returns village', () {
      final state = GameState(
        phase: GamePhase.elimination,
        players: [
          const Player(id: '1', name: 'A', roleId: 'citizen', isAlive: true, isHost: false),
          const Player(id: '2', name: 'B', roleId: 'citizen', isAlive: true, isHost: false),
        ],
        phaseEndTime: DateTime.now().add(const Duration(minutes: 1)),
        nightNumber: 1,
        dayNumber: 1,
        eliminatedPlayerIds: const ['3'],
        votes: const {},
        winnerCamp: null,
        rolesRevealed: const {},
        summary: null,
      );
      expect(checkVictory(state), Camp.village);
    });
  });
}
