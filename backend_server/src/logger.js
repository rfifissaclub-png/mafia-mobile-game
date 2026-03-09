/**
 * Structured logging for production. Replace with Winston/Pino for JSON logs and transports.
 */
function log(level, message, meta = {}) {
  const ts = new Date().toISOString();
  const out = { level, message, ...meta, timestamp: ts };
  if (process.env.NODE_ENV === 'production') {
    console.log(JSON.stringify(out));
  } else {
    console.log(`[${ts}] ${level.toUpperCase()}: ${message}`, Object.keys(meta).length ? meta : '');
  }
}

module.exports = {
  info: (msg, meta) => log('info', msg, meta),
  warn: (msg, meta) => log('warn', msg, meta),
  error: (msg, meta) => log('error', msg, meta),
};
