# MAFIA: SECRET SOCIETY — Plan de mise à niveau production

Document unique : architecture, étapes, et références de code pour les 13 axes de montée en production.

---

## 1. Architecture globale mise à jour

### 1.1 Schéma

```
[Flutter App]
  ├── Auth (Firebase/Supabase) → token → Backend /auth/verify
  ├── Socket.IO (game, voice signaling) ←→ Backend Socket
  ├── REST (profile, leaderboard, ranked) ←→ Backend Express
  ├── Local discovery (mDNS / Nearby) ←→ Peers ou Backend LAN
  └── Voice (Agora/WebRTC) ←→ TURN/STUN ou Agora Cloud

[Backend Node.js]
  ├── Express (REST: auth, matchmaking, profile, leaderboard, ranked)
  ├── Socket.IO (rooms, phases, missions, events, alliances, voice room token)
  ├── DB (Postgres/Supabase): profiles, matches, stats, rankings, alliances
  ├── Auth middleware: verify Firebase/Supabase token → userId
  ├── mDNS/LAN discovery service (optionnel, pour parties locales)
  └── Agora token server (optionnel) ou WebRTC signaling via Socket
```

### 1.2 Principes

- **Autorité serveur** : toutes les décisions de jeu (phases, votes, missions, évolution) restent côté backend.
- **Reconnexion** : sessionStore + game_state_sync + re-join room/mafia, missions ré-émises.
- **Auth** : chaque requête REST / Socket authentifiée via token vérifié (Firebase Admin / Supabase).
- **Voice** : canal séparé (Agora ou WebRTC) ; le backend peut fournir un token de salle (channel) par roomId.
- **Tests** : unit (game engine, reducer), integration (API, Socket flows), UI (Flutter widget/integration).
- **Déploiement** : Docker (backend + optionnel Postgres), env vars, health check, logs structurés.

---

## 2. Étapes par axe

### 2.1 Authentification réelle (Firebase Auth / Supabase)

| Étape | Frontend Flutter | Backend Node.js |
|-------|------------------|-----------------|
| 1 | Ajouter `firebase_core`, `firebase_auth`, `google_sign_in` (ou `supabase_flutter`). | Ajouter `firebase-admin` ou `@supabase/supabase-js` pour vérifier le token. |
| 2 | `lib/core/auth/auth_service.dart` : signInWithGoogle, signInWithEmail, getIdToken(), signOut. | `POST /auth/verify` : vérifier idToken, extraire uid/email, renvoyer { userId, displayName, email }. |
| 3 | `AuthStateProvider` (Riverpod) : User? ; au démarrage vérifier auth puis naviguer (splash → onboarding/login/home). | Middleware `requireAuth`: lire Authorization Bearer, appeler verify, attacher userId à req. |
| 4 | LoginScreen : appeler AuthService, puis stocker token et aller à Home. Socket handshake : auth: { token } ou userId + token. | Socket : handshake.auth.token → verify → userId/displayName ; sinon refuser ou guest. |
| 5 | Splash : SharedPreferences "onboarding_done" → Home ou Onboarding ; si auth déjà connecté → Home. | — |

**Fichiers créés/modifiés** : `auth_service.dart`, `auth_provider.dart`, `login_screen.dart`, `splash_screen.dart`, `main.dart` (init Firebase), backend `auth.js`, `middleware/auth.js`, `socket/index.js` (handshake verify).

---

### 2.2 Découverte locale (Nearby Connections / mDNS)

| Étape | Frontend Flutter | Backend Node.js |
|-------|------------------|-----------------|
| 1 | Package `multicast_dns` pour mDNS (scan `_mafia._udp.local`). | Service mDNS optionnel : annoncer `_mafia._udp` sur le LAN avec roomId/port. |
| 2 | `LocalDiscoveryService` : startScan(), stopScan(), stream de `HostEntry(hostId, roomId, displayName, address, port)`. | Route REST `GET /lan/hosts` (si backend sert le LAN) ou laisser les clients en P2P mDNS. |
| 3 | LocalDiscoveryScreen : liste des hôtes trouvés, tap → rejoindre avec address:port (Socket ou REST). | Config CORS/port pour accepter les connexions LAN. |
| 4 | (Option) `nearby_connections` pour Android : discovery + transfert sans backend. | — |

