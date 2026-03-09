/**
 * Rôles et ordre de résolution nuit — aligné avec le game engine Flutter.
 */
const ROLES = {
  mafia: { id: 'mafia', camp: 'mafia', action: 'kill', nightOrder: 2 },
  detective: { id: 'detective', camp: 'village', action: 'investigate', nightOrder: 5, evolvesTo: 'master_detective', evolveAfter: 2 },
  master_detective: { id: 'master_detective', camp: 'village', action: 'investigate', nightOrder: 5 },
  doctor: { id: 'doctor', camp: 'village', action: 'heal', nightOrder: 4 },
  citizen: { id: 'citizen', camp: 'village', action: 'none', nightOrder: 999 },
  spy: { id: 'spy', camp: 'village', action: 'spy', nightOrder: 6 },
  hacker: { id: 'hacker', camp: 'village', action: 'hack', nightOrder: 7 },
  illusionist: { id: 'illusionist', camp: 'mafia', action: 'illusion', nightOrder: 1 },
  politician: { id: 'politician', camp: 'village', action: 'voteDouble', nightOrder: 999 },
  guardian: { id: 'guardian', camp: 'village', action: 'protect', nightOrder: 3 },
  sniper: { id: 'sniper', camp: 'village', action: 'snipe', nightOrder: 8, maxUsage: 1 },
  joker: { id: 'joker', camp: 'neutral', action: 'none', nightOrder: 999 },
  time_manipulator: { id: 'time_manipulator', camp: 'village', action: 'replay', nightOrder: 9, maxUsage: 1 },
};

const NIGHT_ORDER = [
  'illusionist', 'mafia', 'guardian', 'doctor', 'detective', 'spy', 'hacker', 'sniper', 'time_manipulator',
];

/** Répartition classique pour 6–10 joueurs : 1 mafia, détective, docteur, reste citoyens. */
function getDefaultRoleSet(playerCount) {
  const roles = ['mafia', 'detective', 'doctor'];
  const citizens = Math.max(0, playerCount - roles.length);
  for (let i = 0; i < citizens; i++) roles.push('citizen');
  return roles;
}

function shuffle(array, seed) {
  const a = [...array];
  let s = seed ?? Math.random();
  for (let i = a.length - 1; i > 0; i--) {
    s = (s * 9301 + 49297) % 233280;
    const j = Math.floor((s / 233280) * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

module.exports = { ROLES, NIGHT_ORDER, getDefaultRoleSet, shuffle };
