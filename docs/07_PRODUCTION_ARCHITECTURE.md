# MAFIA: SECRET SOCIETY — Production Architecture Upgrade

This document describes the upgrade from the first playable version to a **production-level** architecture: reconnection, server authority, persistent database, anti-cheat, robust Socket client, error handling, and scalability.

---

## 1. Reconnection System

### 1.1 Goals

- Players who disconnect (network drop, app background) can **reconnect** and **restore** the same game state.
- No duplicate players: one `userId` = one slot in the room; reconnecting reuses that slot and updates `socketId`.

### 1.2 Architecture

```
Client disconnects
       │
       ▼
Server: mark player as "disconnected", keep slot in room (grace period e.g. 60s)
       │
       ▼
Client reconnects (same userId in handshake/auth)
       │
       ▼
Server: lookup sessionStore[userId] → roomId
       │
       ├─ Room exists & game not over → re-join socket to room, update player.socketId
       │   → emit game_state_sync { stateVersion, fullState } to this socket only
       │   → emit role_assigned again if phase > lobby (so client has role)
       │
       └─ Room gone or game over → emit room_closed / game_over, no re-join
```

### 1.3 Key Data Structures

- **Session store** (in-memory or Redis): `userId` → `{ roomId, joinedAt }`. Updated on join_room/create_room; cleared on leave or game_over.
- **GameRoom**: `players[].socketId` updated on reconnect; `toSyncState()` returns a serializable snapshot (phase, players, votes, eliminatedIds, rolesRevealed, phaseEndAt, etc.) so the client can rebuild UI.

### 1.4 Client Responsibilities

- On connect: send stable `userId` (and optional `reconnectToken`) in `auth`.
- On receiving `game_state_sync`: replace local game state with `fullState`, then navigate to the correct screen (phase).

---

## 2. Server Authority Model

### 2.1 Principle

**All critical game logic runs only on the server.** The client never decides:

- Who is killed
- Who is eliminated by vote
- What role actions are valid
- When the phase changes

The client only:

- Sends **intent** (e.g. "I vote for player X", "I use my night action on Y").
- Receives **outcomes** (phase_changed, elimination, vote_result, game_over) and updates UI.

### 2.2 What the Server Validates (Every Request)

| Action        | Server checks |
|---------------|----------------|
| night_action  | Phase === night, player is alive, player has that role, role has that action, targetId valid (alive, not self if required), within phase time window |
| vote          | Phase === vote, player is alive, targetId is null or valid player id |
| start_game    | Phase === lobby, requester is host, player count >= minPlayers |

Phase transitions are **always** driven by server timers or server logic (e.g. after resolving votes), never by client messages.

### 2.3 Code Location

- **Backend**: `src/game/GameRoom.js` (startGame, submitNightAction, resolveNight, submitVote, resolveVote, checkVictory) and `src/socket/index.js` (handlers that only forward validated results).
- **Flutter**: Game engine `reduceGameState()` is used to **apply** server-sent events to local state; it does not compute kills or winners.

---

## 3. Persistent Database

### 3.1 Choice: PostgreSQL (e.g. Supabase) or Firebase Firestore

- **PostgreSQL (Supabase)**  
  - Strong fit for: match history, rankings (SQL), statistics (aggregations), relational profiles.  
  - Schema below is written for PostgreSQL; Supabase gives a REST and realtime API on top.

- **Firebase Firestore**  
  - Good for: quick auth + profile + simple match history; less natural for heavy ranking queries.

We describe a **PostgreSQL-compatible schema**; the same concepts map to Firestore collections.

### 3.2 Schema (PostgreSQL)