**Fichiers** : `lib/features/local_discovery/domain/local_discovery_service.dart`, `local_discovery_screen.dart` (brancher le service), backend `src/lan/mdns.js` (optionnel).

---

### 2.3 Voice chat (WebRTC ou Agora)

| Étape | Frontend Flutter | Backend Node.js |
|-------|------------------|-----------------|
| 1 | Abstraction `VoiceChatService` : join(roomId), leave(), mute/unmute. Implémentation Agora : `agora_rtc_engine`, appId, token. | Endpoint `POST /voice/token` : requireAuth, roomId → générer Agora RTC token (channel = roomId), renvoyer { token, channel, uid }. |
| 2 | DayScreen / Lobby : bouton micro, appeler VoiceChatService.join(roomId) avec token récupéré via REST. | Socket event `voice_ready` (optionnel) : indiquer que le token est prêt pour la room. |
| 3 | (Alternative) WebRTC : signaling via Socket (offer/answer/ice), Flutter `flutter_webrtc`. | Socket events `webrtc_offer`, `webrtc_answer`, `webrtc_ice` relayés entre pairs de la room. |

**Fichiers** : `lib/core/voice/voice_chat_service.dart`, `lib/core/voice/agora_voice_service.dart`, `api_client.dart` (getVoiceToken), backend `src/rest/routes/voice.js`, optionnel `src/voice/agora_token.js`.

---

### 2.4 Polish assets et animations UI

| Étape | Détail |
|-------|--------|
| 1 | **Assets** : `assets/images/` (logo, icônes, fonds), `assets/sounds/` (ambience, music, sfx, voice), `assets/animations/` (Lottie). Référencer dans `pubspec.yaml`. |
| 2 | **Constantes d’animation** : `lib/core/theme/app_animations.dart` (durations, curves) ; réutiliser dans les écrans. |
| 3 | **Écrans** : transitions de page (slide/fade), feedback tactile sur boutons, micro-animations (timer pulse, glow on tap). |
| 4 | **Sons** : jouer ambiance en jeu, SFX sur vote/élimination (via `audioplayers` ou `just_audio`). |

**Fichiers** : `app_animations.dart`, mises à jour `splash_screen`, `elimination_screen`, `night_screen`, `pubspec.yaml` (audioplayers si besoin).

---

### 2.5 Missions avancées (évolutives)

| Étape | Backend | Flutter |
|-------|---------|---------|
| 1 | **Missions dynamiques** : `missions.js` — étapes (steps) par mission, progression (progress[]) mise à jour après chaque nuit/vote. Ex. "Survivant" : step 1 = 1 nuit, step 2 = 2 nuits, step 3 = 3 nuits avec récompense intermédiaire. | Modèle `SecretMission` avec `steps[]`, `currentStep`, `rewards[]` ; MissionCard affiche la progression. |
| 2 | Événement `mission_progress` : serveur envoie { missionId, step, progress } pour mise à jour UI. | Écouter `mission_progress`, mettre à jour l’état mission. |
| 3 | Récompenses : XP ou effet spécial (ex. révélation partielle) stocké dans la room. | Afficher récompense dans MissionCard ou toast. |

**Fichiers** : `backend_server/src/game/missions.js` (steps, progress), `socket/index.js` (mission_progress), Flutter `secret_mission.dart`, `mission_card.dart`.

---

### 2.6 Événements de nuit avancés (blackout, double vote, chaos)

| Étape | Backend | Flutter |
|-------|---------|---------|
| 1 | Déjà en place : blackout, double_vote, silence, chaos dans `night_events.js`. S’assurer que resolveVote applique double_vote (un joueur aléatoire voit son vote compter double), chaos = 2 kills. | NightEventBanner affiche nom + description ; DayScreen/VoteScreen adaptent l’UI (masquer résultats si blackout, indiquer "double vote actif"). |
| 2 | Émettre `night_event` au début de la nuit avec { id, name, description, effect, silencedPlayerId? }. | Conserver currentNightEvent dans le state jeu, afficher dans NightScreen et DayScreen. |

