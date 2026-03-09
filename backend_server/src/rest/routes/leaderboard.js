const express = require('express');
const router = express.Router();
const db = require('../../db/repository');

router.get('/', async (req, res) => {
  try {
    const limit = Math.min(parseInt(req.query.limit, 10) || 100, 100);
    const mode = req.query.mode || 'all'; // 'all' | 'ranked'
    const entries = await db.getLeaderboard(limit, mode);
    res.json({ leaderboard: entries });
  } catch (err) {
    res.status(500).json({ code: 'INTERNAL', message: err.message });
  }
});

router.get('/history/:userId', async (req, res) => {
  try {
    const limit = Math.min(parseInt(req.query.limit, 10) || 20, 50);
    const history = await db.getMatchHistory(req.params.userId, limit);
    res.json({ history });
  } catch (err) {
    res.status(500).json({ code: 'INTERNAL', message: err.message });
  }
});

module.exports = router;
