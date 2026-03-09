# MAFIA: SECRET SOCIETY — Folder structure (production upgrade)

## Backend (Node.js)

```
backend_server/
├── src/
│   ├── index.js                 # Express + attachSocket, REST routes
│   ├── config/
│   │   └── index.js             # port, CORS, reconnectGraceMs, phase durations
│   ├── errors.js                # ErrorCodes, createError, sendSocketError
│   ├── game/
│   │   ├── GameRoom.js          # + toSyncState(), disconnectPlayer(), reconnectPlayer(), startedAt
│   │   ├── roles.js
│   │   └── RoomManager.js
│   ├── socket/
│   │   ├── index.js             # connection, reconnection (session lookup), leave_room, db.saveMatch
│   │   ├── session_store.js    # userId → roomId (for reconnect)
│   │   └── middleware/
│   │       └── rate_limit.js    # per-socket event limit
│   ├── rest/
│   │   └── routes/              # auth, matchmaking, profile
│   └── db/
│       ├── schema.sql           # PostgreSQL (profiles, match_history, match_participants, statistics, rankings)
│       └── repository.js        # getProfile, upsertProfile, saveMatch, getMatchHistory, getStatistics, getLeaderboard
├── package.json
├── .env.example
└── README.md
```

## Flutter

```
flutter_app/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart
│   │   │   └── error_codes.dart   # NEW: user-facing messages for server error codes
│   │   ├── theme/
│   │   ├── router/
│   │   └── error/
│   │       └── error_handler.dart # NEW: initErrorHandler(), FlutterError.onError
│   ├── features/                 # unchanged layout
│   │   ├── auth, onboarding, home, lobby, game, profile, shop, local_discovery
│   ├── game_engine/              # unchanged
│   ├── networking/               # NEW
│   │   └── socket/
│   │       ├── socket_events.dart   # event names, GameStateSyncPayload
│   │       ├── socket_service.dart  # connect, disconnect, auto-reconnect, events stream, createRoom, joinRoom, leaveRoom, startGame, sendNightAction, sendVote
│   │       └── game_state_sync.dart # gameStateFromSyncPayload(fullState) → GameState
│   └── shared/
└── pubspec.yaml                  # + socket_io_client
```

## Summary of new/updated files

| Area | New/updated |
|------|-------------|
| Backend reconnection | session_store.js; GameRoom.disconnectPlayer/reconnectPlayer/toSyncState; socket handlers (reconnect on connection, leave_room, grace on disconnect) |
| Backend DB | db/schema.sql, db/repository.js; saveMatch on game_over |
| Backend anti-cheat / errors | errors.js; socket/middleware/rate_limit.js; sendSocketError in handlers |
| Flutter socket | networking/socket/socket_events.dart, socket_service.dart, game_state_sync.dart |
| Flutter errors | core/constants/error_codes.dart, core/error/error_handler.dart |
