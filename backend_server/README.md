# MAFIA: SECRET SOCIETY — Backend

Node.js + Express (REST) + Socket.IO (jeu temps réel).

## Structure

```
src/
├── index.js          # Point d'entrée
├── config/           # Port, CORS, durées des phases
├── game/             # Logique de partie
│   ├── GameRoom.js   # État d'une room, phases, rôles, votes, victoire
│   ├── roles.js      # Rôles et ordre de résolution nuit
│   └── RoomManager.js
├── socket/           # Handlers Socket.IO
│   └── index.js      # join_room, create_room, start_game, night_action, vote
└── rest/
    └── routes/       # auth, matchmaking, profile
```

## Installation

```bash
npm install
cp .env.example .env
```

## Lancer le serveur

```bash
npm start
# ou en dev avec rechargement
npm run dev
```

Par défaut : `http://localhost:3000`.

## REST

| Méthode | Route | Description |
|--------|--------|-------------|
| GET | /health | Santé du service |
| POST | /auth/verify | Vérifier token (Bearer), retourne userId/displayName |
| POST | /matchmaking/create | Créer une room (body: userId?, settings?) → roomId |
| POST | /matchmaking/find | Vérifier qu'une room existe (body: roomId) |
| GET | /matchmaking/rooms/:id | Infos publiques de la room |
| GET | /profile | Profil (header X-User-Id ou query userId) |
| PATCH | /profile | Mettre à jour le profil |

## Socket.IO

Connexion : `io(url, { auth: { userId?, displayName? } })`.

| Event (client → serveur) | Payload | Description |
|--------------------------|---------|-------------|
| create_room | { settings?, userId?, displayName? } | Crée une room et rejoint |
| join_room | { roomId, userId?, displayName? } | Rejoint une room existante |
| start_game | — | Lance la partie (hôte uniquement) |
| night_action | { actionType, targetId?, payload? } | Envoie une action nuit |
| vote | { targetId? } | Envoie un vote (null = abstention) |

| Event (serveur → client) | Payload |
|--------------------------|---------|
| room_joined | { roomId, players, settings, hostId } |
| player_joined | { player } |
| player_left | { playerId, reason? } |
| game_starting | { startAt } |
| phase_changed | { phase, endTime } |
| role_assigned | { roleId, encrypted? } |
| vote_request | { endTime } |
| vote_result | { votes, eliminatedId? } |
| elimination | { targetId, roleRevealed, reason } |
| game_over | { winnerCamp, summary, rolesRevealed } |
| action_result | { success, message? } |
| error | { code, message } |

## Variables d'environnement

Voir `.env.example`. Optionnel : Firebase/Supabase pour l'auth réelle.
