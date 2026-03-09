# MAFIA: SECRET SOCIETY — Game Engine Design

## 1. Machine à états globale

```
LOBBY → COUNTDOWN → NIGHT → (optional: ENVIRONMENT_EVENT) → DAY_DISCUSSION → VOTE → ELIMINATION → (loop NIGHT or end)
                                                                                    ↓
                                                                              GAME_OVER (reveal)
```

- **LOBBY** : attente joueurs, paramètres (rôles activés, map, événements).
- **COUNTDOWN** : court délai avant la première nuit (cinématique optionnelle).
- **NIGHT** : ordre d’activation des rôles (Mafia → Doctor → Detective → …). Chaque rôle a une fenêtre pour utiliser son pouvoir.
- **ENVIRONMENT_EVENT** : optionnel (tempête, blackout, chaos) — modifie règles ou visibilité.
- **DAY_DISCUSSION** : temps de discussion (timer), voice activée.
- **VOTE** : vote pour éliminer un joueur (ou abstention).
- **ELIMINATION** : révélation, animation, mise à jour des vivants.
- **GAME_OVER** : condition de victoire (Mafia éliminée ou citoyens éliminés), écran de fin + révélation des rôles.

---

## 2. Rôles — Définitions

### 2.1 Classiques

| Rôle       | Camp     | Phase | Action | Détail |
|-----------|----------|-------|--------|--------|
| Mafia     | Mafia    | Nuit  | Tuer   | Choisit une cible ; une seule mort par nuit (accord en interne). |
| Detective | Village  | Nuit  | Enquêter | Choisit un joueur ; reçoit « Mafia » / « Pas Mafia » (ou Innocent/Guilty). |
| Doctor    | Village  | Nuit  | Soigner | Choisit un joueur ; s’il est ciblé par la Mafia cette nuit, il ne meurt pas. |
| Citizen   | Village  | —     | —      | Vote uniquement le jour. |

### 2.2 Avancés

| Rôle            | Camp     | Phase | Action | Détail |
|-----------------|----------|-------|--------|--------|
| Spy             | Village  | Nuit  | Espionner | Voit les joueurs que la Mafia a discutés/ciblés (sans révéler la cible finale). |
| Hacker          | Village  | Nuit  | Pirater | Choisit un joueur ; voit son rôle (ou « bloqué » si Illusionist actif). |
| Illusionist     | Mafia    | Nuit  | Illusion | Choisit un joueur ; pour cette nuit, les enquêtes le voient comme Mafia. |
| Politician      | Village  | Jour  | Convaincre | Pouvoir passif : son vote compte double (ou bonus au décompte). |
| Guardian        | Village  | Nuit  | Protéger | Protège une cible (autre que lui) ; immunité à l’élimination cette nuit. |
| Sniper          | Village  | Nuit  | Tir     | Une fois dans la partie : tue un joueur (révélé ou non selon variante). |
| Joker           | Neutre   | —     | Gagner autrement | Objectif : se faire éliminer par le vote ; s’il est lynché, il gagne. |
| Time Manipulator| Village  | Nuit  | Replay  | Une fois : revoir la dernière action d’un joueur (résumé texte ou log). |

Chaque rôle a : **id**, **camp**, **phase d’activation**, **cooldown/usage limit** (si besoin), **priorité** dans l’ordre de résolution de la nuit.

---

## 3. Ordre de résolution (nuit)

Exemple (à ajuster selon équilibrage) :

1. Illusionist (modifie les résultats suivants)
2. Mafia (choix de la cible)
3. Guardian (protection)
4. Doctor (soin)
5. Detective (enquête)
6. Spy (espionnage)
7. Hacker (piratage)
8. Sniper (tir si utilisé)
9. Time Manipulator (replay si utilisé)

Les effets sont appliqués dans cet ordre ; le serveur calcule les morts et les résultats d’enquête après toutes les actions.

---

## 4. Conditions de victoire

- **Village** : tous les Mafia (et rôles Mafia) sont morts.
- **Mafia** : nombre de Mafia ≥ nombre de Village (ou tous les Village morts).
- **Joker** : éliminé par vote de jour.

En cas de condition multiple (ex. Joker lynché et dernier Mafia mort la même nuit), définir une priorité (ex. Joker > Mafia > Village).

---

## 5. Mécaniques innovantes (résumé)

- **Carte dynamique** : positions des joueurs sur une map pendant la nuit (optionnel : visibilité réduite selon rôle/événement).
- **Missions secrètes** : objectifs personnels (ex. « Protéger X », « Ne pas voter Y ») pour XP ou bonus cosmétiques.
- **Alliances cachées** : pas de canal dédié ; les joueurs peuvent s’échanger des « pactes » via UI (validés serveur) pour bonus si les deux survivent.
- **Système de tromperie** : certains rôles peuvent « simuler » une action (ex. faux rapport Detective) avec limite d’usage.
- **Événements environnementaux** :  
  - Tempête : ordre des rôles mélangé.  
  - Blackout : enquêtes retournent « Inconnu ».  
  - Chaos : deux cibles peuvent être choisies par la Mafia (variante).
- **Pouvoirs sur la map** : cases « bloquées », « révélées », « piège » selon rôles ou événements.

---

## 6. Contrat d’événements (cœur du moteur)

Les événements échangés entre client et serveur doivent être typés. Exemples (à implémenter en JSON/TypeScript/Dart) :

- `role_assigned` : `{ playerId, roleId, encryptedPayload? }`
- `phase_changed` : `{ phase, endTime, extra? }`
- `night_action` : `{ sourceId, targetId?, actionType, payload? }`
- `vote_submitted` : `{ playerId, targetId? }`
- `elimination` : `{ targetId, reason, roleRevealed }`
- `game_over` : `{ winnerCamp, summary, stats }`
- `environment_event` : `{ eventId, duration, effects? }`

Le **game engine** côté client peut être une réplique en lecture seule : il reçoit ces événements et met à jour un état local (pour animations, UI, sons). L’**autorité** reste côté serveur (backend_server).

---

## 7. Animation & UX par rôle

- Chaque rôle : **icône**, **nom**, **couleur camp**, **son d’activation**, **animation de révélation** (écran dédié ou overlay).
- Actions nuit : **feedback visuel** (cible sélectionnée, validation, erreur).
- Élimination : **séquence cinématique** (portrait, révélation du rôle, son dramatique).

Ce document sert de spécification pour l’implémentation du **game_engine** (Flutter) et de la logique **backend_server**.
