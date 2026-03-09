/**
 * Une partie : lobby → countdown → night → day → vote → elimination → (loop ou game over).
 */
const { ROLES, NIGHT_ORDER, getDefaultRoleSet, shuffle } = require('./roles');
const { assignMissions, checkSurviveNights, checkProtectPlayer, checkAliveAtEnd } = require('./missions');
const { rollNightEvent, getSilencedPlayerId } = require('./night_events');
const config = require('../config');

const PHASE = {
  lobby: 'lobby',
  countdown: 'countdown',
  night: 'night',
  day_discussion: 'day_discussion',
  vote: 'vote',
  elimination: 'elimination',
  game_over: 'game_over',
};

class GameRoom {
  constructor(roomId, hostId, settings = {}) {
    this.id = roomId;
    this.hostId = hostId;
    this.settings = { minPlayers: 4, maxPlayers: 10, ...settings };
    this.players = []; // { id, name, socketId, roleId, isAlive, isHost }
    this.phase = PHASE.lobby;
    this.phaseEndAt = null;
    this.nightNumber = 0;
    this.dayNumber = 0;
    this.eliminatedIds = [];
    this.votes = {}; // playerId -> targetId | null
    this.nightActions = {}; // playerId -> { actionType, targetId?, payload? }
    this.phaseTimer = null;
    this.rolesRevealed = {}; // playerId -> roleId (after elimination)
    this.disconnectTimers = {};
    this.startedAt = null;
    this.missions = {}; // playerId -> { missionId, type, title, description, targetValue?, targetPlayerId?, completed }
    this.currentNightEvent = null; // { id, name, description, effect, silencedPlayerId? }
    this.silencedPlayerId = null; // for silence event
    this.detectiveSuccessCount = {}; // playerId -> count (for role evolution)
    this.alliances = []; // { id, name, memberIds: [] }
    this.allianceInvites = {}; // targetPlayerId -> { fromPlayerId, allianceId? }
  }

  addPlayer(playerId, name, socketId, isHost = false) {
    if (this.players.some((p) => p.id === playerId)) return false;
    if (this.players.length >= this.settings.maxPlayers) return false;
    this.players.push({
      id: playerId,
      name: name || `Player ${playerId.slice(0, 6)}`,
      socketId,
      roleId: null,
      isAlive: true,
      isHost: !!isHost,
    });
    return true;
  }

  removePlayer(playerId) {
    if (this.disconnectTimers[playerId]) {
      clearTimeout(this.disconnectTimers[playerId]);
      delete this.disconnectTimers[playerId];
    }
    const idx = this.players.findIndex((p) => p.id === playerId);
    if (idx < 0) return false;
    this.players.splice(idx, 1);
    delete this.votes[playerId];
    delete this.nightActions[playerId];
    return true;
  }

  /**
   * On disconnect: keep slot, clear socketId, start grace-period timer. When timer fires, remove player and call onRemoved.
   */
  disconnectPlayer(playerId, graceMs, onRemoved) {
    const p = this.getPlayer(playerId);
    if (!p) return;
    if (this.disconnectTimers[playerId]) clearTimeout(this.disconnectTimers[playerId]);
    p.socketId = null;
    const delay = typeof graceMs === 'number' ? graceMs : 60000;
    this.disconnectTimers[playerId] = setTimeout(() => {
      delete this.disconnectTimers[playerId];
      this.removePlayer(playerId);
      if (typeof onRemoved === 'function') onRemoved(playerId);
    }, delay);
  }

  /**
   * On reconnect: reattach socket to existing player slot. Returns true if reconnected.
   */
  reconnectPlayer(playerId, socketId) {
    if (this.disconnectTimers[playerId]) {
      clearTimeout(this.disconnectTimers[playerId]);
      delete this.disconnectTimers[playerId];
    }
    const p = this.getPlayer(playerId);
    if (!p) return false;
    p.socketId = socketId;
    return true;
  }

  updateSocketId(playerId, socketId) {
    const p = this.players.find((x) => x.id === playerId);
    if (p) p.socketId = socketId;
  }

