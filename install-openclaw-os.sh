#!/bin/bash
#
# 🦞 OpenClaw OS Installer
# Transform Ubuntu into an OpenClaw-powered desktop
#
# Usage: curl -sL https://raw.githubusercontent.com/tomrbon/openclaw-os/main/install.sh | bash
#
# Tested: Ubuntu 24.04 LTS, Cinnamon Desktop
# Time: ~15 minutes (depending on internet speed)
#

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Logging
log() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[✓]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; }

# Header
echo ""
echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     🦞 OpenClaw OS Installer          ║${NC}"
echo -e "${CYAN}║     Ubuntu → AI-Powered Desktop       ║${NC}"
echo -e "${CYAN}╚════════════════════════════════════════╝${NC}"
echo ""

# Check Ubuntu version
log "Checking system compatibility..."
if [ ! -f /etc/os-release ]; then
    error "This script only works on Linux (Ubuntu/Debian-based)"
    exit 1
fi

source /etc/os-release
if [[ ! "$ID" =~ ^(ubuntu|linuxmint|debian)$ ]]; then
    warn "Untested distribution: $PRETTY_NAME"
    warn "Continuing anyway..."
fi

# Check for Cinnamon (optional but recommended)
if ! command -v cinnamon-session &> /dev/null; then
    warn "Cinnamon desktop not detected"
    read -p "Install Cinnamon? (recommended) [y/N]: " install_cinnamon
    if [[ "$install_cinnamon" =~ ^[Yy]$ ]]; then
        log "Installing Cinnamon desktop environment..."
        sudo apt update
        sudo apt install -y cinnamon-desktop-environment cinnamon-session
        success "Cinnamon installed"
        warn "Please log out and select Cinnamon session, then run this script again."
        exit 0
    fi
fi

# Check Node.js
log "Checking Node.js..."
if ! command -v node &> /dev/null; then
    log "Installing Node.js 22.x..."
    curl -fsSL https://deb.nodesource.com/setup_22.x | sudo bash -
    sudo apt install -y nodejs
    success "Node.js installed: $(node --version)"
else
    success "Node.js found: $(node --version)"
fi

# Check npm
if ! command -v npm &> /dev/null; then
    error "npm not found. Please install Node.js first."
    exit 1
fi

# Install OpenClaw
log "Installing OpenClaw..."
sudo npm install -g openclaw
success "OpenClaw installed: $(openclaw --version)"

# Initialize OpenClaw
log "Initializing OpenClaw..."
if [ ! -d "$HOME/.openclaw" ]; then
    openclaw init
    success "OpenClaw initialized"
else
    warn "OpenClaw already initialized, skipping"
fi

# Create systemd service
log "Creating systemd service..."
sudo tee /etc/systemd/system/openclaw.service > /dev/null <<EOF
[Unit]
Description=OpenClaw AI Assistant
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$HOME/.openclaw
ExecStart=/usr/bin/openclaw start
Restart=always
RestartSec=10
Environment=PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable openclaw
sudo systemctl start openclaw
success "OpenClaw service running"

# Install widget dependencies
log "Setting up desktop widget..."
mkdir -p "$HOME/.openclaw/workspace-main/widgets"
cd "$HOME/.openclaw/workspace-main/widgets"

if [ ! -f "package.json" ]; then
    cat > package.json <<EOF
{
  "name": "openclaw-widget",
  "version": "1.0.0",
  "description": "OpenClaw Desktop Widget",
  "main": "main.js",
  "scripts": {
    "start": "electron ."
  },
  "devDependencies": {
    "electron": "^29.0.0"
  }
}
EOF
    npm install
    success "Widget dependencies installed"
else
    warn "Widget already exists, skipping"
fi

# Create autostart entry for widget
log "Configuring widget autostart..."
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/openclaw-widget.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=OpenClaw Widget
Exec=bash -c "cd $HOME/.openclaw/workspace-main/widgets && npm start"
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
Comment=OpenClaw Desktop Widget
EOF
success "Widget autostart configured"

# Create HAL greeting script
log "Creating HAL greeting..."
cat > "$HOME/.config/autostart/hal-greeting.sh" <<'GREETING'
#!/bin/bash
# HAL 9000 Login Greeting

sleep 3

HOUR=$(date +%H)
if [ $HOUR -lt 12 ]; then
    GREETING="Good morning"
