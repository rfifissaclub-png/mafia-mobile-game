/**
 * Structured error codes for REST and Socket. No stack traces in production.
 */
const ErrorCodes = {
  ROOM_NOT_FOUND: 'ROOM_NOT_FOUND',
  JOIN_FAILED: 'JOIN_FAILED',
  NOT_HOST: 'NOT_HOST',
  INVALID_STATE: 'INVALID_STATE',
  START_FAILED: 'START_FAILED',
  INVALID_PHASE: 'INVALID_PHASE',
  INVALID_ROLE: 'INVALID_ROLE',
  INVALID_TARGET: 'INVALID_TARGET',
  RATE_LIMITED: 'RATE_LIMITED',
  UNAUTHORIZED: 'UNAUTHORIZED',
  BAD_REQUEST: 'BAD_REQUEST',
  INTERNAL: 'INTERNAL',
};

function createError(code, message, statusCode = 400) {
  const err = new Error(message || code);
  err.code = code;
  err.statusCode = statusCode;
  return err;
}

function sendSocketError(socket, code, message) {
  socket.emit('error', { code, message: message || code });
}

module.exports = { ErrorCodes, createError, sendSocketError };