**Fichiers** : `GameRoom.js` (resolveVote blackout/chaos/double_vote), `night_event_banner.dart`, `vote_screen.dart`.

---

### 2.7 Évolution de rôle multi-étapes

| Étape | Backend | Flutter |
|-------|---------|---------|
| 1 | `roles.js` : chaîne d’évolution (ex. detective → master_detective → grand_inquisiteur). Chaque rôle a `evolvesFrom` et `evolutionCondition` (ex. 2 enquêtes réussies). | RoleRegistry : tous les rôles avec étapes ; RoleEvolutionOverlay affiche l’évolution en plusieurs paliers. |
| 2 | GameRoom : suivre compteurs par joueur (detectiveSuccessCount, etc.) ; quand condition remplie, passer au rôle suivant, émettre `role_evolved` { roleId, previousRoleId, step }. | Écouter `role_evolved`, afficher overlay avec ancien → nouveau rôle. |

**Fichiers** : `roles.js` (évolution multi-étapes), `GameRoom.js`, `role_registry.dart`, `role_evolution_overlay.dart`.

---

### 2.8 Carte de nuit interactive (stratégie)

| Étape | Frontend Flutter | Backend |
|-------|------------------|---------|
| 1 | Nouvel écran ou overlay **NightMapScreen** : grille ou graphe de joueurs (avatars), liens optionnels (alliances secrètes), zones cliquables (cible médecin/détective). | Envoyer dans game_state_sync la liste des joueurs vivants avec positions optionnelles (x,y) pour placement sur la carte. |
| 2 | Clic sur un joueur → sélection comme cible (aligné avec night_action). Afficher son rôle uniquement si déjà révélé (éliminé). | Pas de changement majeur ; night_action reste comme aujourd’hui. |

**Fichiers** : `lib/features/game/presentation/night_map_screen.dart` ou widget `NightMapWidget` dans NightScreen.

---

### 2.9 Narrateur IA (voix nuit/jour/éliminations)

| Étape | Détail |
|-------|--------|
| 1 | **Service** `NarratorService` : playPhase(phaseId), playElimination(playerName, roleName). Fichiers audio pré-enregistrés par phase (nuit, jour, vote, elimination, game_over) + TTS optionnel. | Backend peut fournir une URL de piste audio par type (optionnel). |
| 2 | Intégration : à chaque phase_changed et elimination, appeler NarratorService avec le bon script. | — |
| 3 | (Option avancé) TTS cloud (ex. Google Cloud TTS) avec texte dynamique ; cache côté app. | — |

**Fichiers** : `lib/core/audio/narrator_service.dart`, `assets/sounds/voice/` (fichiers audio), appels depuis CountdownScreen, NightScreen, DayScreen, EliminationScreen, GameOverScreen.

---

### 2.10 Alliances secrètes et chat caché

| Étape | Backend | Flutter |
|-------|---------|---------|
| 1 | **Modèle** : alliances = { roomId: [ { id, memberIds[], name } ] }. Chat par alliance : room Socket `roomId:alliance:allianceId`. | Modèle `Alliance` (id, name, memberIds) ; SecretAllianceChatPanel (similaire MafiaChatPanel). |
| 2 | Events Socket : `alliance_invite`, `alliance_accept`, `alliance_chat`. Règles : max 2–3 joueurs par alliance, créée en jour (vote ou achat). | UI : bouton "Alliances" en jour → liste invitations / créer / rejoindre ; chat dans un drawer ou bottom sheet. |
| 3 | DB : persister alliances pour la partie (optionnel en mémoire dans GameRoom). | — |

**Fichiers** : `GameRoom.js` (alliances, joinAlliance, allianceChat), `socket/index.js` (alliance_*), `alliance_model.dart`, `secret_alliance_chat_panel.dart`.

---

### 2.11 Ranked et améliorations leaderboard

