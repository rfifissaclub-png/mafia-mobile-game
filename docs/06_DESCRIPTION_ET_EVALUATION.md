# MAFIA: SECRET SOCIETY — Description complète et évaluation

## 1. Vue d’ensemble du projet

**MAFIA: SECRET SOCIETY** est un jeu mobile multijoueur inspiré du Mafia / Loup-garou, conçu pour une publication de niveau production (Google Play Store). Le projet comprend une **app Flutter**, un **backend Node.js + Socket.IO**, un **moteur de jeu** partagé (modèles, rôles, événements), et une **documentation** d’architecture, de networking et d’UI.

---

## 2. Documentation (5 documents)

| Document | Contenu |
|----------|---------|
| **01_ARCHITECTURE_GLOBALE** | Schéma client/serveur, Clean Architecture + Feature Modular, flux auth/local/online/voice, sécurité et anti-cheat, stack technique. |
| **02_STRUCTURE_DOSSIERS** | Arborescence complète : `flutter_app` (core, features, game_engine, networking, assets), `backend_server`, `game_engine/contracts`. |
| **03_GAME_ENGINE_DESIGN** | Machine à états (lobby → countdown → night → day → vote → elimination → game over), 12 rôles (classiques + avancés), ordre de résolution nuit, conditions de victoire, mécaniques (carte, missions, tromperie, événements env.), contrat d’événements. |
| **04_NETWORKING_DESIGN** | Auth (token Socket/REST), protocole Socket.IO (events et payloads), REST (auth, matchmaking, rooms, leaderboard), mode local (LAN/Nearby), reconnexion, anti-cheat réseau. |
| **05_UI_WIREFRAMES** | Flux de navigation (splash → onboarding → login → home → modes → lobby → jeu → game over), wireframes par écran (14 écrans), thème sombre et premium. |

La doc est cohérente avec le code et sert de référence pour toute l’équipe.

---

## 3. Frontend Flutter — détail

### 3.1 Stack et structure

- **SDK** : Flutter stable, Dart 3.
- **State** : Riverpod (flutter_riverpod).
- **Navigation** : go_router (routes nommées, query params pour lobby/elimination/game over).
- **Thème** : `AppTheme.dark` (Space Grotesk, fonds très sombres, ambre/doré, cartes avec bordure légère).
- **Structure** : `lib/core` (constants, theme, router), `lib/features/*` (auth, onboarding, home, lobby, game, profile, shop, local_discovery), `lib/game_engine`, `lib/shared/widgets`, `lib/networking` (prévu, pas encore branché).

### 3.2 Écrans implémentés

| Écran | Rôle |
|-------|------|
| **Splash** | Logo « MAFIA / SECRET SOCIETY », particules, barre de chargement, redirection vers onboarding après 2,2 s. |
| **Onboarding** | 3 pages (concept village, nuit/jour, modes), indicateur de page, CTA « Jouer » → login. |
| **Login** | Boutons Google / Email / « Plus tard » ; pour l’instant navigation vers Home sans auth réelle. |
| **Home** | Header (avatar, niveau/XP), 3 cartes (Local, En ligne, Party), barre bas (Profil, Paramètres, Boutique). |
| **Découverte locale** | Liste d’hôtes (mock), bouton « Créer une partie », recherche simulée. |
| **Lobby** | Code d’invitation (si room), liste joueurs, « Lancer la partie » (hôte) / « Prêt » / « Quitter ». |
| **Countdown** | 3–2–1 animé, puis redirection vers Nuit. |
| **Nuit** | Phase nuit, timer, panel rôle (nom + description depuis RoleRegistry), liste cibles, validation. |
| **Jour** | Liste des vivants, zone push-to-talk (UI), « Passer au vote ». |
| **Vote** | Liste joueurs + abstention, timer, confirmation → Élimination. |
| **Élimination** | Portrait, révélation du rôle (flip), « Continuer » → Game Over. |
| **Game Over** | Camp gagnant (Village / Mafia / Joker), révélation des rôles (via RoleRegistry), XP mock, Rejouer / Retour menu. |
| **Profil** | Avatar, niveau/XP, barre de progression, Stats / Amis / Succès / Historique, Paramètres. |
| **Boutique** | Skins, avatars, Battle Pass (placeholders). |

### 3.3 Widgets partagés

- **GlowBackground** : fond dégradé + particules animées + lueur centrale (ambre).
- **GlowCard** : carte avec bordure ambre et léger glow au tap.

### 3.4 Intégration game engine

- **NightScreen** et **GameOverScreen** utilisent `RoleRegistry` et `Camp` pour afficher les noms de rôles et le camp gagnant.
- Aucune connexion Socket.IO ni réduction d’état côté client pour l’instant : les écrans de jeu sont navigables manuellement (démo).

---

## 4. Game engine (Flutter) — détail

### 4.1 Modèles

- **Camp** : village, mafia, neutral ; `fromId` (dont "joker"), `winnerId` pour l’UI.
- **GamePhase** : lobby, countdown, night, environmentEvent, dayDiscussion, vote, elimination, gameOver ; `fromId` (snake_case).
- **Role** : id, name, camp, abilityType, activationPhase, nightOrderPriority, maxUsage, description.
- **Player** : id, name, roleId, isAlive, isHost.
- **GameState** : phase, players, phaseEndTime, nightNumber, dayNumber, eliminatedPlayerIds, votes, winnerCamp, rolesRevealed, summary ; helpers alivePlayers, deadPlayers, playerById.

