# OpenClaw OS — Quick Start (MVP)

**Goal:** Get OpenClaw running as the primary interface on Ubuntu within **24 hours**.

**Forget ISO customization for now.** We'll create an installer script instead.

---

## MVP Scope (24 Hours)

### What We Need
✅ Ubuntu Cinnamon 24.04.4 (or standard Ubuntu + Cinnamon)
✅ OpenClaw installed + configured
✅ Auto-start on login
✅ HAL greeting on login
✅ Widget auto-launches
✅ Voice ready (wake word + TTS)

### What We DON'T Need (Yet)
❌ Custom ISO remastering
❌ Custom Plymouth boot theme
❌ System tray applet
❌ Custom GTK themes
❌ Packaging as .deb

---

## Phase 1: Install Ubuntu (2 hours)

### Option A: Ubuntu Cinnamon Remix (Recommended)
```bash
# Download
wget https://ubuntucinnamon.org/download/
# Flash to USB
balenaEtcher Ubuntu-Cinnamon-24.04.iso /dev/sdX

# Install in VM or bare metal
# 8GB RAM, 50GB disk, 4 CPU cores
```

### Option B: Standard Ubuntu + Cinnamon (Faster)
```bash
# Install Ubuntu 24.04.4 LTS (standard)
sudo apt update
sudo apt install cinnamon-desktop-environment cinnamon-session
# Log out → Select Cinnamon session → Log in
```

---

## Phase 2: Install OpenClaw (30 minutes)

```bash
# Install Node.js 22.x
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo bash -
sudo apt install -y nodejs

# Install OpenClaw
npm install -g openclaw

# Initialize
openclaw init
# Follow prompts (Telegram, etc.)

# Test
openclaw status
```

---

## Phase 3: Auto-Start Configuration (30 minutes)

### Create systemd service
```bash
sudo nano /etc/systemd/system/openclaw.service
```

```ini
[Unit]
Description=OpenClaw AI Assistant
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=tom
WorkingDirectory=/home/tom/.openclaw
ExecStart=/usr/bin/openclaw start
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl enable openclaw
sudo systemctl start openclaw
```

---

## Phase 4: Desktop Widget Auto-Launch (15 minutes)

```bash
# Create autostart entry
mkdir -p ~/.config/autostart
nano ~/.config/autostart/openclaw-widget.desktop
```

```ini
[Desktop Entry]
Type=Application
Name=OpenClaw Widget
Exec=/home/tom/.openclaw/workspace-main/widgets/node_modules/electron/dist/Electron.app/Contents/MacOS/Electron /home/tom/.openclaw/workspace-main/widgets
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
Comment=OpenClaw Desktop Widget
```

---

## Phase 5: HAL Greeting on Login (15 minutes)

```bash
# Add to .bashrc or create login script
nano ~/.config/autostart/hal-greeting.sh
```

```bash
#!/bin/bash
# HAL 9000 Login Greeting

# Wait for desktop to load
sleep 3

# Get time of day
HOUR=$(date +%H)
if [ $HOUR -lt 12 ]; then
    GREETING="Good morning"
elif [ $HOUR -lt 18 ]; then
    GREETING="Good afternoon"
else
    GREETING="Good evening"
fi

# Speak greeting (using HAL TTS if available)
if command -v hal-tts &> /dev/null; then
    hal-tts "$GREETING, Tom. Systems online. What would you like to accomplish today?"
else
    # Fallback to espeak
    espeak -v en-us "$GREETING, Tom. Systems online."
fi

# Show notification
notify-send "HAL 9000" "$GREETING, Tom. Systems online. What would you like to accomplish today?"
```

```bash
chmod +x ~/.config/autostart/hal-greeting.sh
```

---

## Phase 6: Voice System (1 hour)

### Install Whisper.cpp (local STT)
```bash
cd ~
git clone https://github.com/ggerganov/whisper.cpp
cd whisper.cpp
make
./models/download-ggml-model.sh base.en
```

### Install Porcupine (wake word)
```bash
pip install pvporcupine
# Get API key from https://picovoice.ai/
```

### Test wake word
```bash
python3 -m pvporcupine_demo_mic \
  --access_token YOUR_TOKEN \
  --keywords porcupine
```

---

## Phase 7: System Control Skills (1 hour)

Create OpenClaw skills for:

```javascript
// system-control.js
- WiFi: nmcli radio wifi on/off
- Bluetooth: bluetoothctl power on/off
- Brightness: brightnessctl set 50%
- Volume: amixer set Master 50%
- Apps: google-chrome, nautilus, etc.
- Files: find, locate, grep
- Shutdown: systemctl poweroff
```

---

## Total Time: ~5 hours

| Phase | Task | Time |
|-------|------|------|
| 1 | Install Ubuntu | 2h |
| 2 | Install OpenClaw | 30m |
| 3 | systemd service | 30m |
| 4 | Widget autostart | 15m |
| 5 | HAL greeting | 15m |
| 6 | Voice system | 1h |
| 7 | System skills | 1h |
| **Total** | | **~5 hours** |

---

## Test Checklist

- [ ] System boots to Cinnamon desktop
- [ ] HAL greeting plays within 10 seconds
- [ ] Widget appears on desktop
- [ ] "Hello HAL" wake word detected
- [ ] "Open Firefox" → Firefox opens
- [ ] "Turn off WiFi" → WiFi disabled
- [ ] "What's the weather?" → Weather shown
- [ ] System survives sleep/wake
- [ ] Agent restarts if crashed

---

## Next Steps (After MVP Works)

1. **Document the process** → Installer script
2. **Test on 3+ machines** → Bug fixes
3. **Create ISO** → Cubic remastering
4. **Polish** → Boot theme, icons, sounds
5. **Release** → GitHub + EasyHTPC.com post

---

## Installer Script (Future)

```bash
#!/bin/bash
# openclaw-os-installer.sh

echo "🦞 OpenClaw OS Installer"
echo "This will install OpenClaw as your primary interface."

# Check Ubuntu version
# Install dependencies
# Install OpenClaw
# Configure services
# Setup autostart
# Download voice models
# Configure HAL greeting

echo "✅ Installation complete! Reboot to see HAL 9000."
```

---

**Status:** 🟢 READY TO BUILD
**ETA:** Working prototype in 24 hours
**First Test:** Tomorrow (Mar 11) in VM
**Bare Metal:** Mar 12-13
