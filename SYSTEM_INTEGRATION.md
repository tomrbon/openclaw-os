# System Integration Guide for OpenClaw OS

**Target System:** Ubuntu Cinnamon Remix 24.04.4 LTS  
**OpenClaw Version:** Latest (as of March 2026)  
**Last Updated:** March 10, 2026

---

## Table of Contents

1. [Overview](#overview)
2. [Systemd Service for OpenClaw](#systemd-service-for-openclaw)
3. [Desktop Autostart Entries](#desktop-autostart-entries)
4. [Cinnamon Desktop Integration](#cinnamon-desktop-integration)
5. [System Tray Applets](#system-tray-applets)
6. [User Session Management](#user-session-management)
7. [Troubleshooting](#troubleshooting)
8. [References](#references)

---

## Overview

System integration ensures OpenClaw runs reliably as a background service and integrates seamlessly with the Cinnamon desktop environment. This guide covers:

- Creating systemd services for always-on operation
- Configuring desktop autostart for GUI components
- Building Cinnamon applets for system tray integration
- Managing user sessions and permissions

### Integration Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    User Session                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │   Cinnamon  │  │  OpenClaw   │  │  System     │     │
│  │   Desktop   │  │    GUI      │  │  Tray       │     │
│  │             │  │             │  │  Applet     │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────┐
│                   Systemd Services                       │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │  OpenClaw   │  │   Audio     │  │   Voice     │     │
│  │   Core      │  │  Service    │  │  Processor  │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
```

---

## Systemd Service for OpenClaw

### Why Systemd?

- **Automatic startup** on boot
- **Process monitoring** and auto-restart
- **Logging** via journalctl
- **Dependency management** (wait for network, audio, etc.)
- **Resource limits** and security hardening

### Basic Service Unit

Create `/etc/systemd/system/openclaw.service`:

```ini
[Unit]
Description=OpenClaw Voice Assistant Core Service
Documentation=https://openclaw.io/docs
After=network-online.target sound.target
Wants=network-online.target
ConditionPathExists=/etc/openclaw/config.yaml

[Service]
Type=simple
User=openclaw
Group=openclaw
WorkingDirectory=/opt/openclaw
ExecStart=/opt/openclaw/bin/openclaw --config /etc/openclaw/config.yaml
ExecReload=/bin/kill -HUP $MAINPID
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal
SyslogIdentifier=openclaw

# Security hardening
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=read-only
PrivateTmp=true
ReadWritePaths=/var/lib/openclaw /var/log/openclaw

# Resource limits
MemoryLimit=1G
CPUQuota=50%

[Install]
WantedBy=multi-user.target
```

### Service with Environment Variables

For services requiring environment configuration:

```ini
[Service]
Type=simple
User=openclaw
Environment="OPENCLAW_HOME=/opt/openclaw"
Environment="PYTHONPATH=/opt/openclaw/lib"
Environment="AUDIO_DEVICE=default"
EnvironmentFile=-/etc/default/openclaw
ExecStart=/opt/openclaw/bin/openclaw start
```

### Socket-Activated Service (Advanced)

For on-demand activation:

**`/etc/systemd/system/openclaw.socket`:**
```ini
[Unit]
Description=OpenClaw Socket
PartOf=openclaw.service

[Socket]
ListenStream=/run/openclaw/openclaw.sock
SocketMode=0660
SocketUser=openclaw
SocketGroup=openclaw
Accept=false

[Install]
WantedBy=sockets.target
```

**`/etc/systemd/system/openclaw.service` (modified):**
```ini
[Unit]
Description=OpenClaw Voice Assistant
After=network-online.target
Requires=openclaw.socket

[Service]
Type=simple
ExecStart=/opt/openclaw/bin/openclaw --socket-activated
```

### Voice Processing Service (Separate)

For dedicated voice processing:

```ini
[Unit]
Description=OpenClaw Voice Processing Service
After=sound.target openclaw.service
Requires=openclaw.service

[Service]
Type=simple
User=openclaw
Group=openclaw
WorkingDirectory=/opt/openclaw
ExecStart=/opt/openclaw/bin/openclaw-voice --device default
Restart=always
RestartSec=3

# Real-time audio priority
IOSchedulingClass=realtime
IOSchedulingPriority=0
CPUSchedulingPolicy=rr
CPUSchedulingPriority=50

[Install]
WantedBy=multi-user.target
```

### Enable and Start Services

```bash
# Reload systemd to recognize new services
sudo systemctl daemon-reload

# Enable service to start on boot
sudo systemctl enable openclaw.service

# Start service immediately
sudo systemctl start openclaw.service

# Check status
sudo systemctl status openclaw.service

# View logs
sudo journalctl -u openclaw.service -f

# Restart service
sudo systemctl restart openclaw.service
```

### Service Dependencies

Ensure proper startup order:

```ini
[Unit]
# Wait for these
After=network-online.target sound.target bluetooth.target
Wants=network-online.target

# Require these (fail if not available)
Requires=sound.target

# Conflicts (stop if these start)
Conflicts=sleep.target suspend.target
```

---

## Desktop Autostart Entries

### .desktop File Format

Desktop entries follow the XDG Desktop Entry Specification.

**Location options:**
- System-wide: `/etc/xdg/autostart/`
- User-specific: `~/.config/autostart/`
- Applications menu: `/usr/share/applications/`

### Basic OpenClaw Desktop Entry

Create `/etc/xdg/autostart/openclaw.desktop`:

```ini
[Desktop Entry]
Type=Application
Name=OpenClaw
GenericName=Voice Assistant
Comment=OpenClaw Voice Assistant - HAL 9000 Interface
Exec=/opt/openclaw/bin/openclaw-gui
Icon=openclaw
Terminal=false
Categories=Utility;Accessibility;
Keywords=voice;assistant;AI;HAL;
StartupNotify=true
X-GNOME-Autostart-enabled=true
X-GNOME-Autostart-Delay=5
Hidden=false
NoDisplay=false
```

### Desktop Entry with Arguments

```ini
[Desktop Entry]
Type=Application
Name=OpenClaw
Exec=/opt/openclaw/bin/openclaw-gui --minimize --quiet
Icon=openclaw
Terminal=false
X-GNOME-Autostart-enabled=true
X-GNOME-Autostart-Delay=10
X-MATE-Autostart-Delay=10
```

### Conditional Autostart

Only start if certain conditions are met:

```ini
[Desktop Entry]
Type=Application
Name=OpenClaw
Exec=/usr/bin/openclaw-autostart-check
OnlyShowIn=Cinnamon;GNOME;
NotShowIn=KDE;Unity;
X-GNOME-Autostart-enabled=true
```

### Validate Desktop Entry

```bash
# Check for syntax errors
desktop-file-validate /etc/xdg/autostart/openclaw.desktop

# Test launch
gtk-launch openclaw.desktop
```

---

## Cinnamon Desktop Integration

### Cinnamon Architecture

Cinnamon is based on GNOME 3 but uses a traditional desktop metaphor. Key components:

- **Muffin:** Window manager and compositor
- **Cinnamon Shell:** Desktop interface (JavaScript/GJS)
- **Applets:** Panel widgets (system tray, clock, etc.)
- **Desklets:** Desktop widgets
- **Extensions:** Shell modifications

### Integration Points

#### 1. System Settings Panel

Create a Cinnamon Settings module for OpenClaw configuration.

**Directory structure:**
```
/usr/share/cinnamon-settings/modules/
└── openclaw-settings.py
```

**Example module:**
```python
#!/usr/bin/python3
import gi
gi.require_version('Gtk', '3.0')
from gi.repository import Gtk
import json

class Module:
    def __init__(self, content_box):
        self.name = "OpenClaw"
        self.comment = "Configure OpenClaw voice assistant"
        self.icon = "openclaw"
        self.category = "prefs"
        
    def load(self, content_box):
        # Build settings UI
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        
        # Wake word setting
        label = Gtk.Label("Wake Word:")
        entry = Gtk.Entry()
        entry.set_text(self.get_wake_word())
        
        box.pack_start(label, False, False, 0)
        box.pack_start(entry, False, False, 0)
        
        content_box.add(box)
    
    def get_wake_word(self):
        # Load from config
        with open('/etc/openclaw/config.yaml') as f:
            config = yaml.safe_load(f)
            return config.get('wake_word', 'HAL')
```

#### 2. Cinnamon Keyboard Shortcuts

Register global hotkeys for OpenClaw actions.

**Create `/etc/cinnamon/gsettings-data/openclaw`:**
```
org.cinnamon.desktop.keybindings.custom-keybindings list ['openclaw-toggle', 'openclaw-listen']

org.cinnamon.desktop.keybindings.custom-keybindings.openclaw-toggle
  name: 'Toggle OpenClaw'
  binding: '<Super>H'
  command: '/opt/openclaw/bin/openclaw-toggle'

org.cinnamon.desktop.keybindings.custom-keybindings.openclaw-listen
  name: 'Activate Voice Input'
  binding: '<Super>L'
  command: '/opt/openclaw/bin/openclaw-listen'
```

**Apply settings:**
```bash
gsettings reset-recursively org.cinnamon.desktop.keybindings.custom-keybindings
```

#### 3. Cinnamon Session Management

Configure OpenClaw as a required session component.

**Create `/usr/share/cinnamon-session/sessions/openclaw.session`:**
```ini
[Cinnamon Session]
Name=OpenClaw Session
RequiredComponents=openclaw;cinnamon;
DefaultProvider-openclaw=openclaw
```

---

## System Tray Applets

### Applet Structure

Cinnamon applets are JavaScript-based and live in panel.

**Directory structure:**
```
~/.local/share/cinnamon/applets/openclaw@cinnamon.org/
├── metadata.json
├── applet.js
├── settings-schema.json
└── icons/
    ├── openclaw-symbolic.svg
    └── openclaw-active-symbolic.svg
```

### metadata.json

```json
{
  "uuid": "openclaw@cinnamon.org",
  "name": "OpenClaw",
  "description": "OpenClaw Voice Assistant System Tray",
  "icon": "openclaw-symbolic",
  "version": "1.0.0",
  "max-instances": -1,
  "role": "openclaw",
  "cinnamon-version": ["5.0", "5.2", "5.4", "5.6", "5.8"],
  "dependencies": ["notifications@cinnamon.org"]
}
```

### applet.js

```javascript
const Applet = imports.ui.applet;
const PopupMenu = imports.ui.popupMenu;
const Util = imports.misc.util;
const GLib = imports.gi.GLib;
const Gio = imports.gi.Gio;
const St = imports.ui.st;

class OpenClawApplet extends Applet.IconApplet {
    constructor(metadata, orientation, panelHeight, instanceId) {
        super(orientation, panelHeight, instanceId);
        
        this.set_applet_icon_symbolic_name("openclaw-symbolic");
        this.set_applet_tooltip("OpenClaw Voice Assistant");
        
        // Create menu
        this.menuManager = new PopupMenu.PopupMenuManager(this);
        this.menu = new Applet.AppletPopupMenu(this, orientation);
        this.menuManager.addMenu(this.menu);
        
        // Add menu items
        this._buildMenu();
        
        // Connect to OpenClaw service via D-Bus
        this._connectToService();
    }
    
    _buildMenu() {
        // Status item
        this.statusLabel = new PopupMenu.PopupMenuItem("Status: Active");
        this.statusLabel.setSensitive(false);
        this.menu.addMenuItem(this.statusLabel);
        
        this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
        
        // Actions
        let listenItem = new PopupMenu.PopupMenuItem("Listen Now");
        listenItem.connect('activate', () => this._activateListen());
        this.menu.addMenuItem(listenItem);
        
        let settingsItem = new PopupMenu.PopupMenuItem("Settings");
        settingsItem.connect('activate', () => this._openSettings());
        this.menu.addMenuItem(settingsItem);
        
        this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
        
        let quitItem = new PopupMenu.PopupMenuItem("Quit");
        quitItem.connect('activate', () => this._quit());
        this.menu.addMenuItem(quitItem);
    }
    
    _activateListen() {
        Util.spawnCommandLineAsync('/opt/openclaw/bin/openclaw listen');
    }
    
    _openSettings() {
        Util.spawnCommandLineAsync('cinnamon-settings openclaw');
    }
    
    _quit() {
        Util.spawnCommandLineAsync('/opt/openclaw/bin/openclaw quit');
    }
    
    _connectToService() {
        // D-Bus connection for status updates
        // Implementation depends on OpenClaw D-Bus interface
    }
    
    on_applet_clicked(event) {
        this.menu.toggle();
    }
    
    on_applet_removed_from_panel() {
        // Cleanup
    }
}

function main(metadata, orientation, panelHeight, instanceId) {
    return new OpenClawApplet(metadata, orientation, panelHeight, instanceId);
}
```

### Settings Schema

Create `settings-schema.json` for configurable options:

```json
{
  "icon_type": {
    "type": "radiogroup",
    "default": "symbolic",
    "description": "Icon Type",
    "options": {
      "Symbolic": "symbolic",
      "Full Color": "full"
    }
  },
  "show_status": {
    "type": "checkbox",
    "default": true,
    "description": "Show status in panel"
  },
  "wake_word_display": {
    "type": "entry",
    "default": "HAL",
    "description": "Current wake word"
  }
}
```

### Install Applet

```bash
# System-wide installation
sudo mkdir -p /usr/share/cinnamon/applets/openclaw@cinnamon.org
sudo cp -r applet-files/* /usr/share/cinnamon/applets/openclaw@cinnamon.org/

# User installation
mkdir -p ~/.local/share/cinnamon/applets/openclaw@cinnamon.org
cp -r applet-files/* ~/.local/share/cinnamon/applets/openclaw@cinnamon.org/

# Reload Cinnamon
# Press Alt+F2, type 'r', press Enter
```

### Applet Testing

```bash
# Look for applet errors
journalctl -f | grep cinnamon

# Check applet is loaded
gsettings get org.cinnamon enabled-applets

# Enable applet programmatically
gsettings set org.cinnamon enabled-applets "['openclaw@cinnamon.org:0']"
```

---

## User Session Management

### Create OpenClaw User

```bash
# Create system user for OpenClaw
sudo useradd --system \
    --no-create-home \
    --shell /usr/sbin/nologin \
    --groups audio,bluetooth \
    openclaw

# OR create regular user with home directory
sudo useradd --create-home \
    --groups audio,bluetooth,video \
    --shell /bin/bash \
    openclaw
```

### Audio Group Permissions

Ensure OpenClaw can access audio devices:

```bash
# Add openclaw user to audio group
sudo usermod -aG audio openclaw

# Check PulseAudio/PipeWire access
sudo usermod -aG pulse,pulse-access openclaw

# For PipeWire
sudo usermod -aG pipewire openclaw
```

### D-Bus Permissions

Create `/etc/dbus-1/system.d/openclaw.conf`:

```xml
<!DOCTYPE busconfig PUBLIC
 "-//freedesktop//DTD D-BUS Bus Configuration 1.0//EN"
 "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
<busconfig>
  <policy user="openclaw">
    <allow send_destination="org.freedesktop.DBus"/>
    <allow send_destination="org.freedesktop.notifications"/>
    <allow send_interface="org.freedesktop.DBus.Properties"/>
  </policy>
  
  <policy context="default">
    <allow send_destination="org.openclaw"/>
    <allow receive_destination="org.openclaw"/>
  </policy>
</busconfig>
```

### Polkit Rules

Create `/etc/polkit-1/rules.d/50-openclaw.rules`:

```javascript
polkit.addRule(function(action, subject) {
    if (action.id.indexOf("org.openclaw.") == 0 &&
        subject.user == "openclaw") {
        return polkit.Result.YES;
    }
});
```

---

## Troubleshooting

### Issue: Service Won't Start

**Symptoms:** `systemctl start openclaw` fails

**Solutions:**
1. Check service status: `systemctl status openclaw.service`
2. View logs: `journalctl -u openclaw.service -n 50`
3. Verify config file exists: `ls -la /etc/openclaw/config.yaml`
4. Check permissions: `ls -la /opt/openclaw/bin/openclaw`
5. Test manual start: `/opt/openclaw/bin/openclaw --config /etc/openclaw/config.yaml`
6. Verify dependencies: `systemctl list-dependencies openclaw.service`

### Issue: Autostart Not Working

**Symptoms:** OpenClaw doesn't start on login

**Solutions:**
1. Validate .desktop file: `desktop-file-validate /etc/xdg/autostart/openclaw.desktop`
2. Check autostart is enabled: `grep Hidden /etc/xdg/autostart/openclaw.desktop`
3. Verify Exec path is correct and executable
4. Check X-GNOME-Autostart-enabled=true
5. Review session logs: `journalctl --user -n 100 | grep openclaw`
6. Test manual launch: `gtk-launch openclaw.desktop`

### Issue: Applet Not Showing

**Symptoms:** OpenClaw applet missing from panel

**Solutions:**
1. Verify applet directory exists: `ls ~/.local/share/cinnamon/applets/openclaw@cinnamon.org/`
2. Check metadata.json syntax: `cat metadata.json | python3 -m json.tool`
3. Reload Cinnamon: Alt+F2 → 'r' → Enter
4. Check for JavaScript errors: `journalctl -f | grep cinnamon`
5. Enable applet: `gsettings set org.cinnamon enabled-applets "['openclaw@cinnamon.org:0']"`
6. Verify Cinnamon version compatibility in metadata.json

### Issue: Permission Denied

**Symptoms:** OpenClaw can't access audio, Bluetooth, etc.

**Solutions:**
1. Check group memberships: `groups openclaw`
2. Add to required groups: `sudo usermod -aG audio,bluetooth openclaw`
3. Verify device permissions: `ls -la /dev/snd/`
4. Check Polkit rules: `ls -la /etc/polkit-1/rules.d/`
5. Review D-Bus permissions: `cat /etc/dbus-1/system.d/openclaw.conf`
6. Restart session after group changes

### Issue: High CPU/Memory Usage

**Symptoms:** OpenClaw consuming excessive resources

**Solutions:**
1. Check systemd resource limits in service file
2. Monitor with: `systemd-cgtop` or `htop`
3. Adjust CPUQuota and MemoryLimit in service unit
4. Check for voice processing loops
5. Review logs for error loops: `journalctl -u openclaw -f`

---

## References

### Official Documentation

- **systemd.service:** https://manpages.ubuntu.com/manpages/noble/man5/systemd.service.5.html
- **Desktop Entry Spec:** https://specifications.freedesktop.org/desktop-entry-spec/latest/
- **Cinnamon Applets:** https://lira.no-ip.org:8443/doc/cinnamon/cinnamon-tutorials/write-applet.html
- **Cinnamon Spices:** https://cinnamon-spices.linuxmint.com/applets/

### Tutorials

- **systemd Service Creation:** https://wiki.fascinated.cc/wiki/systemd/creating-a-systemd-service/
- **Cinnamon Development:** https://tutorials.cinnamon.org/

### Tools

- **desktop-file-validate:** Part of desktop-file-utils package
- **cinnamon-settings:** Built-in Cinnamon settings manager
- **journalctl:** systemd journal viewer

---

## Next Steps

After completing system integration, proceed to:

1. **VOICE_SYSTEM.md** - Wake word, STT, TTS, audio routing
2. **SYSTEM_CONTROL_SKILLS.md** - CLI commands for system operations
3. **BUILD_SCRIPT.sh** - Automated script to build the custom ISO

---

**Document Version:** 1.0  
**Author:** OpenClaw CTO  
**License:** CC BY-SA 4.0
