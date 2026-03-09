/**
 * MAFIA: SECRET SOCIETY — Backend
 * Express (REST) + Socket.IO (game realtime)
 */

const http = require('http');
const express = require('express');
const cors = require('cors');
const config = require('./config');
const { attachSocket } = require('./socket');
const authRoutes = require('./rest/routes/auth');
const matchmakingRoutes = require('./rest/routes/matchmaking');
const profileRoutes = require('./rest/routes/profile');
const leaderboardRoutes = require('./rest/routes/leaderboard');
const voiceRoutes = require('./rest/routes/voice');

const app = express();
const server = http.createServer(app);

app.use(cors({ origin: config.corsOrigins }));
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', service: 'mafia-backend', version: process.env.npm_package_version || '1.0.0' });
});

app.use('/auth', authRoutes);
app.use('/matchmaking', matchmakingRoutes);
app.use('/profile', profileRoutes);
app.use('/leaderboard', leaderboardRoutes);
app.use('/voice', voiceRoutes);

attachSocket(server);

server.listen(config.port, () => {
  console.log(`MAFIA backend listening on port ${config.port}`);
});
