const { Server } = require('socket.io');
const config = require('../config');
const { createRoom, getRoom, deleteRoom } = require('../game/RoomManager');
const { PHASE } = require('../game/GameRoom');
const { ROLES } = require('../game/roles');
const sessionStore = require('./session_store');
const db = require('../db/repository');
const rateLimit = require('./middleware/rate_limit');
const { sendSocketError } = require('../errors');
const logger = require('../logger');

function attachSocket(server) {
  const io = new Server(server, {
    cors: { origin: config.corsOrigins },
    pingTimeout: 20000,
    pingInterval: 5000,
  });

  io.on('connection', (socket) => {
    logger.info('socket_connect', { socketId: socket.id });
    let currentRoomId = null;
    let userId = socket.handshake.auth?.userId || socket.id;
    let displayName = socket.handshake.auth?.displayName || `Player_${socket.id.slice(0, 6)}`;

    // ----- Reconnection: if userId had a room, re-join and send state sync -----
    const priorRoomId = sessionStore.getRoomId(userId);
    if (priorRoomId) {
      const room = getRoom(priorRoomId);
      if (room && room.phase !== PHASE.game_over) {
        const reconnected = room.reconnectPlayer(userId, socket.id);
        if (reconnected) {
          socket.join(priorRoomId);
          currentRoomId = priorRoomId;
          const sync = room.toSyncState(userId);
          socket.emit('game_state_sync', { stateVersion: sync.stateVersion, fullState: sync });
          socket.emit('room_joined', {
            roomId: priorRoomId,
            players: room.toLobbyState().players,
            settings: room.settings,
            hostId: room.hostId,
          });
          const me = room.getPlayer(userId);
          if (me && me.roleId) {
            socket.emit('role_assigned', { roleId: me.roleId, encrypted: false });
            if (ROLES[me.roleId]?.camp === 'mafia') socket.join(`${priorRoomId}:mafia`);
          }
          const mission = room.missions?.[userId];
          if (mission) socket.emit('mission_assigned', { missionId: mission.missionId, type: mission.type, title: mission.title, description: mission.description, targetValue: mission.targetValue, targetPlayerId: mission.targetPlayerId });
          const alliance = room.getAllianceForPlayer(userId);
          if (alliance) socket.join(`${priorRoomId}:alliance:${alliance.id}`);
          socket.to(priorRoomId).emit('player_joined', { player: room.toLobbyState().players.find((p) => p.id === userId) });
        } else {
          sessionStore.remove(userId);
        }
      } else {
        sessionStore.remove(userId);
        if (room && room.phase === PHASE.game_over) socket.emit('room_closed', { reason: 'game_over' });
        else socket.emit('room_closed', { reason: 'room_gone' });
      }
    }

    socket.on('join_room', (payload) => {
      const roomId = payload?.roomId || payload;
      if (payload?.userId) userId = payload.userId;
      if (payload?.displayName) displayName = payload.displayName;
      const room = getRoom(roomId);
      if (!room) {
        socket.emit('error', { code: 'ROOM_NOT_FOUND', message: 'Room not found' });
        return;
      }
      if (currentRoomId) socket.leave(currentRoomId);
      const isHost = room.hostId === userId || room.players.length === 0;
      const added = room.addPlayer(userId, displayName, socket.id, isHost);
      if (!added) {
        socket.emit('error', { code: 'JOIN_FAILED', message: 'Could not join room' });
        return;
      }
      if (room.hostId && !room.players.some((p) => p.id === room.hostId)) room.hostId = userId;
      socket.join(roomId);
      currentRoomId = roomId;
      socket.emit('room_joined', {
        roomId,
        players: room.toLobbyState().players,
        settings: room.settings,
        hostId: room.hostId,
      });
      socket.to(roomId).emit('player_joined', { player: room.toLobbyState().players.find((p) => p.id === userId) });
      sessionStore.set(userId, roomId);
    });

    socket.on('create_room', (payload, cb) => {
      if (payload?.userId) userId = payload.userId;
      if (payload?.displayName) displayName = payload.displayName;
      const settings = payload?.settings || {};
      const roomId = createRoom(userId, settings);
      const room = getRoom(roomId);
      room.addPlayer(userId, displayName, socket.id, true);
      socket.join(roomId);
      currentRoomId = roomId;
      socket.emit('room_joined', {
        roomId,
        players: room.toLobbyState().players,
        settings: room.settings,
        hostId: room.hostId,
      });
      sessionStore.set(userId, roomId);
      if (typeof cb === 'function') cb({ roomId });
    });

    socket.on('start_game', () => {
      const room = getRoom(currentRoomId);
      if (!room || room.phase !== PHASE.lobby) {
        socket.emit('error', { code: 'INVALID_STATE', message: 'Cannot start game' });
        return;
      }
      if (room.hostId !== userId) {
        socket.emit('error', { code: 'NOT_HOST', message: 'Only host can start' });
        return;
      }
      if (!room.startGame()) {
        socket.emit('error', { code: 'START_FAILED', message: 'Not enough players' });
        return;
      }
      room.players.forEach((p) => {
        const s = io.sockets.sockets.get(p.socketId);
        if (s) {
          s.emit('role_assigned', { roleId: p.roleId, encrypted: false });
          const mission = room.missions[p.id];
          if (mission) s.emit('mission_assigned', { missionId: mission.missionId, type: mission.type, title: mission.title, description: mission.description, targetValue: mission.targetValue, targetPlayerId: mission.targetPlayerId });
          if (ROLES[p.roleId]?.camp === 'mafia') s.join(`${currentRoomId}:mafia`);
        }
      });
      room.alliances = [];
      room.allianceInvites = {};
      const endTime = Date.now() + config.countdownDuration;
      io.to(currentRoomId).emit('phase_changed', { phase: PHASE.countdown, endTime });
      io.to(currentRoomId).emit('game_starting', { startAt: endTime });

      setTimeout(() => {
        const r = getRoom(currentRoomId);
        if (!r || r.phase !== PHASE.countdown) return;
        r.setPhase(PHASE.night, config.nightPhaseDuration);
        r.nightNumber = 1;
        const event = r.rollNightEventSeed();
        io.to(currentRoomId).emit('night_event', { eventId: event.id, name: event.name, description: event.description, effect: event.effect, silencedPlayerId: r.silencedPlayerId || null });
        const end = Date.now() + config.nightPhaseDuration;
        io.to(currentRoomId).emit('phase_changed', { phase: PHASE.night, endTime: end });
        setTimeout(() => {
          const rm = getRoom(currentRoomId);
          if (!rm || rm.phase !== PHASE.night) return;
          rm.resolveNight();
          rm.players.forEach((p) => {
            const mission = rm.missions[p.id];
            if (mission && !mission.completed) {
              const { getMissionProgress } = require('../game/missions');
              const prog = getMissionProgress(mission, rm.nightNumber, rm.eliminatedIds, p.isAlive);
              mission.progress = prog.progress;
              mission.currentStep = prog.currentStep;
              const s = io.sockets.sockets.get(p.socketId);
              if (s) s.emit('mission_progress', { missionId: mission.missionId, progress: prog.progress, currentStep: prog.currentStep });
            }
          });
          rm.checkMissionsAfterNight().forEach((pid) => {
            const s = io.sockets.sockets.get(rm.getPlayer(pid)?.socketId);
            if (s) s.emit('mission_completed', { missionId: rm.missions[pid]?.missionId, rewardXp: 50 });
          });
          rm.players.forEach((p) => {
            const role = ROLES[p.roleId];
            if (role?.evolvesTo && (rm.detectiveSuccessCount[p.id] || 0) >= (role.evolveAfter || 2)) {
              p.roleId = role.evolvesTo;
              const s = io.sockets.sockets.get(p.socketId);
              if (s) s.emit('role_evolved', { newRoleId: role.evolvesTo, title: 'Maître Détective' });
            }
          });
          rm.setPhase(PHASE.day_discussion, config.dayDiscussionDuration);
          const endDay = Date.now() + config.dayDiscussionDuration;
          io.to(currentRoomId).emit('phase_changed', { phase: PHASE.day_discussion, endTime: endDay });
          setTimeout(() => {
            const r2 = getRoom(currentRoomId);
            if (!r2 || r2.phase !== PHASE.day_discussion) return;
            r2.setPhase(PHASE.vote, config.votePhaseDuration);
            r2.votes = {};
            const endVote = Date.now() + config.votePhaseDuration;
            io.to(currentRoomId).emit('phase_changed', { phase: PHASE.vote, endTime: endVote });
            io.to(currentRoomId).emit('vote_request', { endTime: endVote });
            setTimeout(() => {
              const r3 = getRoom(currentRoomId);
              if (!r3 || r3.phase !== PHASE.vote) return;
              const { eliminatedId, votes } = r3.resolveVote();
              io.to(currentRoomId).emit('vote_result', { votes: r3.votes, eliminatedId: eliminatedId || null });
              if (eliminatedId) {
                io.to(currentRoomId).emit('elimination', {
                  targetId: eliminatedId,
                  roleRevealed: r3.rolesRevealed[eliminatedId] || 'citizen',
                  reason: 'vote',
                });
              }
              const winner = r3.checkVictory();
              if (winner) {
                r3.setPhase(PHASE.game_over);
                r3.checkMissionsAfterGame(winner).forEach((pid) => {
                  const s = io.sockets.sockets.get(r3.getPlayer(pid)?.socketId);
                  if (s) s.emit('mission_completed', { missionId: r3.missions[pid]?.missionId, rewardXp: 50 });
                });
                r3.players.forEach((p) => sessionStore.remove(p.id));
                const participants = r3.players.map((p) => ({
                  userId: p.id,
                  roleId: p.roleId,
                  isWinner: winner === 'joker' ? p.roleId === 'joker' : (ROLES[p.roleId]?.camp === winner),
                  survived: p.isAlive,
                }));
                db.saveMatch(r3.id, winner, r3.startedAt || Date.now(), Date.now(), participants, r3.settings?.ranked).catch((err) => console.error('db.saveMatch', err));
                io.to(currentRoomId).emit('game_over', {
                  winnerCamp: winner,
                  summary: {},
                  rolesRevealed: r3.rolesRevealed,
                });
                deleteRoom(currentRoomId);
                return;
              }
              r3.setPhase(PHASE.elimination);
              const endElim = Date.now() + config.eliminationDisplayDuration;
              io.to(currentRoomId).emit('phase_changed', { phase: PHASE.elimination, endTime: endElim });
              setTimeout(() => runNextNight(io, currentRoomId), config.eliminationDisplayDuration);
            }, config.votePhaseDuration);
          }, config.dayDiscussionDuration);
        }, config.nightPhaseDuration);
      }, config.countdownDuration);
    });

    function runNextNight(roomId) {
      const r = getRoom(roomId);
      if (!r || r.phase !== PHASE.elimination) return;
      r.setPhase(PHASE.night, config.nightPhaseDuration);
      r.nightNumber++;
      r.nightActions = {};
      const event = r.rollNightEventSeed();
      io.to(roomId).emit('night_event', { eventId: event.id, name: event.name, description: event.description, effect: event.effect, silencedPlayerId: r.silencedPlayerId || null });
      const end = Date.now() + config.nightPhaseDuration;
      io.to(roomId).emit('phase_changed', { phase: PHASE.night, endTime: end });
      setTimeout(() => {
        const rm = getRoom(roomId);
        if (!rm || rm.phase !== PHASE.night) return;
        rm.resolveNight();
        rm.players.forEach((p) => {
          const mission = rm.missions[p.id];
          if (mission && !mission.completed) {
            const { getMissionProgress } = require('../game/missions');
            const prog = getMissionProgress(mission, rm.nightNumber, rm.eliminatedIds, p.isAlive);
            mission.progress = prog.progress;
            mission.currentStep = prog.currentStep;
            const s = io.sockets.sockets.get(p.socketId);
            if (s) s.emit('mission_progress', { missionId: mission.missionId, progress: prog.progress, currentStep: prog.currentStep });
          }
        });
        rm.checkMissionsAfterNight().forEach((pid) => {
          const s = io.sockets.sockets.get(rm.getPlayer(pid)?.socketId);
          if (s) s.emit('mission_completed', { missionId: rm.missions[pid]?.missionId, rewardXp: 50 });
        });
        rm.players.forEach((p) => {
          const role = ROLES[p.roleId];
          if (role?.evolvesTo && (rm.detectiveSuccessCount[p.id] || 0) >= (role.evolveAfter || 2)) {
            p.roleId = role.evolvesTo;
            const s = io.sockets.sockets.get(p.socketId);
            if (s) s.emit('role_evolved', { newRoleId: role.evolvesTo, title: 'Maître Détective' });
          }
        });
        rm.setPhase(PHASE.day_discussion, config.dayDiscussionDuration);
        const endDay = Date.now() + config.dayDiscussionDuration;
        io.to(roomId).emit('phase_changed', { phase: PHASE.day_discussion, endTime: endDay });
        setTimeout(() => {
          const r2 = getRoom(roomId);
          if (!r2 || r2.phase !== PHASE.day_discussion) return;
          r2.setPhase(PHASE.vote, config.votePhaseDuration);
          r2.votes = {};
          const endVote = Date.now() + config.votePhaseDuration;
          io.to(roomId).emit('phase_changed', { phase: PHASE.vote, endTime: endVote });
          io.to(roomId).emit('vote_request', { endTime: endVote });
          setTimeout(() => {
            const r3 = getRoom(roomId);
            if (!r3 || r3.phase !== PHASE.vote) return;
            const { eliminatedId } = r3.resolveVote();
            io.to(roomId).emit('vote_result', { votes: r3.votes, eliminatedId: eliminatedId || null });
            if (eliminatedId) {
              io.to(roomId).emit('elimination', {
                targetId: eliminatedId,
                roleRevealed: r3.rolesRevealed[eliminatedId] || 'citizen',
                reason: 'vote',
              });
            }
            const winner = r3.checkVictory();
            if (winner) {
              r3.setPhase(PHASE.game_over);
              r3.checkMissionsAfterGame(winner).forEach((pid) => {
                const s = io.sockets.sockets.get(r3.getPlayer(pid)?.socketId);
                if (s) s.emit('mission_completed', { missionId: r3.missions[pid]?.missionId, rewardXp: 50 });
              });
              r3.players.forEach((p) => sessionStore.remove(p.id));
              const participants = r3.players.map((p) => ({
                userId: p.id,
                roleId: p.roleId,
                isWinner: winner === 'joker' ? p.roleId === 'joker' : (ROLES[p.roleId]?.camp === winner),
                survived: p.isAlive,
              }));
              db.saveMatch(r3.id, winner, r3.startedAt || Date.now(), Date.now(), participants, r3.settings?.ranked).catch((err) => console.error('db.saveMatch', err));
              io.to(roomId).emit('game_over', {
                winnerCamp: winner,
                summary: {},
                rolesRevealed: r3.rolesRevealed,
              });
              deleteRoom(roomId);
              return;
            }
            r3.setPhase(PHASE.elimination);
            setTimeout(() => runNextNight(roomId), config.eliminationDisplayDuration);
          }, config.votePhaseDuration);
        }, config.dayDiscussionDuration);
      }, config.nightPhaseDuration);
    }

    socket.on('night_action', (payload) => {
      if (!rateLimit.check(socket.id)) {
        sendSocketError(socket, 'RATE_LIMITED', 'Too many requests');
        return;
      }
      const room = getRoom(currentRoomId);
      if (!room) return;
      const result = room.submitNightAction(userId, payload?.actionType, payload?.targetId, payload?.payload);
      if (result.ok) socket.emit('action_result', { success: true });
      else socket.emit('action_result', { success: false, message: result.message });
    });

    socket.on('vote', (payload) => {
      if (!rateLimit.check(socket.id)) {
        sendSocketError(socket, 'RATE_LIMITED', 'Too many requests');
        return;
      }
      const room = getRoom(currentRoomId);
      if (!room) return;
      const targetId = payload?.targetId ?? payload;
      const result = room.submitVote(userId, targetId || null);
      if (result.ok) socket.emit('action_result', { success: true });
      else socket.emit('action_result', { success: false, message: result.message });
    });

    socket.on('mafia_chat', (payload) => {
      if (!currentRoomId) return;
      const room = getRoom(currentRoomId);
      const player = room?.getPlayer(userId);
      if (!player || !ROLES[player.roleId] || ROLES[player.roleId].camp !== 'mafia') return;
      const message = (payload?.message || '').toString().slice(0, 300);
      if (!message.trim()) return;
      io.to(`${currentRoomId}:mafia`).emit('mafia_chat', { playerId: userId, displayName: player.name, message: message.trim(), timestamp: Date.now() });
    });

    socket.on('create_alliance', (payload, cb) => {
      const room = getRoom(currentRoomId);
      if (!room) return;
      const result = room.createAlliance(userId, payload?.name);
      if (result.ok) {
        socket.join(`${currentRoomId}:alliance:${result.allianceId}`);
        if (typeof cb === 'function') cb({ success: true, allianceId: result.allianceId });
      } else {
        socket.emit('error', { code: 'ALLIANCE_CREATE_FAILED', message: result.message });
        if (typeof cb === 'function') cb({ success: false, message: result.message });
      }
    });

    socket.on('alliance_invite', (payload) => {
      const room = getRoom(currentRoomId);
      if (!room) return;
      const result = room.inviteToAlliance(userId, payload?.targetPlayerId, payload?.allianceId);
      if (result.ok) {
        const targetSocketId = room.getPlayer(payload.targetPlayerId)?.socketId;
        if (targetSocketId) {
          io.to(targetSocketId).emit('alliance_update', { type: 'invite', fromPlayerId: userId, allianceId: payload.allianceId });
        }
      } else socket.emit('error', { code: 'ALLIANCE_INVITE_FAILED', message: result.message });
    });

    socket.on('alliance_accept', (payload, cb) => {
      const room = getRoom(currentRoomId);
      if (!room) return;
      const result = room.acceptAllianceInvite(userId, payload?.allianceId);
      if (result.ok) {
        const alliance = room.getAllianceForPlayer(userId);
        if (alliance) {
          socket.join(`${currentRoomId}:alliance:${alliance.id}`);
          io.to(`${currentRoomId}:alliance:${alliance.id}`).emit('alliance_update', { type: 'member_joined', allianceId: alliance.id, playerId: userId });
        }
        if (typeof cb === 'function') cb({ success: true });
      } else {
        socket.emit('error', { code: 'ALLIANCE_ACCEPT_FAILED', message: result.message });
        if (typeof cb === 'function') cb({ success: false, message: result.message });
      }
    });

    socket.on('alliance_chat', (payload) => {
      if (!currentRoomId) return;
      const room = getRoom(currentRoomId);
      const alliance = room?.getAllianceForPlayer(userId);
      if (!alliance) return;
      const message = (payload?.message || '').toString().slice(0, 300);
      if (!message.trim()) return;
      const player = room.getPlayer(userId);
      io.to(`${currentRoomId}:alliance:${alliance.id}`).emit('alliance_chat', { playerId: userId, displayName: player?.name || 'Player', message: message.trim(), timestamp: Date.now() });
    });

    socket.on('leave_room', () => {
      if (currentRoomId) {
        const room = getRoom(currentRoomId);
        if (room) {
          room.removePlayer(userId);
          socket.leave(currentRoomId);
          socket.leave(`${currentRoomId}:mafia`);
          socket.to(currentRoomId).emit('player_left', { playerId: userId });
          if (room.players.length === 0) deleteRoom(currentRoomId);
        }
        sessionStore.remove(userId);
        currentRoomId = null;
      }
    });

    socket.on('disconnect', (reason) => {
      logger.info('socket_disconnect', { socketId: socket.id, reason });
      rateLimit.cleanup(socket.id);
      const room = getRoom(currentRoomId);
      if (room) {
        room.disconnectPlayer(userId, config.reconnectGraceMs, (removedId) => {
          const r = getRoom(currentRoomId);
          if (r) {
            io.to(currentRoomId).emit('player_left', { playerId: removedId });
            if (r.players.length === 0) deleteRoom(currentRoomId);
          }
          sessionStore.remove(removedId);
        });
      }
    });
  });

  return io;
}

module.exports = { attachSocket };
