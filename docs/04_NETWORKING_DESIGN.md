# MAFIA: SECRET SOCIETY — Multiplayer Networking Design

## 1. Vue d’ensemble

- **En ligne** : Socket.IO (TCP/WebSocket) pour le jeu en temps réel ; REST (Express) pour auth, profils, matchmaking (création de salle, liste des rooms), leaderboard.
- **Local** : même protocole Socket.IO, mais le serveur peut être un processus local (ex. Node sur la machine hôte) ou une connexion directe device-to-device ; la découverte se fait en LAN (mDNS/Bonjour ou Nearby Connections).

---

## 2. Authentification et session

- Client se connecte avec **Firebase/Supabase token** (ID token ou access_token).
- **REST** : header `Authorization: Bearer <token>` sur chaque requête.
- **Socket.IO** : token envoyé au handshake (`auth: { token }`) ; le serveur valide et associe la socket à un `userId`. Toute émission ultérieure est liée à ce `userId`.
- En cas de token expiré : renvoyer 401 (REST) ou déconnecter la socket avec raison `auth_failed` ; le client renouvelle le token et se reconnecte.

---

## 3. Protocole Socket.IO — Events

Convention : **server → client** = `snake_case` ; **client → server** = même nom pour symétrie. Payloads en JSON.

### 3.1 Connexion et salle

| Event (direction) | Payload | Description |
|------------------|---------|-------------|
| `join_room` (C→S) | `{ roomId, mode?: "public" \| "private" }` | Rejoindre une room (après matchmaking ou code). |
| `room_joined` (S→C) | `{ roomId, players[], settings }` | Confirmation + liste des joueurs et paramètres. |
| `player_joined` (S→C) | `{ player }` | Broadcast dans la room. |
| `player_left` (S→C) | `{ playerId, reason? }` | Un joueur a quitté ou été déconnecté. |
| `create_room` (C→S) | `{ settings }` | Créer une room (optionnel : via REST puis join_room). |

### 3.2 Lobby

| Event | Payload | Description |
|-------|---------|-------------|
| `lobby_update` (S→C) | `{ players[], hostId, countdownStarted?, startAt? }` | Mise à jour du lobby. |
| `start_game` (C→S) | — | Seul l’hôte peut envoyer. |
| `game_starting` (S→C) | `{ startAt }` | Décompte lancé. |

### 3.3 Jeu (phases)

| Event | Payload | Description |
|-------|---------|-------------|
| `phase_changed` (S→C) | `{ phase, endTime, data? }` | Nouvelle phase (night/day/vote/elimination). |
| `role_assigned` (S→C) | `{ roleId, encrypted? }` | Envoyé à chaque joueur individuellement (room + socket). |
| `night_action_request` (S→C) | `{ availableActions[] }` | Demande d’action pour le rôle du joueur. |
| `night_action` (C→S) | `{ actionType, targetId?, payload? }` | Envoi de l’action (validée côté serveur). |
| `action_result` (S→C) | `{ success, message?, data? }` | Résultat de l’action (pour celui qui a agi). |
| `vote_request` (S→C) | `{ endTime }` | Ouverture du vote. |
| `vote` (C→S) | `{ targetId? }` | Vote (null = abstention). |
| `vote_result` (S→C) | `{ votes[], eliminatedId? }` | Résultat du vote (après fin du timer). |
| `elimination` (S→C) | `{ targetId, roleRevealed, reason }` | Joueur éliminé. |
| `game_over` (S→C) | `{ winnerCamp, summary, rolesRevealed }` | Fin de partie. |

### 3.4 Sync et robustesse

| Event | Payload | Description |
|-------|---------|-------------|
| `game_state_sync` (S→C) | `{ stateVersion, fullState }` | Envoi de l’état complet (reconnexion ou correction). |
| `ping` / `pong` | — | Garde le lien ; optionnel si Socket.IO heartbeat suffit. |
| `error` (S→C) | `{ code, message }` | Erreur métier (ex. action invalide, trop tard). |

---

## 4. REST API (résumé)

- `POST /auth/verify` — Vérifier token, retourner profil ou 401.
- `GET/PATCH /profile` — Profil utilisateur (avatar, pseudo, stats).
- `POST /matchmaking/find` — Trouver ou créer une room (public/private) ; retourne `roomId`.
- `GET /rooms/:id` — Infos room (si autorisé).
- `GET /leaderboard` — Classement global / amis.
- `GET /history` — Historique des parties de l’utilisateur.

---

## 5. Mode local (LAN / Nearby)

- **Découverte** :  
  - Android : Nearby Connections API ou mDNS (service type `_mafia._tcp`).  
  - iOS / Desktop : mDNS/Bonjour (même type de service).  
- **Hôte** : lance un serveur Socket.IO (Node) en écoute sur une interface locale (ex. 0.0.0.0:3000) et annonce son adresse + port via le service découvert.
- **Clients** : découvrent l’adresse, se connectent en Socket.IO à `http://<host-ip>:3000`. Pas d’auth obligatoire en local (option : code PIN court).
- **Game state** : entièrement géré par l’hôte (même GameRoom que serveur cloud) ; pas de persistance Firestore pour la partie locale (option : enregistrer en local pour stats).

---

## 6. Reconnexion

- En cas de déconnexion Socket : client tente de se reconnecter avec le même token.
- Serveur : garde la room et le `userId` pendant un délai (ex. 60 s). Si le joueur se reconnecte, il envoie `game_state_sync` pour rattraper l’état.
- Si la room a été supprimée ou le jeu terminé : événement `room_closed` ou `game_over` et redirection vers le lobby/menu.

---

## 7. Anti-cheat (réseau)

- Toutes les actions de jeu (vote, pouvoir) sont **envoyées au serveur** ; le serveur vérifie phase, rôle, cooldowns, et met à jour l’état. Aucune décision prise côté client.
- Rôles distribués de façon **déterministe** (seed + roomId) et **chiffrés** jusqu’à la révélation.
- **Rate limiting** par socket et par room pour éviter le spam.
- **Validation des timestamps** : rejet des actions hors fenêtre de phase (marge de quelques secondes pour la latence).

Ce document sert de référence pour l’implémentation du **client Socket** (Flutter) et du **serveur Socket.IO** (Node.js).
