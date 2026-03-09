# Game Engine — MAFIA: SECRET SOCIETY

Ce dossier contient les **spécifications et contrats** partagés entre le client Flutter et le serveur Node.js.

## Contenu

- **docs/** : Règles détaillées, ordre de résolution, variantes (référence : `docs/03_GAME_ENGINE_DESIGN.md` à la racine).
- **contracts/** : Schémas d’événements et de rôles (JSON/TypeScript) pour garantir la cohérence client/serveur.

## Rôle

- Le **backend** est l’autorité : il applique les règles et émet les événements.
- Le **client** consomme ces événements et met à jour l’UI (animations, sons, cartes).
- Les **contracts** servent de source de vérité pour les noms d’events et la forme des payloads.

## Voir aussi

- [Game Engine Design](../../docs/03_GAME_ENGINE_DESIGN.md) pour la machine à états, rôles et mécaniques.
