# Beeper Desktop with MCP API for Clawdbot

This Docker setup runs Beeper with an MCP server, allowing Clawdbot to read WhatsApp messages.

## Features

- **Beeper Desktop** - Unified chat app (WhatsApp, iMessage, Signal, etc.)
- **MCP API** (port 23373) - Allows AI assistants like Clawdbot to read/send messages
- **VNC** (port 5900) - Remote desktop access
- **noVNC** (port 6080) - Web-based VNC access (no client needed)

## Setup

### 1. Build and Run

```bash
# Build & start
docker compose -f docker-compose.beeper.yml up -d

# View logs
docker compose -f docker-compose.beeper.yml logs -f

# Stop
docker compose -f docker-compose.beeper.yml down
```

### 2. Access Beeper Web UI

Open browser: http://your-server-ip:6080

**Password:** `password`

### 3. Enable Beeper Desktop API

1. In the web interface, open **Beeper**
2. Go to **Settings → Developers**
3. Toggle **Beeper Desktop API** to **ON**

### 4. Connect Clawdbot to MCP

Configure Clawdbot to connect to:

```
http://localhost:23373/v0/mcp
```

This enables Clawdbot to read and send WhatsApp messages.

## Ports

| Port | Service | Description |
|------|---------|-------------|
| 23373 | MCP API | AI integration |
| 6080 | noVNC | Web VNC access |
| 5900 | VNC | Standard VNC |

## Data Persistence

Data is stored in Docker volume `beeper-data`.

## Troubleshooting

- **API not accessible?** Make sure Beeper is running and API is enabled in Settings
- **Can't connect MCP?** Check that port 23373 is exposed and Beeper API is ON
- **Black screen?** Wait 10-15 seconds after container starts for GUI to initialize

## Security

- Change VNC password in Dockerfile before building
- The MCP API has no authentication by default (enable in Beeper settings if needed)
