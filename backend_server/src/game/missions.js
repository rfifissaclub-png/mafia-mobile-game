/**
 * Secret missions: registry, assignment, completion detection (server authority).
 */
const { shuffle } = require('./roles');

const MISSION_TYPES = {
  survive_nights: {
    id: 'survive_nights',
    title: 'Survivant',
    description: 'Survis 3 nuits.',
    targetKey: 'nights',
    targetValue: 3,
  },
  convince_vote: {
    id: 'convince_vote',
    title: 'Influenceur',
    description: 'Fais en sorte que le joueur éliminé au vote soit celui que tu ciblais.',
    targetKey: 'voteTarget',
  },
  protect_player: {
    id: 'protect_player',
    title: 'Gardien secret',
    description: 'Protège un joueur désigné jusqu\'à la fin de la partie.',
    targetKey: 'targetPlayerId',
  },
  investigate_mafia: {
    id: 'investigate_mafia',
    title: 'Enquêteur',
    description: 'Découvre un membre de la Mafia avec ton pouvoir.',
    targetKey: 'foundMafia',
    targetValue: 1,
  },
  stay_alive: {
    id: 'stay_alive',
    title: 'Survivant ultime',
    description: 'Reste en vie jusqu\'à la fin de la partie.',
    targetKey: 'aliveAtEnd',
  },
};

const MISSION_IDS = Object.keys(MISSION_TYPES);

function assignMissions(players, roomId, seed) {
  const pool = [...MISSION_IDS];
  const shuffled = shuffle(pool, seed);
  const assignments = {};
  players.forEach((p, i) => {
    const missionId = shuffled[i % shuffled.length];
    const mission = MISSION_TYPES[missionId];
    const payload = {
      missionId: mission.id,
      type: mission.id,
      title: mission.title,
      description: mission.description,
    };
    if (mission.targetKey === 'targetPlayerId' && mission.id === 'protect_player') {
      const others = players.filter((o) => o.id !== p.id);
      if (others.length > 0) {
        const targetIndex = Math.floor((seed + i * 7) % others.length);
        payload.targetPlayerId = others[targetIndex].id;
      }
    }
    if (mission.targetValue != null) payload.targetValue = mission.targetValue;
    assignments[p.id] = { ...payload, progress: 0, currentStep: 1, completed: false };
  });
  return assignments;
}

function getMissionProgress(mission, nightNumber, eliminatedIds, playerAlive) {
  if (mission.completed) return { progress: mission.targetValue ?? 1, currentStep: mission.targetValue ?? 1 };
  if (mission.type === 'survive_nights') return { progress: Math.min(nightNumber, mission.targetValue ?? 3), currentStep: mission.targetValue ?? 3 };
  if (mission.type === 'stay_alive') return { progress: playerAlive ? 1 : 0, currentStep: 1 };
  return { progress: mission.progress ?? 0, currentStep: mission.targetValue ?? 1 };
}

function checkSurviveNights(mission, nightNumber) {
  return mission.targetValue != null && nightNumber >= mission.targetValue;
}

function checkProtectPlayer(mission, targetPlayerId, eliminatedIds) {
  return mission.targetPlayerId === targetPlayerId && !eliminatedIds.includes(targetPlayerId);
}

function checkAliveAtEnd(mission, playerAlive) {
  return playerAlive;
}

module.exports = { MISSION_TYPES, MISSION_IDS, assignMissions, getMissionProgress, checkSurviveNights, checkProtectPlayer, checkAliveAtEnd };
