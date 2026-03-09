/**
 * Dynamic night events: registry, probability, effects (server authority).
 */
const EVENTS = {
  none: { id: 'none', name: 'Nuit calme', description: 'Rien ne se passe.', effect: 'none', probability: 0.5 },
  blackout: { id: 'blackout', name: 'Black-out', description: 'Les résultats du vote seront masqués.', effect: 'blackout', probability: 0.15 },
  double_vote: { id: 'double_vote', name: 'Double vote', description: 'Un villageois verra son vote compter double.', effect: 'double_vote', probability: 0.15 },
  silence: { id: 'silence', name: 'Silence', description: 'Un joueur ne pourra pas parler au prochain jour.', effect: 'silence', probability: 0.1 },
  chaos: { id: 'chaos', name: 'Chaos', description: 'Deux éliminations cette nuit.', effect: 'chaos', probability: 0.1 },
};

const EVENT_IDS = Object.keys(EVENTS).filter((k) => k !== 'none');

function rollNightEvent(roomId, nightNumber, seed) {
  const r = (seed + nightNumber * 31) % 1000 / 1000;
  let cumul = 0;
  for (const id of EVENT_IDS) {
    cumul += EVENTS[id].probability;
    if (r < cumul) return EVENTS[id];
  }
  return EVENTS.none;
}

function getSilencedPlayerId(players, seed) {
  const alive = players.filter((p) => p.isAlive);
  if (alive.length === 0) return null;
  const idx = Math.floor(seed % alive.length);
  return alive[idx].id;
}

module.exports = { EVENTS, EVENT_IDS, rollNightEvent, getSilencedPlayerId };
