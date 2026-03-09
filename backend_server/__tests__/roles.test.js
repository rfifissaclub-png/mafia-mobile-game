const { ROLES, NIGHT_ORDER, getDefaultRoleSet } = require('../src/game/roles');

describe('roles', () => {
  test('ROLES has expected keys', () => {
    expect(ROLES).toHaveProperty('mafia');
    expect(ROLES).toHaveProperty('detective');
    expect(ROLES).toHaveProperty('doctor');
    expect(ROLES).toHaveProperty('citizen');
  });

  test('NIGHT_ORDER is non-empty array', () => {
    expect(Array.isArray(NIGHT_ORDER)).toBe(true);
    expect(NIGHT_ORDER.length).toBeGreaterThan(0);
  });

  test('getDefaultRoleSet returns array', () => {
    const set = getDefaultRoleSet(6);
    expect(Array.isArray(set)).toBe(true);
    expect(set.length).toBe(6);
    expect(set).toContain('mafia');
    expect(set).toContain('detective');
    expect(set).toContain('doctor');
  });
});
