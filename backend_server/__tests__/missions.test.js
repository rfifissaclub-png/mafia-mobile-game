const { assignMissions, getMissionProgress, checkSurviveNights, checkProtectPlayer } = require('../src/game/missions');

describe('missions', () => {
  test('assignMissions returns one per player', () => {
    const players = [{ id: 'p1' }, { id: 'p2' }, { id: 'p3' }];
    const out = assignMissions(players, 'room1', 123);
    expect(Object.keys(out)).toHaveLength(3);
    expect(out.p1).toHaveProperty('missionId');
    expect(out.p1).toHaveProperty('progress', 0);
    expect(out.p1).toHaveProperty('completed', false);
  });

  test('getMissionProgress survive_nights', () => {
    const mission = { type: 'survive_nights', targetValue: 3, completed: false };
    expect(getMissionProgress(mission, 2, [], true).progress).toBe(2);
    expect(getMissionProgress(mission, 5, [], true).progress).toBe(3);
  });

  test('checkSurviveNights', () => {
    expect(checkSurviveNights({ targetValue: 3 }, 3)).toBe(true);
    expect(checkSurviveNights({ targetValue: 3 }, 2)).toBe(false);
  });

  test('checkProtectPlayer', () => {
    expect(checkProtectPlayer({ targetPlayerId: 'a' }, 'a', [])).toBe(true);
    expect(checkProtectPlayer({ targetPlayerId: 'a' }, 'a', ['a'])).toBe(false);
  });
});