  getPlayer(playerId) {
    return this.players.find((p) => p.id === playerId);
  }

  getAlivePlayers() {
    return this.players.filter((p) => p.isAlive && !this.eliminatedIds.includes(p.id));
  }

  canStart() {
    return this.phase === PHASE.lobby && this.players.length >= this.settings.minPlayers && this.players.some((p) => p.id === this.hostId);
  }

  startGame() {
    if (!this.canStart()) return false;
    const roleSet = getDefaultRoleSet(this.players.length);
    const shuffled = shuffle(roleSet, this.id.length + Date.now());
    this.players.forEach((p, i) => {
      p.roleId = shuffled[i];
      p.isAlive = true;
    });
    this.eliminatedIds = [];
    this.votes = {};
    this.nightActions = {};
    this.rolesRevealed = {};
    this.nightNumber = 0;
    this.dayNumber = 0;
    this.currentNightEvent = null;
    this.silencedPlayerId = null;
    this.detectiveSuccessCount = {};
    const seed = this.id.length + Date.now();
    this.missions = assignMissions(this.players, this.id, seed);
    this.startedAt = Date.now();
    this.setPhase(PHASE.countdown);
    return true;
  }

  /** Call after night starts: roll event and set currentNightEvent + silencedPlayerId. */
  rollNightEventSeed() {
    const seed = (this.id.length + this.nightNumber * 31 + Date.now()) % 1e6;
    this.currentNightEvent = rollNightEvent(this.id, this.nightNumber, seed);
    if (this.currentNightEvent.effect === 'silence') {
      this.silencedPlayerId = getSilencedPlayerId(this.players, seed);
    } else {
      this.silencedPlayerId = null;
    }
    return this.currentNightEvent;
  }

  /** Check mission completion (e.g. survive_nights at end of night). Returns list of completed mission keys. */
  checkMissionsAfterNight() {
    const completed = [];
    for (const [playerId, m] of Object.entries(this.missions)) {
      if (m.completed) continue;
      const p = this.getPlayer(playerId);
      if (!p || !p.isAlive) continue;
      if (m.type === 'survive_nights' && checkSurviveNights(m, this.nightNumber)) {
        m.completed = true;
        completed.push(playerId);
      }
      if (m.type === 'protect_player' && m.targetPlayerId && checkProtectPlayer(m, m.targetPlayerId, this.eliminatedIds)) {
        m.completed = true;
        completed.push(playerId);
      }
    }
    return completed;
  }

  checkMissionsAfterGame(winnerCamp) {
    const completed = [];
    for (const [playerId, m] of Object.entries(this.missions)) {
      if (m.completed) continue;
      const p = this.getPlayer(playerId);
      if (m.type === 'stay_alive' && checkAliveAtEnd(m, p?.isAlive)) {
        m.completed = true;
        completed.push(playerId);
      }
    }
    return completed;
  }

  setPhase(phase, durationMs) {
    this.phase = phase;
    this.phaseEndAt = durationMs ? Date.now() + durationMs : null;
    if (this.phaseTimer) clearTimeout(this.phaseTimer);
    this.phaseTimer = null;
  }

  clearPhaseTimer() {
    if (this.phaseTimer) clearTimeout(this.phaseTimer);
    this.phaseTimer = null;
  }

  submitNightAction(playerId, actionType, targetId, payload) {
    if (this.phase !== PHASE.night) return { ok: false, message: 'Not night phase' };
    const player = this.getPlayer(playerId);
    if (!player || !player.isAlive) return { ok: false, message: 'Player not found or dead' };
    const role = ROLES[player.roleId];
    if (!role || role.action === 'none') return { ok: false, message: 'No night action' };
    this.nightActions[playerId] = { actionType, targetId: targetId || null, payload: payload || null };
    return { ok: true };
  }

