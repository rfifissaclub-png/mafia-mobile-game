const { GameRoom, PHASE } = require('../src/game/GameRoom');

describe('GameRoom', () => {
  let room;

  beforeEach(() => {
    room = new GameRoom('r1', 'host1', { minPlayers: 2, maxPlayers: 6 });
    room.addPlayer('host1', 'Host', 's1', true);
    room.addPlayer('p2', 'Player2', 's2', false);
    room.addPlayer('p3', 'Player3', 's3', false);
    room.addPlayer('p4', 'Player4', 's4', false);
  });

  test('createAlliance in lobby', () => {
    const result = room.createAlliance('host1', 'My Alliance');
    expect(result.ok).toBe(true);
    expect(result.allianceId).toBeDefined();
    expect(room.alliances).toHaveLength(1);
    expect(room.getAllianceForPlayer('host1')?.name).toBe('My Alliance');
  });

  test('inviteToAlliance and accept', () => {
    room.createAlliance('host1', 'A1');
    const alliance = room.getAllianceForPlayer('host1');
    room.inviteToAlliance('host1', 'p2', alliance.id);
    expect(room.allianceInvites.p2).toBeDefined();
    const accept = room.acceptAllianceInvite('p2', alliance.id);
    expect(accept.ok).toBe(true);
    expect(room.allianceInvites.p2).toBeUndefined();
    expect(alliance.memberIds).toContain('p2');
  });

  test('reconnectPlayer restores slot', () => {
    const p = room.getPlayer('p2');
    p.socketId = null;
    const ok = room.reconnectPlayer('p2', 's2_new');
    expect(ok).toBe(true);
    expect(room.getPlayer('p2').socketId).toBe('s2_new');
  });
});
