# MAFIA: SECRET SOCIETY — Architecture Globale

## 1. Vue d'ensemble du système

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                           COUCHE CLIENT (Flutter)                                │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐ │
│  │   UI Layer  │  │  Game Engine│  │  Networking │  │  Voice / Local Discovery│ │
│  │  (screens,  │  │  (rules,    │  │  (Socket.IO │  │  (WebRTC, Nearby API)   │ │
│  │   widgets)  │  │   phases)   │  │   client)   │  │                         │ │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └────────────┬────────────┘ │
│         │                │                │                       │              │
│         └────────────────┴────────────────┴───────────────────────┘              │
│                                    │                                             │
│                         ┌──────────▼──────────┐                                  │
│                         │   State Management   │  (Riverpod/Bloc)                │
│                         │   + Dependency Inj.  │                                  │
│                         └──────────┬──────────┘                                  │
└────────────────────────────────────┼─────────────────────────────────────────────┘
                                     │
                    ┌────────────────┼────────────────┐
                    │                │                │
              ┌─────▼─────┐   ┌──────▼──────┐   ┌─────▼─────┐
              │  WebSocket │   │   REST API   │   │  Firebase  │
              │  (game     │   │  (auth,      │   │  / Supabase│
              │   realtime)│   │   profiles)  │   │  (persist) │
              └─────┬──────┘   └──────┬──────┘   └─────┬──────┘
                    │                 │                 │
┌───────────────────▼─────────────────▼─────────────────▼───────────────────────────┐
│                        COUCHE SERVEUR (Node.js)                                   │
│  ┌─────────────────────────────────────────────────────────────────────────────┐ │
│  │  Socket.IO Server  │  Express REST  │  Game Room Manager  │  Anti-Cheat      │ │
│  └─────────────────────────────────────────────────────────────────────────────┘ │
│  ┌─────────────────────────────────────────────────────────────────────────────┐ │
│  │  Auth (Firebase Admin / Supabase)  │  Matchmaking  │  Leaderboard Service   │ │
│  └─────────────────────────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────┬───────────────────────────────────────────┘
                                        │
                    ┌───────────────────┼───────────────────┐
                    │                   │                   │
              ┌─────▼─────┐      ┌──────▼──────┐     ┌──────▼──────┐
              │ Firestore │      │   Redis     │     │  Storage    │
              │ / Supabase│      │  (sessions, │     │  (assets,   │
              │ (DB principal)   │   matchmaking)     │   sounds)   │
              └───────────┘      └─────────────┘     └─────────────┘
```

---

## 2. Principes architecturaux

### 2.1 Clean Architecture (côté Flutter)

- **Domain** : entités pures, règles métier (rôles, phases, votes).
- **Data** : repositories, sources (API, Socket, local).
- **Presentation** : écrans, widgets, state (Riverpod/Bloc).

Les couches externes dépendent toujours vers l’intérieur (Domain ne dépend de rien).

### 2.2 Feature Modular Architecture

Chaque feature = module avec ses propres :
- `domain/` (entities, use cases)
- `data/` (repos, DTOs)
- `presentation/` (screens, providers)

Modules principaux : `auth`, `lobby`, `game`, `profile`, `voice`, `local_discovery`, `shop`.

### 2.3 Backend

- **Node.js** : runtime.
- **Socket.IO** : jeu en temps réel (rooms, phases, votes, synchronisation).
- **Express** : REST pour auth, profils, leaderboard, matchmaking (création de salle, etc.).
- **Firebase / Supabase** : auth (Google, email), Firestore/Postgres pour utilisateurs, parties, classements.

---

## 3. Flux de données principaux

### 3.1 Connexion et authentification

1. Client Flutter → Firebase/Supabase Auth (Google / Email).
2. Token renvoyé → envoyé au backend (REST ou Socket handshake).
3. Backend valide le token, crée ou récupère le profil (Firestore/Supabase).
4. Session associée à un `userId` pour toutes les actions (Socket + REST).

### 3.2 Mode local (LAN / Nearby)

1. Hôte : discovery (Nearby Connections / mDNS/Bonjour) + serveur Socket.IO local (ou WebSocket minimal).
2. Invités : découverte des hôtes → connexion au même réseau.
3. Game state : hébergé sur l’appareil de l’hôte ; synchronisation via Socket local (pas de cloud pour le game state).
4. Rôles : générés et distribués par l’hôte, chiffrés jusqu’à la révélation.

### 3.3 Mode en ligne

1. Client → Socket.IO vers serveur cloud.
2. Matchmaking : client demande une room (publique/privée) ou rejoint par code/invitation.
3. Serveur : crée la room, gère la machine à états du jeu (phases, votes, capacités).
4. Toutes les actions (vote, utilisation de pouvoir) → Socket → serveur → validation anti-triche → broadcast à la room.
5. Persistance : fin de partie → sauvegarde résultat (Firestore/Supabase) pour stats, classement, achievements.

### 3.4 Voice

- **Discussion** : WebRTC (ou service tiers type Agora/Livekit) pour discussion vocale.
- **Spatial voice** : optionnel, positions des joueurs sur la map utilisées pour atténuation/pan.
- Push-to-talk et mute : signaux envoyés via Socket ou canal data WebRTC.

---

## 4. Sécurité et anti-triche

- **Validation côté serveur** : toute action de jeu (vote, pouvoir) validée par le serveur ; le client ne fait pas autorité.
- **Rôles chiffrés** : distribution des rôles avec clé dérivée (roomId + seed) ; révélation uniquement au moment prévu.
- **Sync checks** : hash du state partagé (ou version) pour détecter désynchronisation ; reconnexion avec resync.
- **Rate limiting** : sur Socket et REST pour éviter abus et bots.
- **Authentification** : chaque requête Socket/REST liée à un utilisateur authentifié.

---

## 5. Stack technique résumée

| Composant        | Technologie                          |
|------------------|--------------------------------------|
| Frontend         | Flutter (stable), Dart 3             |
| State            | Riverpod (recommandé) ou Bloc        |
| Realtime game    | Socket.IO client                     |
| Backend          | Node.js, Socket.IO, Express          |
| Base de données  | Firebase Firestore ou Supabase       |
| Auth             | Firebase Auth ou Supabase Auth       |
| Voice            | WebRTC ou SDK (Agora/Livekit)        |
| Local discovery  | Nearby Connections API / LAN (mDNS)  |
| Assets / CDN      | Firebase Storage ou Supabase Storage |

---

## 6. Prochaines étapes (dans l’ordre)

1. **Structure des dossiers** : créer l’arborescence complète `flutter_app`, `backend_server`, `game_engine`, `docs`.
2. **Game engine** : spécification des rôles, phases, événements, et API interne (côté client + contrat serveur).
3. **Networking** : protocole Socket.IO (events, payloads), reconnexion, matchmaking.
4. **UI / Wireframes** : flux d’écrans, wireframes par mode (local, online, party).
5. **Implémentation** : bootstrap Flutter, bootstrap backend, puis intégration pas à pas.

Ce document sert de référence unique pour l’architecture globale de **MAFIA: SECRET SOCIETY**.