  resolveNight() {
    const killedByMafia = new Set();
    const protectedIds = new Set();

    const mafiaEntry = Object.entries(this.nightActions).find(
      ([pid, a]) => this.getPlayer(pid)?.roleId === 'mafia' && a.targetId
    );
    if (mafiaEntry) killedByMafia.add(mafiaEntry[1].targetId);

    const doctorEntry = Object.entries(this.nightActions).find(
      ([pid]) => this.getPlayer(pid)?.roleId === 'doctor'
    );
    const healed = doctorEntry?.[1]?.targetId;
    if (healed) killedByMafia.delete(healed);

    const detectiveEntry = Object.entries(this.nightActions).find(
      ([pid]) => {
        const rid = this.getPlayer(pid)?.roleId;
        return (rid === 'detective' || rid === 'master_detective') && this.nightActions[pid]?.targetId;
      }
    );
    if (detectiveEntry) {
      const targetId = detectiveEntry[1].targetId;
      const targetRole = this.getPlayer(targetId)?.roleId;
      const isMafia = targetRole && ROLES[targetRole]?.camp === 'mafia';
      const detId = detectiveEntry[0];
      this.detectiveSuccessCount[detId] = (this.detectiveSuccessCount[detId] || 0) + (isMafia ? 1 : 0);
    }

    const guardianEntry = Object.entries(this.nightActions).find(
      ([pid]) => this.getPlayer(pid)?.roleId === 'guardian'
    );
    if (guardianEntry?.[1]?.targetId) protectedIds.add(guardianEntry[1].targetId);

    const sniperEntry = Object.entries(this.nightActions).find(
      ([pid]) => this.getPlayer(pid)?.roleId === 'sniper'
    );
    if (sniperEntry?.[1]?.targetId && !protectedIds.has(sniperEntry[1].targetId)) {
      const id = sniperEntry[1].targetId;
      if (!this.eliminatedIds.includes(id)) {
        this.eliminatedIds.push(id);
        this.rolesRevealed[id] = this.getPlayer(id)?.roleId || 'citizen';
      }
    }

    killedByMafia.forEach((id) => {
      if (protectedIds.has(id)) return;
      if (!this.eliminatedIds.includes(id)) {
        this.eliminatedIds.push(id);
        this.rolesRevealed[id] = this.getPlayer(id)?.roleId || 'citizen';
      }
    });

    this.players.forEach((p) => {
      if (this.eliminatedIds.includes(p.id)) p.isAlive = false;
    });
  }

  submitVote(playerId, targetId) {
    if (this.phase !== PHASE.vote) return { ok: false, message: 'Not vote phase' };
    const player = this.getPlayer(playerId);
    if (!player || !player.isAlive) return { ok: false, message: 'Player not found or dead' };
    this.votes[playerId] = targetId || null;
    return { ok: true };
  }

  resolveVote() {
    const counts = {};
    Object.values(this.votes).forEach((targetId) => {
      if (targetId) counts[targetId] = (counts[targetId] || 0) + 1;
    });
    const entries = Object.entries(counts).sort((a, b) => b[1] - a[1]);
    const eliminated = entries.length ? entries[0][0] : null;
    if (eliminated) {
      this.eliminatedIds.push(eliminated);
      this.rolesRevealed[eliminated] = this.getPlayer(eliminated)?.roleId || 'citizen';
      this.players.find((p) => p.id === eliminated).isAlive = false;
    }
    return { eliminatedId: eliminated, votes: this.votes };
  }

  checkVictory() {
    const alive = this.getAlivePlayers();
    let mafiaCount = 0;
    let villageCount = 0;
    for (const p of alive) {
      const r = ROLES[p.roleId];
      if (!r) continue;
      if (r.camp === 'mafia') mafiaCount++;
      else if (r.camp === 'village' || (r.camp === 'neutral' && p.roleId !== 'joker')) villageCount++;
    }
    const lastEliminated = this.eliminatedIds[this.eliminatedIds.length - 1];
    const lastRole = lastEliminated ? this.rolesRevealed[lastEliminated] : null;
    if (lastRole === 'joker') return 'joker';
    if (mafiaCount === 0) return 'village';
    if (villageCount === 0 || mafiaCount >= villageCount) return 'mafia';
    return null;
  }

