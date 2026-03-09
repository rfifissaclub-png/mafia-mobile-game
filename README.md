# MAFIA: SECRET SOCIETY

Jeu mobile multijoueur de type Mafia/Loup-garou, prêt pour une publication niveau production (Google Play Store).

---

## Documentation (étape par étape)

| # | Document | Contenu |
|---|----------|---------|
| 1 | [Architecture globale](docs/01_ARCHITECTURE_GLOBALE.md) | Vue système, Clean Architecture, flux données, sécurité |
| 2 | [Structure des dossiers](docs/02_STRUCTURE_DOSSIERS.md) | Arborescence complète `flutter_app`, `backend_server`, `game_engine` |
| 3 | [Game engine design](docs/03_GAME_ENGINE_DESIGN.md) | Phases, rôles, conditions de victoire, mécaniques innovantes |
| 4 | [Networking design](docs/04_NETWORKING_DESIGN.md) | Socket.IO (events, payloads), REST, mode local, reconnexion |
| 5 | [UI wireframes](docs/05_UI_WIREFRAMES.md) | Flux écrans, wireframes par écran, thème visuel |
| 6 | [Description et évaluation](docs/06_DESCRIPTION_ET_EVALUATION.md) | Description complète du projet et rating |
| 7 | [Architecture production](docs/07_PRODUCTION_ARCHITECTURE.md) | Reconnexion, autorité serveur, DB, anti-cheat, Socket client, ELO |
| 8 | [Structure dossiers production](docs/08_FOLDER_STRUCTURE_PRODUCTION.md) | Fichiers ajoutés pour la mise à niveau production |
| 9 | [Gameplay avancé](docs/09_ADVANCED_GAMEPLAY_ARCHITECTURE.md) | Missions secrètes, événements de nuit, chat mafia, évolution de rôle, classement ELO |
| 10 | [Plan mise à niveau production](docs/10_PRODUCTION_UPGRADE_PLAN.md) | Auth réelle, discovery, voice, polish, missions/events, night map, narrator, alliances, ranked, tests, déploiement |

---

## Stack technique

- **Frontend** : Flutter (stable), Riverpod ou Bloc
- **Backend** : Node.js, Socket.IO, Express
- **Base de données** : Firebase Firestore ou Supabase
- **Auth** : Google / Email (Firebase Auth ou Supabase)
- **Voice** : WebRTC ou SDK tiers (Agora / Livekit)
- **Local** : Nearby Connections / LAN (mDNS)

---

## Prérequis

- **Flutter** : SDK stable ([flutter.dev](https://flutter.dev))
- **Node.js** : v18+ (LTS recommandé)
- **Compte** : Firebase ou Supabase (auth + Firestore/DB)
- **Android** : pour Nearby Connections / tests device

---

## Structure du repo

```
mafia-full-version-pro/
├── docs/              # Architecture, game engine, networking, UI
├── flutter_app/       # Application Flutter
├── backend_server/    # Serveur Node.js (Socket.IO + Express)
├── game_engine/       # Contrats et specs partagés
└── README.md          # Ce fichier
```

---

## Commandes de setup

### 1. Flutter (client)

```bash
cd flutter_app
flutter pub get
# Copier les config (Firebase/Supabase) selon ton choix
# flutter run
```

### 2. Backend (Node.js)

```bash
cd backend_server
npm install
cp .env.example .env
# Remplir .env (port, Firebase/Supabase, etc.)
# node src/index.js   ou  npm start
```

### 3. Variables d'environnement (backend)

Créer `backend_server/.env` à partir de `.env.example` :

- `PORT` : port du serveur (ex. 3000)
- `NODE_ENV` : development | production
- Firebase : `FIREBASE_PROJECT_ID`, clé compte de service, etc.
- ou Supabase : `SUPABASE_URL`, `SUPABASE_SERVICE_KEY`

---

## Commandes pour lancer

### Lancer le backend

```bash
cd backend_server && npm start
```

### Lancer l’app Flutter

```bash
cd flutter_app && flutter run
```

**Configuration API** : l’app appelle le backend REST (leaderboard, historique, profil). Par défaut `ApiConfig.baseUrl = http://localhost:3000`. Pour un appareil physique, modifier `flutter_app/lib/core/config/api_config.dart` (ex. `http://192.168.1.x:3000`) ou utiliser des variables d’environnement.

### Lancer les tests Flutter

```bash
cd flutter_app && flutter test
```

### Tests backend (Jest)

```bash
cd backend_server && npm test
```

### Déploiement (Docker)

```bash
./scripts/deploy.sh
docker run -p 3000:3000 mafia-backend:latest
./scripts/health.sh http://localhost:3000
```

---

## Prochaines étapes d’implémentation

1. **Bootstrap Flutter** : `main.dart`, app.dart, router, thème, DI (Riverpod).
2. **Bootstrap backend** : `index.js`, Socket.IO, Express, connexion Firebase/Supabase.
3. **Auth** : écrans connexion Google/Email, vérification token côté backend.
4. **Lobby** : création/rejoindre room (REST + Socket), écran Lobby.
5. **Game engine** : implémentation des phases et rôles (côté serveur + client).
6. **Écrans jeu** : Nuit, Jour, Vote, Élimination, Game Over.
7. **Voice** : intégration WebRTC ou SDK.
8. **Local discovery** : Nearby / mDNS, serveur local.
9. **Polish** : sons, animations, anti-cheat, économie (skins, battle pass).

---

*MAFIA: SECRET SOCIETY* — Architecture et design v1. Consulter les documents dans `docs/` pour les détails.
