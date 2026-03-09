const { GameRoom } = require('./GameRoom');

const rooms = new Map();

function createRoom(hostId, settings = {}) {
  const roomId = `room_${Date.now()}_${Math.random().toString(36).slice(2, 9)}`;
  const room = new GameRoom(roomId, hostId, settings);
  rooms.set(roomId, room);
  return roomId;
}

function getRoom(roomId) {
  return rooms.get(roomId);
}

function deleteRoom(roomId) {
  const room = rooms.get(roomId);
  if (room) room.clearPhaseTimer?.();
  rooms.delete(roomId);
}

module.exports = { createRoom, getRoom, deleteRoom, rooms };
