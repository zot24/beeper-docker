#!/bin/bash
set -e

# Create required directories
mkdir -p /var/log/supervisor
mkdir -p /var/run
mkdir -p /root/.vnc

# Set VNC password from environment variable
if [ -n "$VNC_PASSWORD" ]; then
    echo "Setting VNC password from environment..."
    echo "$VNC_PASSWORD" | x11vnc -storepasswd - /root/.vnc/passwd
else
    echo "WARNING: VNC_PASSWORD not set, using default 'changeme'"
    echo "changeme" | x11vnc -storepasswd - /root/.vnc/passwd
fi

# Export environment variables for supervisord
export SCREEN_RESOLUTION="${SCREEN_RESOLUTION:-1920x1080x24}"
export VNC_PORT="${VNC_PORT:-5900}"
export NOVNC_PORT="${NOVNC_PORT:-6080}"
export BEEPER_API_PORT="${BEEPER_API_PORT:-23373}"

echo "========================================"
echo "Beeper Desktop Docker Container"
echo "========================================"
echo "Screen Resolution: $SCREEN_RESOLUTION"
echo "VNC Port: $VNC_PORT"
echo "noVNC Port: $NOVNC_PORT"
echo "Beeper API Port: $BEEPER_API_PORT"
echo "========================================"
echo ""
echo "Access:"
echo "  - Web UI: http://localhost:$NOVNC_PORT"
echo "  - VNC: localhost:$VNC_PORT"
echo "  - Beeper API: http://localhost:$BEEPER_API_PORT"
echo ""
echo "Remember to enable 'Beeper Desktop API' in:"
echo "  Settings -> Developers -> Beeper Desktop API"
echo "========================================"

# Start supervisord
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
