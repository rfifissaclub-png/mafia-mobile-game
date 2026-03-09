# Advanced Gameplay Systems — Architecture

This document describes the architecture for six new systems: Secret Missions, Dynamic Night Events, Cinematic Eliminations, Secret Mafia Chat, Role Evolution, and Ranked/ELO.

---

## 1. Secret Missions System

### 1.1 Model

- **Mission**: `id`, `type`, `title`, `description`, `targetValue?` (e.g. 3 nights), `targetPlayerId?` (e.g. protect X), `completed`, `rewardXp?`.
- **Types**: `survive_nights`, `convince_vote`, `protect_player`, `get_voted_out` (joker-style), `investigate_mafia`, etc.

### 1.2 Authority

- **Backend** holds the mission registry and assigns one mission per player at game start (after roles). Assignment is deterministic (seed + playerId) so no cheating.
- **Completion** is detected only on the server: at end of each night (survive_nights), after vote (convince_vote, get_voted_out), or when target survives (protect_player). Server emits `mission_completed` to the player.

### 1.3 Flow

1. `startGame()` → assign roles → assign missions (from pool, no duplicate types if possible).
2. Emit `mission_assigned` to each socket (private) with `{ missionId, type, title, description, targetValue?, targetPlayerId? }`.
3. During game, server evaluates conditions (e.g. night number, vote result, eliminations).
4. On completion → emit `mission_completed` → optional XP reward (stored in DB).

### 1.4 Flutter

- **Mission model** in `game_engine` or `features/game`: Mission(id, type, title, description, targetValue, targetPlayerId, completed).
- **Mission card** widget: compact card showing title + description (no spoilers); on completion, show checkmark and reward.
- Listen to `mission_assigned` and `mission_completed` from socket; store in game state or Riverpod.

---

## 2. Dynamic Night Events

### 2.1 Registry

- **NightEvent**: `id`, `name`, `description`, `effect` (blackout | double_vote | silence | chaos | none), `probability` (0–1), `duration?` (nights or phases).
- **Effects**:  
  - **blackout**: vote phase hides vote counts from clients (server still resolves normally).  
  - **double_vote**: next vote phase counts one random villager’s vote twice.  
  - **silence**: one random alive player cannot send chat (or is muted in UI).  
  - **chaos**: two eliminations (mafia picks two, or vote eliminates two).

### 2.2 Authority

- At **start of night**, server rolls a random event (by probability). If triggered, store `currentNightEvent` and apply effect during that night / next day.
- Emit `night_event` to room: `{ eventId, name, description, effect, duration?, silencedPlayerId? }`.
- Resolution (vote, kill) uses event rules; client only displays and animates.

### 2.3 Flutter

- **Event model** and **event registry** (names/descriptions for UI).
- **Event banner** or overlay at night/discussion: icon + title + short description, optional animation (e.g. lightning for blackout).
- Listen `night_event` and show banner; optionally animate transition.

---

## 3. Cinematic Eliminations

### 3.1 Responsibility

- **Backend**: sends `elimination` (targetId, roleRevealed, reason) as today. No change.
- **Flutter**: full cinematic sequence on elimination screen.

### 3.2 Flutter

- **Sequence**: (1) darken screen, (2) show target portrait with glow, (3) flip/reveal role card with animation, (4) play sound (asset or placeholder), (5) “Continue” with glowing button.
- Use `AnimationController` for flip and glow; optional Lottie for drama. Sound via `audioplayers` or similar.

---

## 4. Secret Mafia Chat

### 4.1 Authority

- **Backend**: only players with `roleId` in mafia camp join a **secondary room** `roomId:mafia`. All mafia messages go through the server: socket emits `mafia_chat` with `{ message }`; server broadcasts to others in `roomId:mafia` only. No client-side encryption required for MVP (server is trusted); optional E2E later.
- **Message format**: `{ playerId, displayName, message, timestamp }`. Server can sanitize (length, rate limit).

### 4.2 Flutter

- **Chat panel** visible only when `phase === night` and local player’s role is mafia (or illusionist in mafia camp). List of messages + input field.
- Emit `mafia_chat` on send; listen `mafia_chat` to append to list. Use same socket connection; no second channel.

---

## 5. Role Evolution System

### 5.1 Model

- **Evolution**: `baseRoleId` → `evolvedRoleId` when **condition** is met (e.g. detective: “2 successful investigations”).
- **Backend**: track per-role stats (e.g. `detectiveInvestigationCount`, `detectiveSuccessCount`). After night resolution, check conditions; if met, set `player.roleId = evolvedRoleId`, emit `role_evolved` to that player (and optionally to room with “X has evolved!”).

### 5.2 Abilities

- **Master Detective**: investigate two players per night, or see “mafia or not” with higher accuracy. Implement as new role id and new night action handling.

### 5.3 Flutter

- **Role evolution event**: listen `role_evolved` (newRoleId, title). Show overlay animation (e.g. card upgrade, glow) and update local role for UI/abilities.

---

## 6. Ranked System (ELO)

### 6.1 Algorithm

- **ELO**: on game end, compute expected score for each player (based on team ELO vs opposing team), then update rating: `newRating = oldRating + K * (actualScore - expectedScore)`. Actual: 1 for win, 0 for loss; teams are village vs mafia (joker as neutral: no ELO change or half).
- **K-factor**: e.g. 32 for new players, 24 for established. Store `rating` and optionally `gamesPlayed` in `profiles` or `rankings` table.

### 6.2 Backend

- After `saveMatch`, call `updateElo(matchId, participants, winnerCamp)`: load current ratings, compute expected/actual, update each participant’s rating in DB.
- **Leaderboard**: order by `rating DESC`; **match history**: list matches for user with result and rating delta.

### 6.3 Flutter

- **Leaderboard screen**: list of players with rank, name, rating. Fetch from REST.
- **Match history**: list of past games (date, result, role, rating change). Fetch from REST.
- **Profile**: show current ELO/rating.

---

## 7. Folder / File Summary

| System            | Backend files                          | Flutter files                                                                 |
|-------------------|----------------------------------------|-------------------------------------------------------------------------------|
| Missions          | game/missions.js, GameRoom             | secret_mission.dart, mission_card.dart                                         |
| Night events      | game/night_events.js, rollNightEventSeed | night_event.dart, night_event_banner.dart                                    |
| Cinematic elim    | (unchanged)                             | elimination_screen.dart (glow, flip, glowing button)                          |
| Mafia chat        | socket roomId:mafia, mafia_chat         | sendMafiaChat, mafia_chat_panel.dart                                           |
| Role evolution    | roles.js evolvesTo, detectiveSuccessCount, role_evolved | role_registry master_detective, role_evolution_overlay.dart              |
| Ranked / ELO      | db updateEloForMatch, GET /leaderboard | leaderboard_screen.dart                                                        |

All game logic runs on the server; Flutter only displays and sends intents.