```sql
-- Profiles (extends auth users)
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE, -- or standalone id
  display_name TEXT NOT NULL,
  avatar_url TEXT,
  level INT NOT NULL DEFAULT 1,
  xp INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Match history (one row per finished game)
CREATE TABLE match_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id TEXT NOT NULL,
  winner_camp TEXT NOT NULL, -- 'village' | 'mafia' | 'joker'
  started_at TIMESTAMPTZ NOT NULL,
  ended_at TIMESTAMPTZ NOT NULL,
  duration_seconds INT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Match participants (one row per player per match)
CREATE TABLE match_participants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  match_id UUID NOT NULL REFERENCES match_history(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES profiles(id),
  role_id TEXT NOT NULL,
  is_winner BOOLEAN NOT NULL,
  survived BOOLEAN NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(match_id, user_id)
);

-- Statistics (can be materialized or computed from match_participants + match_history)
CREATE TABLE statistics (
  user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  games_played INT NOT NULL DEFAULT 0,
  wins INT NOT NULL DEFAULT 0,
  wins_village INT NOT NULL DEFAULT 0,
  wins_mafia INT NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Ranking (e.g. by wins or ELO; refreshed periodically or on match end)
CREATE TABLE rankings (
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  score INT NOT NULL DEFAULT 0, -- or ELO
  rank INT,
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (user_id)
);
```

### 3.3 When to Write

- **On game over**: insert `match_history` + one `match_participants` per player; update `statistics` (and optionally `rankings`) for each participant.
- **Profile**: GET/PATCH from Flutter via REST; backend reads/writes `profiles` (and optionally `statistics`).

### 3.4 Folder / Layer

- **Backend**: `src/db/` — e.g. `supabase.js` or `postgres.js` (pool + helpers), `repositories/` or `services/` for profiles, matchHistory, statistics, ranking. Keep GameRoom free of DB details; a “game over” handler calls `matchHistory.save(room)` then updates stats/ranking.

---

## 4. Anti-Cheat Protections

### 4.1 Principles

- **Never trust the client** for outcomes (kills, eliminations, phase, winner).
- **Validate every action** on the server: phase, role, target, timing.
- **Rate limit** sockets and per-room actions to avoid spam and bots.
- **Idempotency** where useful (e.g. same vote twice = same result).

### 4.2 Concretes

| Protection        | Implementation |
|-------------------|----------------|
| Phase            | Every handler checks `room.phase === expectedPhase` before applying action. |
| Role             | night_action: server looks up `player.roleId` and allows only that role’s actions. |
| Target           | Check targetId is in `room.players`, alive, and (if needed) not self. |
| Time window      | Optional: reject night_action / vote if `Date.now() > room.phaseEndAt + graceMs`. |
| Rate limiting    | Per socket: max N events per minute (e.g. 30). Per room: max night_actions per player per night = 1. |
| Reconnect abuse  | One active socket per userId per room; on new connect with same userId, replace socketId and optionally kick old socket. |

### 4.3 Code Placement

- **Backend**: `src/socket/middleware/validateGameAction.js` (or inside handlers) for phase/role/target checks; `src/socket/middleware/rateLimit.js` (in-memory or Redis counters). Emit `error` with code (e.g. `INVALID_PHASE`, `INVALID_ROLE`) so the client can show a message.

---

## 5. Socket Client Implementation (Flutter)

### 5.1 Requirements

- **Auto-reconnect**: on disconnect, try to reconnect with exponential backoff; stop after N failures or on explicit logout.
- **Event listeners**: expose a single stream (or multiple streams) of server events so the app can feed `reduceGameState()` and navigate.
- **Game state sync**: on `game_state_sync`, replace local state and optionally re-emit a “synced” event so the UI can jump to the right phase screen.
- **Stable identity**: send `userId` (and optional token) in `auth` so the server can restore session and room.

### 5.2 Suggested Structure

```
lib/
  networking/
    socket/
      socket_service.dart       # Singleton, connect/disconnect/reconnect
      socket_events.dart        # Event names + payload types
      socket_game_state_sync.dart # Parse fullState and build GameState
    repositories/               # Optional: wrap socket + REST
```

### 5.3 Behaviour

- **connect(url, userId, displayName, [token])**: set `auth: { userId, displayName, token }`, connect. On `connect`, emit a local “connected” event; on `connect_error` / `disconnect`, start reconnect loop.
- **Reconnect loop**: delay = min(maxDelay, initialDelay * 2^attempt); after maxAttempts, emit “reconnect_failed”. On success, emit “connected” again; server may send `game_state_sync` if the user was in a room.
- **Listeners**: for each server event (e.g. `phase_changed`, `role_assigned`, `vote_result`, `elimination`, `game_over`, `game_state_sync`, `error`), add to a broadcast stream or a single `Stream<GameEvent>` that the app maps to `GameEvent` types and passes to `reduceGameState()`.
- **game_state_sync**: parse `fullState` into a `GameState` (and optionally a list of “phase_changed” style events) and push to state; UI reacts to state.phase.

