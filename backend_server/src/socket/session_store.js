/**
 * Session store: userId -> { roomId, joinedAt }
 * Used for reconnection: when a socket reconnects with the same userId, we re-join them to the room.
 * In production, use Redis for multi-instance support.
 */
const sessions = new Map();

const RECONNECT_GRACE_MS = 60 * 1000; // 60 seconds to reconnect before slot is freed

function set(userId, roomId) {
  sessions.set(userId, { roomId, joinedAt: Date.now() });
}

function get(userId) {
  return sessions.get(userId);
}

function remove(userId) {
  sessions.delete(userId);
}

function getRoomId(userId) {
  const s = sessions.get(userId);
  return s ? s.roomId : null;
}

module.exports = { set, get, remove, getRoomId, RECONNECT_GRACE_MS };
