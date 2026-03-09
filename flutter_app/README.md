# MAFIA: SECRET SOCIETY

Jeu de rôle et déduction (type Mafia) — application Flutter.

## Fait

- **Splash** : écran animé (titre, sous-titre, barre de chargement) + voix dramatique (OGG Kenney).
- **Local** : mDNS + config pro (timeouts, rescan, type de service).
- **Lobby** : connexion + état serveur (joueurs, code, lancer la partie).
- **Jeu** : phases (nuit, jour, vote, élimination, **événement d'environnement**), rôles, vote, élimination pilotés par le serveur.
- **Événements aléatoires** : phase `environment_event` (nuit blanche, double vote, révélation partielle, silence) avec écran dédié.
- **Mode spectateur** : après élimination, le joueur peut suivre la partie (nuit/vote en lecture seule).
- **Tutoriel première partie** : bulles de conseil sur les écrans Nuit, Jour et Vote (dismissible, mémorisé en préférences).
- **i18n** : FR, EN, AR (paramètres + Comment jouer).
- **Comment jouer** : page règles / objectifs / phases / rôles / conseils.
- **Profil** : stats, classement, **Succès (achievements)**, paramètres, déconnexion.
- **Achievements** : liste de succès (première partie, victoires village/mafia/joker, 10 parties, rôles Détective/Docteur, etc.) déblocables selon les stats.
- **Stats détaillées** : parties jouées, victoires totales, taux de victoire, victoires par camp (village, mafia, joker) ; enregistrement automatique en fin de partie.
- **Déconnexion** : auth + redirection login.
- **Voice** : PTT + mute (Agora) en phase jour ; voix narrateur (nuit/jour/vote/élimination/game over) via Kenney pack OGG.
- **Boutique** : écran placeholder (skins, avatars, Battle Pass — à brancher plus tard).

## État actuel (détail)

- **Partie locale** : découverte mDNS, config pro (timeouts, rescan), créer / rejoindre une partie sur le même Wi‑Fi.
- **Lobby** : connexion socket au serveur, liste joueurs réelle, code salle, lancer la partie (min. 2 joueurs).
- **Jeu** : phases nuit / jour / vote / élimination pilotées par le serveur (redirect selon `phase_changed`), envoi des actions (nuit, vote), rôles et joueurs vivants depuis l’état de session.
- **Langues** : FR, EN, AR (paramètres + page « Comment jouer »).
- **Profil** : stats, classement, paramètres, comment jouer, déconnexion.
- **Boutique** : écran placeholder (skins, avatars, Battle Pass — à brancher plus tard).
- **Voice** : Agora (PTT + mute) branché en phase jour.

## À finaliser plus tard : En ligne

- **Page En ligne** (`/online`) : rejoindre par code et créer une partie sont en place et appellent le serveur ; les **salles publiques** et le **matchmaking** restent à développer (API + UI).
- À prévoir : liste des salles ouvertes, filtres, recherche, etc.

## Lancer

```bash
cd flutter_app
flutter pub get
flutter run
```

Backend (partie en ligne avec serveur) : voir `backend_server/` à la racine du projet. Définir `BASE_URL` (ex. `http://localhost:3000`) pour pointer vers le serveur.

## Tests et qualité

```bash
flutter test
flutter analyze
```

Tous les tests et l’analyse statique doivent passer avant une release.

## Config

- **Firebase** : `dart run flutterfire configure` si besoin (sinon auth mock/guest).
- **Agora** : `--dart-define=AGORA_APP_ID=...` pour le voice chat.
- **API** : `--dart-define=BASE_URL=...` pour l’URL du backend.