| Étape | Backend | Flutter |
|-------|---------|---------|
| 1 | **Ranked** : room settings `ranked: true` ; seules les parties ranked mettent à jour ELO. Séparation leaderboard `GET /leaderboard?mode=ranked` et `mode=all`. | Home : mode "Ranked" vs "Normal" ; créer room avec settings.ranked. |
| 2 | **Historique** : `GET /leaderboard/history/:userId` déjà en place ; ajouter filtres (season, mode). | LeaderboardScreen : onglets "Classement général" / "Ranked" / "Saison actuelle". |
| 3 | **Saisons** : table `seasons` (id, start, end) ; stats par saison ; récompenses de fin de saison (badges). | Afficher badge saison, rang (Bronze/Argent/Or, etc.) selon ELO. |

**Fichiers** : `repository.js` (ranked flag, seasons), `leaderboard.js` (query params), Flutter `leaderboard_screen.dart`, `api_client.dart`.

---

### 2.12 Tests automatisés

| Type | Flutter | Backend |
|------|---------|---------|
| **Unit** | `game_engine`: reducer, victory, RoleRegistry (déjà testables). `flutter test test/unit/`. | `game/roles.js`, `game/missions.js`, `game/night_events.js`, `db/repository.js` (Jest). |
| **Integration** | Tests de flux (login → home → lobby) avec mock Socket/API. `integration_test/`. | Tests API (Supertest) : POST /auth/verify, GET /leaderboard ; tests Socket (socket.io-client) : join_room, start_game. |
| **UI** | Widget tests pour GlowCard, MissionCard, NightEventBanner ; golden tests optionnels. | — |

**Fichiers** : `flutter_app/test/unit/game_engine_test.dart`, `flutter_app/integration_test/app_test.dart`, `backend_server/__tests__/` (Jest), `backend_server/jest.config.js`.

---

### 2.13 Déploiement et monitoring

| Étape | Détail |
|-------|--------|
| 1 | **Docker** : `Dockerfile` backend (node:18), `docker-compose.yml` (backend + postgres optionnel). Variables d’environnement (PORT, NODE_ENV, FIREBASE_*, DATABASE_URL). | — |
| 2 | **Scripts** : `scripts/deploy.sh` (build image, push, deploy) ; `scripts/health.sh` (curl /health). | Route `GET /health` (200 + version). |
| 3 | **Logs** : format structuré (JSON) avec requestId, userId, level. Optionnel : Winston + transport fichier ou cloud. | `src/logger.js` |
| 4 | **Monitoring** : endpoint `/metrics` (Prometheus) optionnel ; alertes sur erreurs 5xx et disconnect rate. | — |

**Fichiers** : `backend_server/Dockerfile`, `backend_server/docker-compose.yml`, `backend_server/src/health.js`, `scripts/deploy.sh`, `scripts/health.sh`, `src/logger.js`.

---

## 3. Ordre d’implémentation recommandé

1. **Auth** (Flutter + Backend) — base pour tout le reste.
2. **Tests** (structure + quelques tests unit backend + game_engine Flutter).
3. **Ranked & leaderboard** (petites extensions).
4. **Missions dynamiques + événements de nuit** (déjà partiellement là, compléter).
5. **Évolution de rôle multi-étapes** (backend + UI).
6. **Polish** (animations, assets, sons).
7. **Night map** (widget Flutter).
8. **Narrateur** (service + assets).
9. **Alliances & chat secret** (Socket + UI).
10. **Voice** (Agora ou WebRTC).
11. **Local discovery** (mDNS).
12. **Déploiement & monitoring** (Docker, health, logs).

---

## 4. Référence des fichiers existants à modifier

- **Flutter** : `main.dart` (Firebase init), `app_router.dart`, `login_screen.dart`, `splash_screen.dart`, `night_screen.dart`, `api_client.dart`, `socket_service.dart`, `game_engine`, `leaderboard_screen.dart`, `profile_screen.dart`.
- **Backend** : `src/index.js`, `src/socket/index.js`, `src/rest/routes/auth.js`, `src/game/GameRoom.js`, `src/game/roles.js`, `src/game/missions.js`, `src/game/night_events.js`, `src/db/repository.js`, `src/rest/routes/leaderboard.js`, `src/rest/routes/profile.js`.

Ce document sert de référence unique pour toute l’équipe ; les implémentations concrètes sont dans le code (voir les fichiers listés dans chaque sous-section).
