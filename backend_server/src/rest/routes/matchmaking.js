const express = require('express');
const router = express.Router();
const { createRoom, getRoom } = require('../../game/RoomManager');

/**
 * Créer une room. Retourne roomId.
 * Body: { settings?: { minPlayers, maxPlayers } }
 */
router.post('/create', (req, res) => {
  const userId = req.body?.userId || req.headers['x-user-id'] || 'anonymous';
  const settings = req.body?.settings || {};
  const roomId = createRoom(userId, settings);
  const room = getRoom(roomId);
  res.json({ roomId, hostId: room.hostId, settings: room.settings });
});

/**
 * Rejoindre une room par id (vérification uniquement).
 * Body: { roomId }
 */
router.post('/find', (req, res) => {
  const roomId = req.body?.roomId;
  const room = getRoom(roomId);
  if (!room) return res.status(404).json({ code: 'ROOM_NOT_FOUND', message: 'Room not found' });
  res.json({
    roomId,
    hostId: room.hostId,
    playersCount: room.players.length,
    settings: room.settings,
  });
});

/**
 * Infos publiques d'une room (si autorisé).
 */
router.get('/rooms/:id', (req, res) => {
  const room = getRoom(req.params.id);
  if (!room) return res.status(404).json({ code: 'ROOM_NOT_FOUND' });
  if (room.phase === 'lobby') {
    return res.json(room.toLobbyState());
  }
  res.json(room.toPublicState());
});

module.exports = router;
