# Idées créatives — MAFIA: SECRET SOCIETY

Idées pour faire de ce jeu **le meilleur** dans sa catégorie : ambiance, profondeur, rétention et différenciation.

---

## 1. Ambiance et immersion

### 1.1 Thème « Société secrète » assumé
- **Rituel d’entrée** : au premier lancement ou en rejoignant une partie, courte séquence (voix off + fond sombre) : *« Bienvenue dans la Société. Ton rôle te sera révélé. Fais confiance à personne. »*
- **Écrans de phase** : au lieu de « Nuit » / « Jour » brut, libellés immersifs : *« Le Conseil s’assemble »* (nuit), *« L’aube du jugement »* (jour), *« Le vote des pairs »* (vote), *« L’exclusion »* (élimination).
- **Palette et sons** : conserver l’ambre / noir ; ajouter des **bruits d’ambiance** (vent, horloge, chuchotements) en fond selon la phase (option désactivable).

### 1.2 Révélations dramatiques
- **Élimination** : courte animation (fondu noir, respiration, puis révélation du rôle) avant l’écran d’élimination.
- **Game over** : écran de fin avec **voix du narrateur** différente selon le camp gagnant (déjà en place), + phrase courte thématique : *« La Société a parlé »* (village), *« L’ombre a gagné »* (mafia), *« Le chaos triomphe »* (joker).
- **Compte à rebours** : heartbeat ou tic-tac qui s’accélère dans les 5 dernières secondes du vote / de la nuit.

---

## 2. Gameplay et rôles

### 2.1 Événements aléatoires (phase `environmentEvent`)
- Vous avez déjà une phase **environmentEvent** dans le moteur : l’utiliser pour des **événements uniques** une fois par partie :
  - **Nuit blanche** : personne ne peut être éliminé cette nuit (mafia ou docteur annulé).
  - **Double vote** : le prochain vote compte double pour tout le monde.
  - **Révélation partielle** : le narrateur annonce *« Un membre du village a été protégé »* (sans dire qui).
  - **Silence** : pas de vocal pendant la prochaine phase jour (oblige le jeu sur le chat texte / les votes).
- Ces événements créent des **moments mémorables** et des discussions (*« C’était quoi cette nuit blanche ? »*).

### 2.2 Rôles évolutifs (déjà amorcé avec Maître Détective)
- **Évolution en cours de partie** : après X nuits ou une mission secrète réussie, un rôle « évolue » (ex. Détective → Maître Détective avec 2 enquêtes, Docteur → Chirurgien avec immunité 1 nuit).
- **Choix de capacité** : au début de la partie, certains rôles tirent une **variante** (ex. Docteur « préventif » vs « réactif »), affichée uniquement à soi.

### 2.3 Missions secrètes (déjà en place côté client)
- **Variété** : missions « éliminer un rôle précis », « survivre 3 nuits sans voter », « faire élire le Joker », « être protégé par le Docteur », etc.
- **Récompenses** : XP + **badge** ou **titre** affiché en lobby / profil (*« Manipulateur »*, *« Survivant »*, *« Justicier »*).
- **Impact psychologique** : une mission *« Faire confiance au joueur X »* peut pousser à des alliances ou du bluff.

### 2.4 Alliances et trahisons
- **Pactes temporaires** : en phase jour, possibilité d’envoyer une « demande d’alliance » à un joueur (il accepte ou refuse en secret). Affichage discret (*« Un joueur vous fait confiance »*) sans révéler qui.
- **Journal de bord** : liste privée « Ce que j’ai observé » (votes, qui a parlé de qui, résultats d’enquête si Détective) pour aider à la déduction sans tout garder en tête.

---

## 3. Social et tension

### 3.1 Indices non verbaux (si vocal activé)
- **Indicateur « en train de parler »** : voir qui prend la parole (sans obligation d’écouter), pour repérer qui mène le débat ou qui se tait.
- **Option « ton »** : en phase jour, choix rapide *Sérieux / Sarcastique / Paniqué* (affiché à côté du pseudo) pour donner du contexte sans révéler son rôle.