  toLobbyState() {
    return {
      players: this.players.map((p) => ({
        id: p.id,
        name: p.name,
        isHost: p.isHost,
        isReady: true,
      })),
      hostId: this.hostId,
      settings: this.settings,
    };
  }

  toPublicState() {
    return {
      phase: this.phase,
      phaseEndAt: this.phaseEndAt,
      nightNumber: this.nightNumber,
      dayNumber: this.dayNumber,
      players: this.players.map((p) => ({
        id: p.id,
        name: p.name,
        isAlive: p.isAlive,
        roleId: this.phase === PHASE.game_over || this.rolesRevealed[p.id] ? (this.rolesRevealed[p.id] || p.roleId) : null,
      })),
      eliminatedIds: this.eliminatedIds,
      rolesRevealed: this.rolesRevealed,
    };
  }

  /**
   * Full state for game_state_sync (reconnection). Includes roleId for the reconnecting player only.
   */
  createAlliance(playerId, name) {
    if (this.phase !== PHASE.lobby && this.phase !== PHASE.day_discussion) return { ok: false, message: 'Invalid phase' };
    const player = this.getPlayer(playerId);
    if (!player || !player.isAlive) return { ok: false, message: 'Player not found or dead' };
    const existing = this.alliances.find((a) => a.memberIds.includes(playerId));
    if (existing) return { ok: false, message: 'Already in an alliance' };
    const id = `alliance_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`;
    this.alliances.push({ id, name: name || 'Alliance', memberIds: [playerId] });
    return { ok: true, allianceId: id };
  }

  inviteToAlliance(fromPlayerId, targetPlayerId, allianceId) {
    const alliance = this.alliances.find((a) => a.id === allianceId);
    if (!alliance || !alliance.memberIds.includes(fromPlayerId)) return { ok: false, message: 'Not in alliance' };
    if (alliance.memberIds.length >= 3) return { ok: false, message: 'Alliance full' };
    const target = this.getPlayer(targetPlayerId);
    if (!target || !target.isAlive) return { ok: false, message: 'Target not found' };
    this.allianceInvites[targetPlayerId] = { fromPlayerId, allianceId };
    return { ok: true };
  }

  acceptAllianceInvite(playerId, allianceId) {
    const inv = this.allianceInvites[playerId];
    if (!inv || inv.allianceId !== allianceId) return { ok: false, message: 'No invite' };
    delete this.allianceInvites[playerId];
    const alliance = this.alliances.find((a) => a.id === allianceId);
    if (!alliance || alliance.memberIds.length >= 3) return { ok: false, message: 'Alliance full' };
    if (alliance.memberIds.includes(playerId)) return { ok: true };
    alliance.memberIds.push(playerId);
    return { ok: true };
  }

  getAllianceForPlayer(playerId) {
    return this.alliances.find((a) => a.memberIds.includes(playerId)) || null;
  }

  toSyncState(forPlayerId) {
    const isGameOver = this.phase === PHASE.game_over;
    return {
      stateVersion: Date.now(),
      phase: this.phase,
      phaseEndAt: this.phaseEndAt,
      nightNumber: this.nightNumber,
      dayNumber: this.dayNumber,
      votes: this.phase === PHASE.vote ? this.votes : {},
      eliminatedIds: this.eliminatedIds,
      rolesRevealed: this.rolesRevealed,
      players: this.players.map((p) => ({
        id: p.id,
        name: p.name,
        isAlive: p.isAlive,
        isHost: p.isHost,
        roleId: isGameOver || this.rolesRevealed[p.id] || p.id === forPlayerId ? (this.rolesRevealed[p.id] || p.roleId) : null,
      })),
      hostId: this.hostId,
      settings: this.settings,
      currentNightEvent: this.currentNightEvent,
      mission: this.missions[forPlayerId] || null,
      alliance: this.getAllianceForPlayer(forPlayerId) || null,
    };
  }
}

module.exports = { GameRoom, PHASE };
