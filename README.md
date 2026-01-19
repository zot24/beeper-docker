# Beeper Desktop Docker

Run Beeper Desktop in a Docker container with VNC access and MCP API support for AI assistants.

## Features

- **Beeper Desktop** - Unified chat app (WhatsApp, iMessage, Signal, Telegram, etc.)
- **MCP API** (port 23373) - Native Beeper API for AI assistant integration
- **VNC** (port 5900) - Remote desktop access via VNC clients
- **noVNC** (port 6080) - Web-based VNC access (no client needed)
- **Supervisord** - Proper process management with auto-restart
- **Health Checks** - Built-in container health monitoring
- **Configurable** - All settings via environment variables

## Quick Start

### 1. Configure

```bash
# Copy example config and edit
cp .env.example .env

# IMPORTANT: Set a secure VNC password
nano .env
```

### 2. Build and Run

```bash
# Build & start
docker compose up -d

# View logs
docker compose logs -f

# Stop
docker compose down
```

### 3. Access Beeper

Open your browser: **http://localhost:6080**

Enter your VNC password (from `.env` file, default: `changeme`)

### 4. Enable Beeper Desktop API

1. In the Beeper app, go to **Settings** (gear icon)
2. Navigate to **Developers**
3. Toggle **Beeper Desktop API** to **ON**

### 5. Connect AI Assistants

Configure your AI assistant (e.g., Clawdbot) to connect to:

```
http://localhost:23373/v0/mcp
```

## Configuration

All settings can be configured via environment variables. Create a `.env` file:

| Variable | Default | Description |
|----------|---------|-------------|
| `VNC_PASSWORD` | `changeme` | Password for VNC access |
| `SCREEN_RESOLUTION` | `1920x1080x24` | Virtual screen resolution |
| `VNC_PORT` | `5900` | Host port for VNC |
| `NOVNC_PORT` | `6080` | Host port for noVNC web access |
| `BEEPER_API_PORT` | `23373` | Host port for Beeper API |

## Ports

| Port | Service | Description |
|------|---------|-------------|
| 23373 | Beeper API | MCP endpoint for AI integration |
| 6080 | noVNC | Web-based VNC (recommended) |
| 5900 | VNC | Standard VNC protocol |

## Data Persistence

Data is stored in Docker volumes:

| Volume | Contents |
|--------|----------|
| `beeper-data` | Beeper configuration and chat data |
| `beeper-logs` | Supervisor and application logs |

To backup:
```bash
docker run --rm -v beeper-data:/data -v $(pwd):/backup alpine tar czf /backup/beeper-backup.tar.gz -C /data .
```

To restore:
```bash
docker run --rm -v beeper-data:/data -v $(pwd):/backup alpine tar xzf /backup/beeper-backup.tar.gz -C /data
```

## Logs

View application logs:
```bash
# All logs
docker compose logs -f

# Supervisor logs inside container
docker exec beeper-desktop cat /var/log/supervisor/beeper.log
docker exec beeper-desktop cat /var/log/supervisor/x11vnc.log
```

## Health Check

The container includes a health check that verifies:
- X server is running
- VNC server is accepting connections

Check container health:
```bash
docker inspect --format='{{.State.Health.Status}}' beeper-desktop
```

## Troubleshooting

### Black screen on first load
Wait 15-20 seconds after container starts. The GUI takes time to initialize.

### Can't connect to VNC
```bash
# Check if container is running and healthy
docker ps
docker inspect --format='{{.State.Health.Status}}' beeper-desktop

# Check logs
docker compose logs -f
```

### Beeper API not accessible
1. Make sure Beeper is fully loaded in the GUI
2. Enable **Beeper Desktop API** in Settings -> Developers
3. Verify port 23373 is exposed: `docker port beeper-desktop`

### Container keeps restarting
```bash
# Check supervisor logs
docker exec beeper-desktop cat /var/log/supervisor/supervisord.log
docker exec beeper-desktop cat /var/log/supervisor/beeper-error.log
```

### Reset everything
```bash
# Stop and remove container + volumes
docker compose down -v

# Rebuild from scratch
docker compose build --no-cache
docker compose up -d
```

## Security Considerations

1. **Change the default VNC password** before deploying
2. **Don't expose ports publicly** without proper network security
3. The Beeper API has no authentication - only expose to trusted networks
4. Consider using a reverse proxy with TLS for remote access

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Docker Container                      │
│                                                         │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐ │
│  │   Xvfb      │    │   Beeper    │    │   x11vnc    │ │
│  │  (Display)  │◄───│  (AppImage) │◄───│   (VNC)     │ │
│  └─────────────┘    └──────┬──────┘    └──────┬──────┘ │
│                            │                   │        │
│                            ▼                   ▼        │
│                     ┌─────────────┐    ┌─────────────┐ │
│                     │ Port 23373  │    │   noVNC     │ │
│                     │ (MCP API)   │    │ Port 6080   │ │
│                     └─────────────┘    └─────────────┘ │
│                                                         │
│  ┌─────────────────────────────────────────────────┐   │
│  │              Supervisord (Process Manager)       │   │
│  └─────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

## File Structure

```
beeper-docker/
├── Dockerfile             # Container build instructions
├── docker-compose.yml     # Docker Compose configuration
├── supervisord.conf       # Process management config
├── entrypoint.sh          # Container startup script
├── .env.example           # Example environment config
└── README.md              # This file
```
