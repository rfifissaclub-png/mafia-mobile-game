/**
 * Per-socket rate limit: max N events per minute per socket.
 * In production use Redis for cross-instance limits.
 */
const limitBySocketId = new Map();
const WINDOW_MS = 60 * 1000;
const MAX_EVENTS_PER_WINDOW = 60;

function check(socketId) {
  const now = Date.now();
  let rec = limitBySocketId.get(socketId);
  if (!rec) {
    rec = { count: 0, windowStart: now };
    limitBySocketId.set(socketId, rec);
  }
  if (now - rec.windowStart > WINDOW_MS) {
    rec.count = 0;
    rec.windowStart = now;
  }
  rec.count++;
  if (rec.count > MAX_EVENTS_PER_WINDOW) return false;
  return true;
}

function cleanup(socketId) {
  limitBySocketId.delete(socketId);
}

module.exports = { check, cleanup, WINDOW_MS, MAX_EVENTS_PER_WINDOW };
