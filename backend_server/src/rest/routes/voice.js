const express = require('express');
const router = express.Router();

/**
 * Retourne un token pour rejoindre le canal vocal (Agora).
 * En production : requireAuth, puis générer un RTC token avec agora-access-token.
 * Pour l'instant : placeholder (channel = roomId, token à configurer côté client Agora).
 */
router.post('/token', (req, res) => {
  const { roomId } = req.body || {};
  if (!roomId) {
    return res.status(400).json({ code: 'BAD_REQUEST', message: 'roomId required' });
  }
  res.json({
    token: process.env.AGORA_RTC_TOKEN || 'placeholder_token',
    channel: String(roomId),
    uid: Math.floor(Math.random() * 1e6),
  });
});

module.exports = router;