---

## 6. Error Handling System

### 6.1 Backend

- **Structured errors**: all failures return a payload `{ code: string, message?: string, details?: object }`.  
  Codes: e.g. `ROOM_NOT_FOUND`, `JOIN_FAILED`, `NOT_HOST`, `INVALID_STATE`, `INVALID_PHASE`, `INVALID_ROLE`, `RATE_LIMITED`, `UNAUTHORIZED`.
- **REST**: middleware that catches errors and sends `res.status(status).json({ code, message })`.
- **Socket**: `socket.emit('error', { code, message })`; no stack traces in production.

### 6.2 Flutter

- **Global handler**: a top-level or Zone that catches Flutter errors and reports (e.g. to Crashlytics); user sees a generic “Something went wrong” unless the error is handled locally.
- **Socket errors**: map `error.code` to user-facing strings (e.g. “Room not found”, “You are not the host”).
- **Network errors**: on disconnect or reconnect_failed, show “Connection lost. Reconnecting…” or “Could not connect. Check your network.”

---

## 7. Scalable Architecture (Thousands of Players)

### 7.1 Bottlenecks

- Single Node process: CPU and single-threaded event loop.
- In-memory room store: lost on restart; not shared across processes.
- Socket.IO: sticky sessions or adapter required for multiple servers.

### 7.2 Scaling Strategies

| Layer        | Approach |
|-------------|----------|
| **App servers** | Run multiple Node instances behind a load balancer; use **sticky sessions** (same client → same server) so Socket.IO works, or use **Socket.IO Redis adapter** so any server can emit to any room. |
| **Rooms**   | Store room state in **Redis** (or DB) so that reconnects and sync work even if the client hits another server. Optionally move “game loop” (timers) to a single worker or to Redis-based scheduling. |
| **Database**| Connection pooling (e.g. PgBouncer for PostgreSQL); indexes on `match_history(ended_at)`, `match_participants(user_id, match_id)`, `statistics(user_id)`, `rankings(score DESC)`. |
| **Auth**    | Validate tokens in a dedicated auth service or middleware; cache validation result per token for a short TTL. |

### 7.3 Folder Structure (High Level)

```
backend_server/
  src/
    config/
    game/           # GameRoom, roles, RoomManager (state only; DB writes via services)
    socket/         # attachSocket, handlers, middleware (rate limit, validate)
    rest/           # routes (auth, matchmaking, profile, leaderboard)
    db/             # client (Supabase/Postgres), repositories (profiles, matchHistory, stats, ranking)
    services/       # GameOverService (persist match + update stats)
    errors.js       # AppError, errorCodes, middleware
flutter_app/
  lib/
    core/           # theme, router, constants, error_handler
    features/       # auth, lobby, game, profile, ...
    game_engine/     # unchanged
    networking/     # socket_service, socket_events, game_state_sync
```

---

## 8. Summary Table

| Area              | Change |
|-------------------|--------|
| Reconnection      | Session store (userId → roomId); on reconnect re-join room, update socketId, emit game_state_sync. |
| Server authority  | All votes, kills, role actions, phase transitions computed only on server; client only sends intents. |
| Database          | PostgreSQL (e.g. Supabase): profiles, match_history, match_participants, statistics, rankings; write on game over. |
| Anti-cheat        | Validate phase/role/target/time; rate limit; one socket per userId per room. |
| Socket client     | Flutter service: auto-reconnect, event stream, game_state_sync parsing and state update. |
| Error handling    | Backend: code + message; Flutter: map codes to messages, global error handler. |
| Scalability       | Multiple Node instances + sticky sessions or Redis adapter; Redis/DB for room state if needed; DB pooling and indexes. |

This document is the reference for the code changes and folder updates described below.