elif [ $HOUR -lt 18 ]; then
    GREETING="Good afternoon"
else
    GREETING="Good evening"
fi

# Try HAL TTS, fallback to espeak
if command -v hal-tts &> /dev/null; then
    hal-tts "$GREETING, Tom. Systems online. What would you like to accomplish today?"
else
    if command -v espeak &> /dev/null; then
        espeak -v en-us "$GREETING, Tom. Systems online."
    fi
fi

# Show notification
notify-send "HAL 9000" "$GREETING, Tom. Systems online. What would you like to accomplish today?"
GREETING

chmod +x "$HOME/.config/autostart/hal-greeting.sh"

# Add to autostart
cat >> "$HOME/.config/autostart/hal-greeting.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=HAL Greeting
Exec=$HOME/.config/autostart/hal-greeting.sh
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
Comment=HAL 9000 Login Greeting
EOF
success "HAL greeting configured"

# Install espeak (fallback TTS)
log "Installing text-to-speech..."
sudo apt install -y espeak espeak-data libespeak-dev
success "TTS installed"

# Install system control tools
log "Installing system control tools..."
sudo apt install -y nmcli brightnessctl pulseaudio-utils
success "System tools installed"

# Create system control skills directory
log "Creating system control skills..."
mkdir -p "$HOME/.openclaw/workspace-main/skills"
cat > "$HOME/.openclaw/workspace-main/skills/system-control.md" <<'SKILLS'
# System Control Skills

## WiFi Control
- "Turn on WiFi" → `nmcli radio wifi on`
- "Turn off WiFi" → `nmcli radio wifi off`

## Bluetooth
- "Enable Bluetooth" → `bluetoothctl power on`
- "Disable Bluetooth" → `bluetoothctl power off`

## Brightness
- "Set brightness to 50%" → `brightnessctl set 50%`
- "Increase brightness" → `brightnessctl set +10%`
- "Decrease brightness" → `brightnessctl set 10%-`

## Volume
- "Set volume to 50%" → `amixer set Master 50%`
- "Mute" → `amixer set Master mute`
- "Unmute" → `amixer set Master unmute`

## Applications
- "Open Firefox" → `firefox &`
- "Open file manager" → `nautilus &`
- "Open terminal" → `gnome-terminal &`

## System
- "Shutdown" → `systemctl poweroff`
- "Reboot" → `systemctl reboot`
- "Lock screen" → `cinnamon-screensaver-command -l`
SKILLS
success "System control skills created"

# Install wake word detection (optional)
log "Setting up wake word detection..."
read -p "Install wake word detection? (requires Picovoice API key) [y/N]: " install_wake
if [[ "$install_wake" =~ ^[Yy]$ ]]; then
    if command -v pip3 &> /dev/null; then
        pip3 install pvporcupine
        success "Porcupine wake word installed"
        warn "Get your API key from https://picovoice.ai/"
        warn "Then run: python3 -m pvporcupine_demo_mic --access_token YOUR_TOKEN"
    else
        warn "pip3 not found. Install python3-pip for wake word detection."
    fi
fi

# Summary
echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║     ✅ Installation Complete!          ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${CYAN}What's been configured:${NC}"
echo "  ✓ OpenClaw installed and running"
echo "  ✓ Systemd service (always-on)"
echo "  ✓ Desktop widget (auto-launches)"
echo "  ✓ HAL greeting on login"
echo "  ✓ System control tools"
echo "  ✓ Text-to-speech (espeak)"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. Reboot your system"
echo "  2. Log in → HAL will greet you"
echo "  3. Widget should appear automatically"
echo "  4. Configure Telegram/voice in ~/.openclaw/"
echo ""
echo -e "${CYAN}Configuration files:${NC}"
echo "  - OpenClaw config: ~/.openclaw/"
echo "  - Skills: ~/.openclaw/workspace-main/skills/"
echo "  - Widget: ~/.openclaw/workspace-main/widgets/"
echo "  - Logs: journalctl -u openclaw"
echo ""
echo -e "${YELLOW}Need help?${NC}"
echo "  - Docs: https://docs.openclaw.ai"
echo "  - Discord: https://discord.com/invite/clawd"
echo "  - GitHub: github.com/tomrbon/openclaw-os"
echo ""
echo -e "${GREEN}🦞 Welcome to OpenClaw OS!${NC}"
echo ""
