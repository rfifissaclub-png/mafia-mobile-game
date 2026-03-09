# MAFIA: SECRET SOCIETY — Structure des dossiers

## Arborescence complète

```
mafia-full-version-pro/
├── docs/                          # Documentation projet
│   ├── 01_ARCHITECTURE_GLOBALE.md
│   ├── 02_STRUCTURE_DOSSIERS.md   # ce fichier
│   ├── 03_GAME_ENGINE_DESIGN.md
│   ├── 04_NETWORKING_DESIGN.md
│   └── 05_UI_WIREFRAMES.md
│
├── flutter_app/                   # Application Flutter (client)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart
│   │   ├── core/                  # Partagé entre features
│   │   │   ├── constants/
│   │   │   ├── theme/
│   │   │   ├── utils/
│   │   │   ├── router/
│   │   │   └── di/                # Injection de dépendances
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   │   ├── domain/
│   │   │   │   ├── data/
│   │   │   │   └── presentation/
│   │   │   ├── onboarding/
│   │   │   ├── lobby/
│   │   │   ├── game/
│   │   │   │   ├── domain/        # Entités jeu, rôles, phases
│   │   │   │   ├── data/
│   │   │   │   └── presentation/
│   │   │   ├── profile/
│   │   │   ├── friends/
│   │   │   ├── voice/
│   │   │   ├── local_discovery/
│   │   │   └── shop/
│   │   ├── game_engine/           # Moteur de jeu (logique pure)
│   │   │   ├── src/
│   │   │   │   ├── roles/
│   │   │   │   ├── phases/
│   │   │   │   ├── events/
│   │   │   │   ├── map/
│   │   │   │   └── validation/
│   │   │   └── game_engine.dart
│   │   ├── networking/            # Couche réseau
│   │   │   ├── socket_client.dart
│   │   │   ├── events/
│   │   │   └── models/
│   │   └── shared/                # Widgets, models partagés
│   │       ├── widgets/
│   │       └── models/
│   ├── assets/
│   │   ├── images/
│   │   ├── sounds/
│   │   │   ├── ambience/
│   │   │   ├── music/
│   │   │   ├── sfx/
│   │   │   └── voice/
│   │   ├── animations/            # Lottie / Rive
│   │   └── fonts/
│   ├── test/
│   └── pubspec.yaml
│
├── backend_server/                # Serveur Node.js
│   ├── src/
│   │   ├── index.js
│   │   ├── config/
│   │   ├── socket/
│   │   │   ├── index.js
│   │   │   ├── handlers/
│   │   │   ├── middleware/
│   │   │   └── rooms/
│   │   ├── rest/
│   │   │   ├── routes/
│   │   │   └── middleware/
│   │   ├── game/
│   │   │   ├── GameRoom.js
│   │   │   ├── GameState.js
│   │   │   ├── roles/
│   │   │   └── phases/
│   │   ├── services/
│   │   │   ├── auth.js
│   │   │   ├── matchmaking.js
│   │   │   └── leaderboard.js
│   │   ├── antiCheat/
│   │   └── db/                    # Adaptateurs Firestore/Supabase
│   ├── package.json
│   └── .env.example
│
├── game_engine/                   # Spécifications / contrats partagés
│   ├── docs/                      # Règles, rôles, événements
│   ├── contracts/                 # Types/events partagés client-serveur
│   │   ├── events.json
│   │   └── roles.schema.json
│   └── README.md
│
└── README.md                      # Point d'entrée projet + commandes
```

## Rôle des dossiers clés

| Dossier | Rôle |
|--------|------|
| `flutter_app/lib/core` | Constantes, thème, router, DI, code transverse |
| `flutter_app/lib/features/*` | Une feature = domain + data + presentation |
| `flutter_app/lib/game_engine` | Logique métier jeu (rôles, phases, validation) réutilisable |
| `flutter_app/lib/networking` | Client Socket.IO, parsing events, reconnexion |
| `flutter_app/assets` | Images, sons, animations (Lottie/Rive) |
| `backend_server/src/socket` | Socket.IO, handlers, gestion des rooms |
| `backend_server/src/game` | Machine à états partie, rôles, anti-cheat |
| `game_engine/contracts` | Schémas d’events et rôles (source de vérité client/serveur) |

Cette structure respecte Clean Architecture et Feature Modular Architecture.
