const express = require('express');
const router = express.Router();
const db = require('../../db/repository');

const profiles = new Map();

router.get('/', async (req, res) => {
  const userId = req.headers['x-user-id'] || req.query.userId;
  if (!userId) return res.status(401).json({ code: 'UNAUTHORIZED' });
  const profile = profiles.get(userId) || { userId, displayName: 'Player', level: 1, xp: 0 };
  const stats = await db.getStatistics(userId);
  res.json({ ...profile, ...stats });
});

router.patch('/', (req, res) => {
  const userId = req.headers['x-user-id'] || req.body?.userId;
  if (!userId) return res.status(401).json({ code: 'UNAUTHORIZED' });
  const existing = profiles.get(userId) || { userId, displayName: 'Player', level: 1, xp: 0, gamesPlayed: 0, wins: 0 };
  const updated = { ...existing, ...req.body };
  delete updated.userId;
  updated.userId = userId;
  profiles.set(userId, updated);
  res.json(updated);
});

module.exports = router;
