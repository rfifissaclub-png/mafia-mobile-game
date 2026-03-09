require('dotenv').config();

module.exports = {
  port: Number(process.env.PORT) || 3000,
  nodeEnv: process.env.NODE_ENV || 'development',
  corsOrigins: process.env.CORS_ORIGINS?.split(',').map((o) => o.trim()) || ['*'],

  // Reconnexion: délai avant de retirer un joueur déconnecté
  reconnectGraceMs: 60 * 1000,

  // Durées (ms)
  countdownDuration: 4000,
  nightPhaseDuration: 60 * 1000,
  dayDiscussionDuration: 120 * 1000,
  votePhaseDuration: 45 * 1000,
  eliminationDisplayDuration: 8 * 1000,
};