### 3.2 Réputation et comportement
- **Comportement en vote** : le serveur peut enregistrer (anonymement) « a souvent voté avec X », « a changé d’avis au dernier moment ». En fin de partie, révélation optionnelle *« Profil de vote »* pour débriefer.
- **Émojis / réactions** : pendant le vote ou l’élimination, réactions limitées (*😶 🤐 👍*) pour exprimer sans parler.

### 3.3 Spectateur après élimination
- **Mode spectateur** : une fois éliminé, pouvoir **regarder la suite** (sans voir les rôles ni les actions nuit) : uniquement phases jour + vote + éliminations. Garde l’engagement et évite le « je quitte la partie ».

---

## 4. Progression et rétention

### 4.1 Profil et métriques
- **Stats détaillées** : % de victoires par camp, par rôle, « nuit la plus longue survivante », « nombre de fois éliminé en premier ».
- **Achievements** : *« Premier sang »*, *« Joker gagnant »*, *« 10 parties en Docteur sans mort »*, *« Faire gagner le village en tant que Citoyen seul »*.
- **Saison / classement** : périodes (ex. 1 mois) avec classement ELO ou ladder ; récompenses en fin de saison (skins, titres).

### 4.2 Boutique (à brancher)
- **Skins de rôle** : apparence du pion ou de l’avatar selon le rôle (déblocable par XP ou boutique).
- **Voix du narrateur** : packs de voix alternatives (voix grave, voix femme, voix « mystère ») en achat ou récompense.
- **Thèmes** : variantes de couleurs (ambre actuel, bleu froid, rouge sang) pour personnaliser l’ambiance.

### 4.3 Tutoriel progressif
- **Première partie** : mode « Partie guidée » avec bulles (*« C’est la nuit : en tant que Détective, choisissez une cible à enquêter »*).
- **Déblocage des rôles** : commencer avec Village / Mafia / Détective / Docteur ; débloquer Espion, Hacker, Joker, etc. après X parties ou après « Comment jouer » lu.

---

## 5. Différenciation technique et UX

### 5.1 Accessibilité
- **Sous-titres** : toutes les voix du narrateur en texte à l’écran (déjà i18n FR/EN/AR).
- **Contraste** : option « contraste élevé » pour les couleurs de camp (vert / rouge au lieu de nuances d’ambre).
- **Temps de vote / nuit** : réglable par l’hôte (30 s / 60 s / 90 s) pour adapter au rythme du groupe.

### 5.2 Parties rapides vs profondes
- **Mode « Express »** : 5 joueurs, rôles classiques uniquement, temps courts (30 s nuit, 45 s jour).
- **Mode « Société »** : 8–12 joueurs, tous les rôles, événements, missions secrètes, temps longs.

### 5.3 Replay et partage
- **Résumé de partie** : en fin de game, génération d’un **résumé texte** (*« Nuit 1 : X éliminé. Jour 2 : Y éliminé par vote… »*) partageable (lien ou image).
- **Highlight** : option « moment clé » (ex. tour où le Joker a été éliminé) pour revoir la séquence.

---

## 6. Priorisation suggérée

| Priorité | Idée | Effort | Impact | Statut |
|----------|------|--------|--------|--------|
| Haute | Libellés immersifs (Nuit / Jour / Vote / Élimination) | Faible | Fort | ✅ Fait |
| Haute | Événements aléatoires (environmentEvent) | Moyen | Fort | ✅ Fait |
| Haute | Spectateur après élimination | Moyen | Fort | ✅ Fait |
| Moyenne | Missions secrètes variées + badges | Moyen | Fort | À faire |
| Moyenne | Achievements + stats détaillées | Moyen | Rétention | ✅ Fait |
| Moyenne | Tutoriel guidé première partie | Moyen | Onboarding | ✅ Fait |
| Basse | Rituel d’entrée / voix thématiques | Faible | Ambiance | À faire |
| Basse | Boutique (skins, voix, thèmes) | Élevé | Monétisation | À faire |

---

*Document vivant : à mettre à jour au fil des implémentations.*
