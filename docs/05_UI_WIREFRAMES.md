# MAFIA: SECRET SOCIETY — UI Wireframes & Flux écrans

## 1. Flux principal (navigation)

```
SPLASH
   │
   ▼
ONBOARDING (première ouverture) ──► CHOIX CONNEXION
   │                                      │
   │                              [Google] [Email]
   │                                      │
   ▼                                      ▼
HOME (menu principal) ◄──────────────────┘
   │
   ├── MODE LOCAL ──► Découverte ──► Liste hôtes ──► LOBBY LOCAL
   │                                        │
   ├── MODE EN LIGNE ──► [Matchmaking] [Salles] [Amis] ──► LOBBY ONLINE
   │                                        │
   ├── MODE PARTY ──► Créer / Rejoindre ──► LOBBY PARTY
   │                                        │
   ├── PROFIL ──► Profil, Amis, Achievements, Stats, Paramètres
   │
   └── BOUTIQUE (skins, battle pass)
            │
            ▼
   LOBBY (tout mode) ──► COUNTDOWN ──► JEU (phases)
            │                                │
            │                                ▼
            │                         GAME OVER ──► Résumé, XP, Retour HOME
            │
            └── [Quitter] ──► HOME
```

---

## 2. Wireframes par écran

### 2.1 Splash

- Logo « MAFIA: SECRET SOCIETY » centré.
- Fond sombre avec particules ou lueur légère.
- Indicateur de chargement (barre ou spinner).
- Transition courte vers Onboarding ou Home.

### 2.2 Onboarding (3–4 écrans)

- **Écran 1** : Présentation du concept (village, rôles secrets).
- **Écran 2** : Nuit vs Jour, votes, élimination.
- **Écran 3** : Modes (Local, Online, Party).
- **Dernier** : CTA « Jouer » → Choix connexion (Google / Email / Plus tard).

### 2.3 Home (menu principal)

- **Haut** : Avatar, pseudo, niveau/XP (barre).
- **Centre** : 3 cartes ou boutons principaux :
  - **Local** (icône appareils proches).
  - **En ligne** (icône globe / matchmaking).
  - **Party** (icône groupe / cinématique).
- **Bas** : Profil, Paramètres, Boutique (icônes).
- Fond : thème sombre, éléments animés (particules, lueur).

### 2.4 Mode local — Découverte

- Titre : « Rejoindre une partie locale ».
- Liste des hôtes trouvés (nom, nombre de joueurs, ping si pertinent).
- Bouton « Créer une partie » (devient hôte).
- Indicateur de recherche (animation).

### 2.5 Lobby (commun aux 3 modes)

- **Haut** : Nom de la room, code d’invitation (si online/party), paramètres (nombre de joueurs, rôles activés).
- **Centre** : Liste des joueurs (avatars, noms, prêt/indicateur).
- **Bas** :  
  - Hôte : « Lancer la partie », « Paramètres », « Exclure ».  
  - Autres : « Prêt », « Quitter ».
- Chat court optionnel (texte).

### 2.6 Countdown

- Écran court (3–2–1) ou cinématique « La nuit tombe… ».
- Transition vers écran Nuit.

### 2.7 Jeu — Nuit

- Fond très sombre, ambiance « nuit ».
- **Carte du village** (optionnelle) : positions des joueurs (avatars), zones cliquables.
- **Panel rôle** : icône du rôle, nom, bouton « Utiliser le pouvoir » (si actif).
- **Sélection de cible** : liste ou map ; validation / annulation.
- Timer de phase visible.
- (Optionnel) Événement environnemental (tempête, blackout) avec message et effet visuel.

### 2.8 Jeu — Jour (discussion)

- Fond « jour » (gris/bleu sombre, pas trop clair).
- Liste des joueurs vivants (avatars, noms).
- Zone **voice** : indicateur push-to-talk, mute, indicateurs « qui parle ».
- Timer de discussion.
- CTA « Passer au vote » (automatique à la fin du timer ou bouton hôte en Party).

### 2.9 Jeu — Vote

- Liste des joueurs vivants avec bouton « Voter » par joueur (ou « Abstention »).
- Confirmation du vote (modal ou snackbar).
- Timer du vote.
- Après fin : écran de résultat (qui est éliminé, révélation du rôle).

### 2.10 Élimination

- **Cinématique** : portrait du joueur, nom, puis révélation du rôle (carte flip, effet).
- Son dramatique.
- Texte court (« X a été éliminé. Il était… »).
- Bouton « Continuer » vers phase suivante ou Game Over.

### 2.11 Game Over

- **Résultat** : camp gagnant (Village / Mafia / Joker).
- **Révélation** : tous les rôles (liste ou cartes).
- **Résumé** : morts, votes clés (optionnel).
- **Récompenses** : XP, achievements débloqués, progression battle pass.
- Boutons : « Rejouer », « Retour au menu », « Partager ».

### 2.12 Profil

- Avatar, pseudo, niveau, XP.
- Onglets ou sections : **Stats** (parties, victoires, rôles les plus joués), **Amis**, **Achievements**, **Historique de parties**.
- Accès **Paramètres** (son, notifications, compte).

### 2.13 Boutique

- **Skins** (thèmes, cartes de rôle).
- **Avatars**.
- **Animations** (révélation, vote).
- **Battle pass** : progression saisonnière, récompenses.

---

## 3. Thème visuel (rappel)

- **Sombre** : fonds noirs / bleu très foncé, accents dorés ou ambre pour les éléments importants.
- **UI** : bordures légères, lueur (glow) sur boutons et cartes.
- **Typographie** : titres distincts (serif ou display), corps lisible (sans-serif).
- **Animations** : transitions fluides entre écrans ; micro-interactions sur boutons et cartes (hover/press).
- **Particules** : fonds animés discrets (brume, poussière).

---

## 4. Récapitulatif des écrans

| # | Écran        | Rôle principal |
|---|-------------|----------------|
| 1 | Splash      | Chargement, branding |
| 2 | Onboarding  | Tutoriel première utilisation |
| 3 | Connexion   | Google / Email |
| 4 | Home        | Choix du mode (Local / Online / Party) |
| 5 | Découverte  | Liste des hôtes (local) |
| 6 | Lobby       | Attente joueurs, paramètres, lancer |
| 7 | Countdown   | Transition vers le jeu |
| 8 | Nuit        | Pouvoirs, carte, sélection cible |
| 9 | Jour        | Discussion, voice |
|10 | Vote        | Sélection du joueur à éliminer |
|11 | Élimination | Révélation cinématique |
|12 | Game Over   | Résultat, récompenses, révélation totale |
|13 | Profil      | Stats, amis, achievements |
|14 | Boutique    | Cosmétiques, battle pass |

Ce document sert de base pour le maquettage détaillé et l’implémentation des écrans Flutter.
