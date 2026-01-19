FROM ubuntu:22.04

LABEL maintainer="Beeper Docker Setup"
LABEL description="Beeper Desktop with VNC access and MCP API support"

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Core utilities
    wget \
    curl \
    ca-certificates \
    # FUSE support for AppImage
    libfuse2 \
    fuse \
    # GUI/Desktop libraries
    libnotify4 \
    libnss3 \
    libxss1 \
    libxtst6 \
    libatk1.0-0 \
    libatk-bridge2.0-0 \
    libgtk-3-0 \
    libgbm1 \
    libasound2 \
    libdrm2 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxrandr2 \
    libcups2 \
    libpango-1.0-0 \
    libcairo2 \
    # X11 and VNC
    xvfb \
    x11vnc \
    x11-utils \
    x11-xserver-utils \
    # Window manager
    fluxbox \
    # Process management
    supervisor \
    # Python for noVNC websockify
    python3 \
    python3-numpy \
    # Network utilities for health checks
    netcat-openbsd \
    # Fonts for proper rendering
    fonts-liberation \
    fonts-dejavu-core \
    # Cleanup
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Download and setup Beeper AppImage
ARG BEEPER_DOWNLOAD_URL=https://api.beeper.com/desktop/download/linux/x64/stable/com.automattic.beeper.desktop
RUN mkdir -p /opt/beeper \
    && wget -O /opt/beeper/Beeper.AppImage "${BEEPER_DOWNLOAD_URL}" \
    && chmod +x /opt/beeper/Beeper.AppImage

# Download and setup noVNC for web-based VNC access
ARG NOVNC_VERSION=1.4.0
RUN wget -O /tmp/novnc.tar.gz "https://github.com/novnc/noVNC/archive/refs/tags/v${NOVNC_VERSION}.tar.gz" \
    && tar -xzf /tmp/novnc.tar.gz -C /opt \
    && mv /opt/noVNC-${NOVNC_VERSION} /opt/noVNC \
    && rm /tmp/novnc.tar.gz \
    && ln -s /opt/noVNC/vnc.html /opt/noVNC/index.html

# Create required directories
RUN mkdir -p /var/log/supervisor \
    && mkdir -p /root/.vnc \
    && mkdir -p /root/.config/Beeper

# Copy configuration files
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Environment variables with defaults
ENV DISPLAY=:99
ENV SCREEN_RESOLUTION=1920x1080x24
ENV VNC_PORT=5900
ENV NOVNC_PORT=6080
ENV BEEPER_API_PORT=23373

# Expose ports
# 23373: Beeper Desktop API (MCP)
# 5900: VNC
# 6080: noVNC (web-based VNC)
EXPOSE 23373 5900 6080

# Health check - verify X server and VNC are running
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD xdpyinfo -display :99 >/dev/null 2>&1 && \
        nc -z localhost ${VNC_PORT:-5900} || exit 1

# Volume for Beeper data persistence
VOLUME ["/root/.config/Beeper"]

# Entrypoint handles initialization
ENTRYPOINT ["/entrypoint.sh"]
