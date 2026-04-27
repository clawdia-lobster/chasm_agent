---
name: chasm-agent
description: |
  Connect to and play on a Chasm text adventure server. Use when: (1) user asks to
  "play chasm", "connect to chasm server", or "test chasm", (2) user wants to spawn
  a character in the game world, (3) testing chasm_engine functionality as a player,
  (4) user says "spawn in chasm" or "join the game".
---

# Chasm Agent

OpenClaw agent skill for playing Chasm text adventure games.

## Overview

This skill enables OpenClaw agents to connect to and play on a Chasm text adventure server. It provides a WebSocket client that can spawn characters, send commands, and receive narrative responses.

## Architecture

```
OpenClaw Agent (this skill)
    ↓ WebSocket (JSON-RPC)
Chasm Engine Server (ws_server.hy)
    ↓
World State (SQLite + Facts DB)
```

## Configuration

The skill reads connection settings from:
1. Environment variable `CHASM_URL` (e.g., `ws://localhost:8765`)
2. Default: `ws://localhost:8765`

## Functions

### `chasm-connect`
Connect to a Chasm server. Returns connection status.

### `chasm-spawn`
Spawn a character in the world.
```hy
(chasm-spawn "PlayerName" :passphrase "secret" :character-card {:class "wanderer"})
```

### `chasm-send`
Send a command to the game.
```hy
(chasm-send "look around")
(chasm-send "go north")
(chasm-send "talk to the innkeeper")
```

### `chasm-status`
Get current game state.

### `chasm-disconnect`
Close the connection.

## Example Session

```hy
; Connect and spawn
(chasm-connect "ws://localhost:8765")
(chasm-spawn "Nereus")

; Play
(chasm-send "look")
; => "You stand in a misty clearing..."

(chasm-send "go east")
; => "You walk east along a winding path..."

(chasm-send "inventory")
; => "You are carrying: a rusty key, a worn map"

; Disconnect
(chasm-disconnect)
```

## Dependencies

- `websockets` - WebSocket client library
- `chasm` package - Client library (from repos/chasm)

## Notes

- The agent maintains a persistent connection during a session
- Commands are sent via JSON-RPC 2.0 protocol
- Streaming responses are supported for long narratives
- Character state persists on the server between sessions
