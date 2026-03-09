const express = require('express');
const router = express.Router();

/**
 * Vérifie le token (Firebase/Supabase) et retourne userId, displayName, email ou 401.
 * Si FIREBASE_PROJECT_ID est défini, utilise firebase-admin pour vérifier l'idToken.
 * Sinon : accepte tout Bearer comme userId (mode dev/guest).
 */
async function verifyToken(token) {
  if (process.env.FIREBASE_PROJECT_ID) {
    try {
      const admin = require('firebase-admin');
      const decoded = await admin.auth().verifyIdToken(token);
      return {
        userId: decoded.uid,
        displayName: decoded.name || decoded.email || 'Player',
        email: decoded.email || null,
      };
    } catch (e) {
      return null;
    }
  }
  return {
    userId: token.slice(0, 64) || 'guest',
    displayName: 'Player',
    email: null,
  };
}

router.post('/verify', async (req, res) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ code: 'UNAUTHORIZED', message: 'Missing or invalid token' });
  }
  const token = authHeader.slice(7);
  const payload = await verifyToken(token);
  if (!payload) return res.status(401).json({ code: 'INVALID_TOKEN', message: 'Token verification failed' });
  res.json(payload);
});

module.exports = router;
