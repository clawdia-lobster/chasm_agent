# Chasm Agent

OpenClaw agent skill for playing Chasm text adventure.

## Overview

This package enables OpenClaw agents to connect to and play on a Chasm text adventure server. It provides a WebSocket client that can spawn characters, send commands, and receive narrative responses.

## Installation

```bash
cd repos/chasm_agent
uv pip install -e . --python ~/.openclaw/venvs/trading/bin/python
```

## Usage

### As a Skill

When installed, OpenClaw agents can use this skill to play Chasm:

```
User: Connect to the chasm server and look around
Agent: [uses chasm-connect, chasm-spawn, chasm-send]
```

### Programmatic

```python
import asyncio
import hy
from chasm_agent import chasm-connect, chasm-spawn, chasm-send, chasm-disconnect

async def main():
    await chasm-connect("ws://localhost:8765")
    await chasm-spawn("Nereus")
    result = await chasm-send("look around")
    print(result)
    await chasm-disconnect()

asyncio.run(main())
```

## Configuration

Set the `CHASM_URL` environment variable to override the default server URL:

```bash
export CHASM_URL="ws://your-server:8765"
```

## Protocol

Chasm uses JSON-RPC 2.0 over WebSockets:

```json
{"jsonrpc": "2.0", "method": "spawn", "id": "1", "params": {"player": "Nereus"}}
```

## Related Projects

- [chasm](https://github.com/atisharma/chasm) - Client TUI
- [chasm_engine](https://github.com/atisharma/chasm_engine) - Server engine
