/**
 * Database repository: profiles, match history, statistics, ranking.
 * Uses a simple in-memory store by default; replace with Supabase/Postgres client for production.
 */
const profiles = new Map();
const matchHistory = [];
const statistics = new Map();
const rankings = new Map();

const ELO_K = 32;
const ELO_DEFAULT = 1000;

function expectedScore(ratingA, ratingB) {
  return 1 / (1 + 10 ** ((ratingB - ratingA) / 400));
}

function updateEloForMatch(participants, winnerCamp) {
  const villageIds = participants.filter((p) => p.camp === 'village').map((p) => p.userId);
  const mafiaIds = participants.filter((p) => p.camp === 'mafia').map((p) => p.userId);
  for (const p of participants) {
    const team = p.camp === 'mafia' ? mafiaIds : villageIds;
    const oppIds = p.camp === 'mafia' ? villageIds : mafiaIds;
    const teamAvg = team.length ? team.reduce((s, id) => s + ((statistics.get(id) || {}).rating ?? ELO_DEFAULT), 0) / team.length : ELO_DEFAULT;
    const oppAvg = oppIds.length ? oppIds.reduce((s, id) => s + ((statistics.get(id) || {}).rating ?? ELO_DEFAULT), 0) / oppIds.length : ELO_DEFAULT;
    const expected = expectedScore(teamAvg, oppAvg);
    const actual = p.isWinner ? 1 : 0;
    const delta = Math.round(ELO_K * (actual - expected));
    const stats = statistics.get(p.userId) || { userId: p.userId, gamesPlayed: 0, wins: 0, winsVillage: 0, winsMafia: 0, rating: ELO_DEFAULT };
    stats.rating = (stats.rating ?? ELO_DEFAULT) + delta;
    statistics.set(p.userId, stats);
  }
}

async function getProfile(userId) {
  return profiles.get(userId) || null;
}

async function upsertProfile(userId, data) {
  const existing = profiles.get(userId) || { userId, displayName: 'Player', level: 1, xp: 0, gamesPlayed: 0, wins: 0 };
  const updated = { ...existing, ...data, userId };
  profiles.set(userId, updated);
  return updated;
}

async function saveMatch(roomId, winnerCamp, startedAt, endedAt, participants, ranked = false) {
  const durationSeconds = Math.round((endedAt - startedAt) / 1000);
  const ROLES = require('../game/roles').ROLES;
  const withCamp = participants.map((p) => ({ ...p, camp: ROLES[p.roleId]?.camp || 'village' }));
  const match = {
    id: `match_${Date.now()}_${Math.random().toString(36).slice(2, 9)}`,
    roomId,
    winnerCamp,
    startedAt: new Date(startedAt),
    endedAt: new Date(endedAt),
    durationSeconds,
    participants: withCamp,
    ranked: !!ranked,
  };
  matchHistory.push(match);
  if (ranked) updateEloForMatch(withCamp, winnerCamp);
  for (const p of withCamp) {
    const stats = statistics.get(p.userId) || { userId: p.userId, gamesPlayed: 0, wins: 0, winsVillage: 0, winsMafia: 0, rating: ELO_DEFAULT };
    stats.gamesPlayed = (stats.gamesPlayed || 0) + 1;
    if (p.isWinner) stats.wins = (stats.wins || 0) + 1;
    if (p.isWinner && winnerCamp === 'village') stats.winsVillage = (stats.winsVillage || 0) + 1;
    if (p.isWinner && winnerCamp === 'mafia') stats.winsMafia = (stats.winsMafia || 0) + 1;
    statistics.set(p.userId, stats);
  }
  return match.id;
}

async function getMatchHistory(userId, limit = 20) {
  const userMatches = matchHistory.filter((m) => m.participants.some((p) => p.userId === userId));
  return userMatches.slice(-limit).reverse();
}

async function getStatistics(userId) {
  return statistics.get(userId) || { userId, gamesPlayed: 0, wins: 0, winsVillage: 0, winsMafia: 0, rating: ELO_DEFAULT };
}

async function getLeaderboard(limit = 100, mode = 'all') {
  const entries = Array.from(statistics.entries())
    .map(([userId, s]) => ({ userId, wins: s.wins || 0, gamesPlayed: s.gamesPlayed || 0, rating: s.rating ?? ELO_DEFAULT }))
    .sort((a, b) => (b.rating ?? 0) - (a.rating ?? 0))
    .slice(0, limit);
  return entries.map((e, i) => ({ ...e, rank: i + 1 }));
}

module.exports = {
  getProfile,
  upsertProfile,
  saveMatch,
  getMatchHistory,
  getStatistics,
  getLeaderboard,
};