### 4.2 Événements (sealed)

- PhaseChanged, RoleAssigned, NightAction, VoteSubmitted, Elimination, GameOver, Environment, PlayerJoined, PlayerLeft.
- Plusieurs ont un `fromJson` pour le flux serveur.

### 4.3 Registre des rôles

- 12 rôles (mafia, detective, doctor, citizen, spy, hacker, illusionist, politician, guardian, sniper, joker, time_manipulator).
- Ordre de résolution nuit : illusionist → mafia → guardian → doctor → detective → spy → hacker → sniper → time_manipulator.

### 4.4 Réducteur et victoire

- **reduceGameState(state, event)** : retourne un nouveau `GameState` selon le type d’événement (logique pure, immuable).
- **checkVictory(state)** : retourne Camp? (village, mafia, neutral pour Joker), priorité Joker > Mafia > Village.
- **isGameOver(state)** : phase terminale ou victoire déjà déterminée.

Le moteur est prêt à être alimenté par les événements Socket du backend.

---

## 5. Backend Node.js — détail

### 5.1 Structure

- **config** : port, CORS, durées des phases (countdown, night, day, vote, elimination).
- **game** : GameRoom (état, rôles, phases, votes, night actions, résolution, victoire), roles.js (définitions + ordre nuit), RoomManager (create/get/delete en mémoire).
- **socket** : handlers (connection, create_room, join_room, start_game, night_action, vote, disconnect).
- **rest/routes** : auth (verify), matchmaking (create, find, rooms/:id), profile (GET/PATCH).

### 5.2 Flux de partie (serveur)

1. **create_room** ou **join_room** → room_joined, player_joined.
2. **start_game** (hôte) → assignation des rôles, role_assigned à chaque socket, phase_changed countdown.
3. Timers : countdown → night → resolveNight → day_discussion → vote → resolveVote → elimination (émission elimination + vote_result).
4. checkVictory : si oui → game_over puis deleteRoom ; sinon → nouvelle nuit (boucle).
5. **night_action** et **vote** validés côté serveur, action_result renvoyé.

### 5.3 Rôles et résolution nuit

- Répartition par défaut : 1 mafia, 1 detective, 1 doctor, reste citoyens (getDefaultRoleSet).
- resolveNight : mafia kill, doctor heal, guardian protect, sniper (one-shot), puis éliminations appliquées.

### 5.4 REST

- Auth verify (mock), matchmaking create/find, rooms/:id, profile GET/PATCH (mock en mémoire).

---

## 6. Ce qui est fait vs non fait

| Fait | Non fait (prévu doc / backlog) |
|------|----------------------------------|
| Architecture et 5 docs | Firebase/Supabase (auth + DB réelle) |
| Structure dossiers complète | Client Socket.IO dans Flutter |
| Thème sombre, router, Riverpod | Voice (WebRTC / Agora) |
| 14 écrans + flux navigation | Local discovery (Nearby / mDNS) |
| Game engine (modèles, events, reducer, victoire, RoleRegistry) | Persistance parties, leaderboard, achievements |
| Backend (rooms, phases, rôles, Socket + REST) | Anti-cheat avancé, rate limiting |
| Contrats events (JSON) | Sons, musiques, Lottie |
| README + commandes | Battle pass, économie, skins réels |

---

## 7. Évaluation (rating)

### Critères et notation (sur 10)

| Critère | Note | Commentaire |
|---------|------|-------------|
| **Architecture & documentation** | 9/10 | Doc claire, schémas, flux et contrats alignés avec le code. Manque un peu de détails sur la persistance et le déploiement. |
| **Structure du code** | 8/10 | Clean Architecture et feature modules bien amorcés côté Flutter ; backend clair (game, socket, rest). Pas encore de couche data/repositories Flutter. |
| **Frontend (UI/UX)** | 7,5/10 | Thème premium, écrans complets, widgets réutilisables, bon flow. Manque : vraies assets (sons, images), animations avancées, connexion temps réel. |
| **Game engine** | 9/10 | Modèles solides, événements typés, réducteur pur, victoire et rôles cohérents avec le design. Aligné avec le backend. |
| **Backend** | 8/10 | Parties jouables de bout en bout (lobby → game over), validation des actions, timers et phases. In-memory uniquement ; pas d’auth réelle ni de DB. |
| **Complétude fonctionnelle** | 6,5/10 | Boucle de jeu complète côté serveur ; client démo sans Socket. Auth, voice, local, persistance, économie à faire. |
| **Prêt production (store)** | 5/10 | Bonne base pour une démo / prototype. Pour le store : auth réelle, politique de confidentialité, assets, tests, monitoring, déploiement. |

### Note globale

**7,2 / 10** — Projet très solide comme **base d’un jeu commercial** : architecture documentée, moteur de jeu et backend cohérents, UI soignée et extensible. Pour viser une publication type Google Play, il reste à brancher le client sur le backend (Socket), ajouter auth et persistance, puis renforcer le contenu (sons, visuels, onboarding) et la robustesse (tests, erreurs, reconnexion).

---

## 8. Synthèse en une phrase

**MAFIA: SECRET SOCIETY** est une base de jeu mobile Mafia/Loup-garou bien architecturée (Flutter + Node.js + moteur de jeu documenté), avec un flux de partie complet côté serveur et une UI démo complète côté client ; la connexion temps réel, l’auth réelle et le contenu final restent à finaliser pour un lancement store.
