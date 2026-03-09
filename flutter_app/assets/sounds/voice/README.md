# Voix du narrateur

Les voix sont fournies par défaut (pack **Kenney**, CC0) au format **OGG**.  
Sans fichier pour un moment donné, l’app joue un **silence** (fallback) pour ne jamais crasher.

## Fichiers utilisés (OGG — déjà importés)

| Fichier | Moment | Source Kenney |
|---------|--------|----------------|
| `splash_voice.ogg` | Splash au démarrage | "Ready?" (male) |
| `ritual_voice.ogg` | Rituel d'entrée (avant countdown) | optionnel, fallback splash |
| `night_start.ogg` | Début phase nuit | "Round" |
| `day_start.ogg` | Début phase jour | "Go!" |
| `vote_start.ogg` | Début du vote | "Hold!" |
| `elimination.ogg` | Annonce d’élimination | "Target destroyed" |
| `game_over_village.ogg` | Victoire du village | "You win" |
| `game_over_mafia.ogg` | Victoire de la mafia | "You lose" |
| `game_over_joker.ogg` | Victoire du Joker | "It's a tie" |

**Source :** [Voiceover Pack (40+ lines)](https://opengameart.org/content/voiceover-pack-40-lines) — Kenney (kenney.nl), licence CC0.  
Crédit optionnel : "Kenney.nl" ou "www.kenney.nl".

## Remplacer par vos propres voix

Vous pouvez remplacer ces OGG par vos propres fichiers (MP3 ou OGG) en gardant les **mêmes noms** ; le code utilise ces chemins. Pour du MP3, adapter les extensions dans le code (`narrator_service_impl.dart` et `splash_screen.dart`).

## Autres ressources

- [Freesound.org](https://freesound.org) (CC0 / Creative Commons)
- [Zapsplat](https://www.zapsplat.com)
- TTS : enregistrer des phrases puis exporter en MP3/OGG.
