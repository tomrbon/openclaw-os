# System Control Skills for OpenClaw OS

**Target System:** Ubuntu Cinnamon Remix 24.04.4 LTS  
**Purpose:** CLI commands for HAL 9000 to control system functions  
**Last Updated:** March 10, 2026

---

## Table of Contents

1. [Overview](#overview)
2. [Network Control (WiFi)](#network-control-wifi)
3. [Bluetooth Control](#bluetooth-control)
4. [Display & Brightness](#display--brightness)
5. [Application Launching](#application-launching)
6. [File System Operations](#file-system-operations)
7. [System Notifications](#system-notifications)
8. [Audio Control](#audio-control)
9. [System Information](#system-information)
10. [Power Management](#power-management)
11. [Troubleshooting](#troubleshooting)
12. [References](#references)

---

## Overview

This guide provides HAL 9000 with the ability to control system functions via command-line interfaces. All commands are tested on Ubuntu 24.04 and designed for voice automation.

### Command Categories

| Category | Tools | Complexity |
|----------|-------|------------|
| **Network** | nmcli, iwctl | Low |
| **Bluetooth** | bluetoothctl | Low |
| **Display** | brightnessctl, xrandr | Low |
| **Applications** | xdg-open, gtk-launch | Low |
| **Files** | find, locate, grep | Medium |
| **Notifications** | notify-send, dbus | Medium |
| **Audio** | pactl, pw-cli | Medium |
| **System** | systemctl, neofetch | Low |

---

## Network Control (WiFi)

### NetworkManager CLI (nmcli)

**Primary tool for network management in Ubuntu.**

### Basic Commands

```bash
# Check network status
nmcli general status
nmcli networking connectivity

# List all WiFi networks
nmcli device wifi list

# List available connections
nmcli connection show

# Show active connections
nmcli connection show --active
```

### Connect to WiFi

```bash
# Connect to open network
nmcli device wifi connect "NetworkName"

# Connect to secured network
nmcli device wifi connect "NetworkName" password "YourPassword"

# Connect to hidden network
nmcli device wifi connect "HiddenNetwork" password "YourPassword" hidden yes

# Connect to 5GHz network specifically
nmcli device wifi connect "NetworkName" password "YourPassword" band a
```

### Manage Connections

```bash
# Delete a saved connection
nmcli connection delete "NetworkName"

# Modify connection (e.g., set static IP)
nmcli connection modify "NetworkName" ipv4.method manual
nmcli connection modify "NetworkName" ipv4.addresses 192.168.1.100/24
nmcli connection modify "NetworkName" ipv4.gateway 192.168.1.1
nmcli connection modify "NetworkName" ipv4.dns "8.8.8.8,8.8.4.4"

# Set connection to auto-connect
nmcli connection modify "NetworkName" connection.autoconnect yes

# Bring connection up/down
nmcli connection up "NetworkName"
nmcli connection down "NetworkName"
```

### WiFi Hotspot

```bash
# Create hotspot
nmcli device wifi hotspot ssid "OpenClaw-Hotspot" password "SecurePass123"

# Modify hotspot
nmcli connection modify "Hotspot" wifi.band bg
nmcli connection modify "Hotspot" ipv4.method shared
```

### Network Information

```bash
# Get current IP address
nmcli -g GENERAL.IP4.ADDRESS device show wlan0

# Get DNS servers
nmcli -g IP4.DNS device show wlan0

# Get gateway
nmcli -g IP4.GATEWAY device show wlan0

# Show all device details
nmcli device show
```

### Voice Command Examples for HAL

```python
# HAL skill: Connect to WiFi
async def connect_wifi(network_name, password=None):
    if password:
        cmd = f'nmcli device wifi connect "{network_name}" password "{password}"'
    else:
        cmd = f'nmcli device wifi connect "{network_name}"'
    
    result = await exec_command(cmd)
    return f"Connected to {network_name}" if result.success else "Failed to connect"

# HAL skill: List available networks
async def list_wifi_networks():
    cmd = 'nmcli -t -f SSID,SIGNAL,BARS device wifi list | head -10'
    networks = await exec_command(cmd)
    return f"Found networks: {networks.output}"

# HAL skill: Toggle WiFi
async def toggle_wifi(enable=True):
    cmd = 'nmcli radio wifi on' if enable else 'nmcli radio wifi off'
    await exec_command(cmd)
    return "WiFi enabled" if enable else "WiFi disabled"
```

### Troubleshooting

```bash
# Restart NetworkManager
sudo systemctl restart NetworkManager

# Check WiFi adapter status
nmcli radio wifi

# Enable WiFi if disabled
nmcli radio wifi on

# Forget all networks and reconnect
nmcli connection delete "NetworkName"
nmcli device wifi rescan
```

---

## Bluetooth Control

### bluetoothctl Interactive Tool

**Primary tool for Bluetooth management.**

### Basic Commands

```bash
# Start bluetoothctl interactive mode
bluetoothctl

# Once inside bluetoothctl:
[bluetooth]# help
[bluetooth]# quit
```

### One-Line Commands

```bash
# Check Bluetooth status
bluetoothctl show

# List available adapters
bluetoothctl list

# Check if Bluetooth is powered
bluetoothctl show | grep Powered

# Turn Bluetooth on/off
bluetoothctl power on
bluetoothctl power off
```

### Device Discovery

```bash
# Start scanning
bluetoothctl scan on

# Stop scanning
bluetoothctl scan off

# List discovered devices
bluetoothctl devices

# Get device info
bluetoothctl info AA:BB:CC:DD:EE:FF
```

### Pairing Devices

```bash
# Pair with device
bluetoothctl pair AA:BB:CC:DD:EE:FF

# Trust device (auto-connect)
bluetoothctl trust AA:BB:CC:DD:EE:FF

# Connect to device
bluetoothctl connect AA:BB:CC:DD:EE:FF

# Disconnect device
bluetoothctl disconnect AA:BB:CC:DD:EE:FF

# Remove device
bluetoothctl remove AA:BB:CC:DD:EE:FF
```

### Automated Script Example

```bash
#!/bin/bash
# Auto-connect to known device

DEVICE_MAC="AA:BB:CC:DD:EE:FF"

bluetoothctl << EOF
power on
connect $DEVICE_MAC
quit
EOF
```

### Voice Command Examples for HAL

```python
# HAL skill: Enable Bluetooth
async def enable_bluetooth():
    cmd = 'bluetoothctl power on'
    await exec_command(cmd)
    return "Bluetooth enabled"

# HAL skill: Scan for devices
async def scan_bluetooth_devices(duration=10):
    # Start scan
    await exec_command('bluetoothctl scan on')
    await asyncio.sleep(duration)
    # Stop scan and get results
    await exec_command('bluetoothctl scan off')
    devices = await exec_command('bluetoothctl devices')
    return f"Found devices: {devices.output}"

# HAL skill: Connect to Bluetooth device
async def connect_bluetooth(device_mac):
    commands = f'''
    bluetoothctl << EOF
    power on
    connect {device_mac}
    quit
    EOF
    '''
    result = await exec_command(commands)
    return "Connected" if result.success else "Connection failed"
```

### Troubleshooting

```bash
# Restart Bluetooth service
sudo systemctl restart bluetooth

# Check Bluetooth service status
systemctl status bluetooth

# Unblock Bluetooth (if blocked by rfkill)
rfkill unblock bluetooth
rfkill list

# Check for hardware issues
dmesg | grep -i bluetooth
```

---

## Display & Brightness

### brightnessctl

**Primary tool for brightness control.**

### Installation

```bash
sudo apt install brightnessctl
```

### Basic Commands

```bash
# List brightness devices
brightnessctl --list

# Get current brightness
brightnessctl get

# Get max brightness
brightnessctl max

# Get brightness info
brightnessctl info
```

### Adjust Brightness

```bash
# Set brightness to specific value
brightnessctl set 50%

# Increase brightness
brightnessctl set +10%

# Decrease brightness
brightnessctl set 10%-

# Set absolute value (0-255 for most devices)
brightnessctl set 128

# Set for specific device
brightnessctl -d intel_backlight set 50%
```

### xrandr (Alternative)

```bash
# List displays
xrandr

# Set brightness for display
xrandr --output HDMI-1 --brightness 0.8

# Set resolution
xrandr --output HDMI-1 --mode 1920x1080

# Set rotation
xrandr --output HDMI-1 --rotate left
```

### Voice Command Examples for HAL

```python
# HAL skill: Set brightness
async def set_brightness(percent):
    cmd = f'brightnessctl set {percent}%'
    await exec_command(cmd)
    return f"Brightness set to {percent}%"

# HAL skill: Increase brightness
async def brightness_up(increment=10):
    cmd = f'brightnessctl set +{increment}%'
    await exec_command(cmd)
    return f"Brightness increased by {increment}%"

# HAL skill: Decrease brightness
async def brightness_down(decrement=10):
    cmd = f'brightnessctl set {decrement}-%'
    await exec_command(cmd)
    return f"Brightness decreased by {decrement}%"

# HAL skill: Get current brightness
async def get_brightness():
    result = await exec_command('brightnessctl get')
    max_result = await exec_command('brightnessctl max')
    percent = int(result.output) / int(max_result.output) * 100
    return f"Brightness is at {percent:.0f}%"
```

### Troubleshooting

```bash
# Check if brightness control is available
ls /sys/class/backlight/

# Manually set brightness (if brightnessctl fails)
echo 128 | sudo tee /sys/class/backlight/intel_backlight/brightness

# Check permissions
ls -la /sys/class/backlight/
```

---

## Application Launching

### xdg-open

**Open files/URLs with default applications.**

```bash
# Open URL in default browser
xdg-open https://openclaw.io

# Open file with default application
xdg-open /home/user/document.pdf

# Open directory in file manager
xdg-open /home/user/Downloads

# Open email client
xdg-open mailto:user@example.com
```

### gtk-launch

**Launch applications by .desktop file name.**

```bash
# Launch Firefox
gtk-launch firefox.desktop

# Launch Terminal
gtk-launch gnome-terminal.desktop

# Launch Settings
gtk-launch cinnamon-settings.desktop

# List available applications
ls /usr/share/applications/*.desktop
```

### gnome-open (Legacy)

```bash
# Similar to xdg-open (older systems)
gnome-open https://example.com
```

### Direct Execution

```bash
# Launch with arguments
firefox https://openclaw.io
gnome-terminal -- bash -c "echo Hello; exec bash"

# Launch in background
vlc /path/to/video.mp4 &
disown
```

### Voice Command Examples for HAL

```python
# HAL skill: Open website
async def open_website(url):
    if not url.startswith('http'):
        url = f'https://{url}'
    cmd = f'xdg-open {url}'
    await exec_command(cmd)
    return f"Opening {url}"

# HAL skill: Launch application
async def launch_app(app_name):
    # Map common names to .desktop files
    app_map = {
        'firefox': 'firefox.desktop',
        'terminal': 'gnome-terminal.desktop',
        'settings': 'cinnamon-settings.desktop',
        'files': 'nemo.desktop',
    }
    desktop_file = app_map.get(app_name.lower(), f'{app_name}.desktop')
    cmd = f'gtk-launch {desktop_file}'
    result = await exec_command(cmd)
    return f"Launching {app_name}" if result.success else f"Could not find {app_name}"

# HAL skill: Open file
async def open_file(file_path):
    cmd = f'xdg-open {file_path}'
    await exec_command(cmd)
    return f"Opening {file_path}"
```

---

## File System Operations

### find

**Search for files by name, type, date, etc.**

```bash
# Find file by name
find /home/user -name "document.pdf"

# Find files by extension
find /home/user -name "*.pdf"

# Find directories
find /home/user -type d -name "Projects"

# Find files modified recently
find /home/user -type f -mtime -7

# Find large files (>100MB)
find /home/user -type f -size +100M

# Find and execute command
find /home/user -name "*.log" -exec rm {} \;

# Case-insensitive search
find /home/user -iname "DOCUMENT*"
```

### locate

**Fast file search using database (updatedb).**

```bash
# Update database (requires sudo)
sudo updatedb

# Search for file
locate document.pdf

# Case-insensitive
locate -i document

# Count results
locate -c pdf

# Limit results
locate -n 10 pdf

# Search only existing files
locate -e document.pdf
```

### grep

**Search file contents.**

```bash
# Search for text in files
grep -r "search term" /home/user/Documents

# Case-insensitive
grep -ri "search term" /home/user

# Show line numbers
grep -rn "search term" /home/user

# Search specific file type
grep -r --include="*.txt" "search term" /home/user

# Invert match (exclude)
grep -rv "exclude term" /home/user
```

### Voice Command Examples for HAL

```python
# HAL skill: Find file
async def find_file(filename, search_path="/home/user"):
    cmd = f'find {search_path} -name "*{filename}*" 2>/dev/null | head -10'
    result = await exec_command(cmd)
    if result.output.strip():
        return f"Found: {result.output.strip()}"
    return "File not found"

# HAL skill: Search file contents
async def search_files(text, search_path="/home/user"):
    cmd = f'grep -rl "{text}" {search_path} 2>/dev/null | head -10'
    result = await exec_command(cmd)
    if result.output.strip():
        return f"Found in files: {result.output.strip()}"
    return "Text not found in any files"

# HAL skill: List recent files
async def list_recent_files(days=7):
    cmd = f'find /home/user -type f -mtime -{days} | head -20'
    result = await exec_command(cmd)
    return f"Recent files: {result.output.strip()}"
```

---

## System Notifications

### notify-send

**Send desktop notifications.**

```bash
# Basic notification
notify-send "Title" "Message body"

# With urgency (low, normal, critical)
notify-send -u critical "Alert" "Critical error occurred"

# With icon
notify-send -i dialog-information "Info" "System update available"

# With timeout (milliseconds)
notify-send -t 5000 "Title" "Message"

# Multiple actions
notify-send -a "OpenClaw" "Command" "Processing complete"
```

### Read Notifications (Advanced)

**Monitor D-Bus for notifications.**

```bash
# Install dbus monitoring tools
sudo apt install dbus-tools

# Monitor notification bus
dbus-monitor "interface='org.freedesktop.Notifications'"

# Or use Python script
python3 << 'EOF'
from dbus import Bus, Interface
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

def notification_received(bus, message):
    print(f"Notification: {message}")
    return True

DBusGMainLoop(set_as_default=True)
bus = Bus(session_bus=True)
bus.add_signal_receiver(notification_received, 
                       dbus_interface='org.freedesktop.Notifications',
                       signal_name='NotificationClosed')
GLib.MainLoop().run()
EOF
```

### Voice Command Examples for HAL

```python
# HAL skill: Send notification
async def send_notification(title, message, urgency="normal"):
    cmd = f'notify-send -u {urgency} "{title}" "{message}"'
    await exec_command(cmd)
    return "Notification sent"

# HAL skill: Send notification with icon
async def notify_with_icon(title, message, icon="dialog-information"):
    cmd = f'notify-send -i {icon} "{title}" "{message}"'
    await exec_command(cmd)
    return "Notification sent"

# HAL skill: Critical alert
async def critical_alert(title, message):
    cmd = f'notify-send -u critical -t 10000 "{title}" "{message}"'
    await exec_command(cmd)
    return "Critical alert sent"
```

---

## Audio Control

### pactl (PulseAudio/PipeWire Control)

```bash
# List sinks (output devices)
pactl list short sinks

# List sources (input devices)
pactl list short sources

# Get default sink
pactl get-default-sink

# Get default source
pactl get-default-source

# Set volume
pactl set-sink-volume @DEFAULT_SINK@ 50%

# Mute/unmute
pactl set-sink-mute @DEFAULT_SINK@ toggle
pactl set-sink-mute @DEFAULT_SINK@ 1
pactl set-sink-mute @DEFAULT_SINK@ 0

# Move application to different sink
pactl move-sink-input <application_id> <sink_name>
```

### pw-cli (PipeWire CLI)

```bash
# List objects
pw-cli list-objects

# List nodes (streams)
pw-cli list-objects | grep -A 5 "Audio"

# Monitor activity
pw-top

# Link nodes
pw-link <output_node> <input_node>
```

### Voice Command Examples for HAL

```python
# HAL skill: Set volume
async def set_volume(percent):
    cmd = f'pactl set-sink-volume @DEFAULT_SINK@ {percent}%'
    await exec_command(cmd)
    return f"Volume set to {percent}%"

# HAL skill: Mute audio
async def mute_audio():
    cmd = 'pactl set-sink-mute @DEFAULT_SINK@ 1'
    await exec_command(cmd)
    return "Audio muted"

# HAL skill: Unmute audio
async def unmute_audio():
    cmd = 'pactl set-sink-mute @DEFAULT_SINK@ 0'
    await exec_command(cmd)
    return "Audio unmuted"

# HAL skill: Get current volume
async def get_volume():
    result = await exec_command('pactl get-sink-volume @DEFAULT_SINK@ | head -1')
    # Parse output to extract percentage
    return f"Volume is at {volume}%"
```

---

## System Information

### Basic Commands

```bash
# System overview
neofetch
fastfetch

# OS information
cat /etc/os-release
lsb_release -a

# Kernel version
uname -r
uname -a

# Hardware information
lscpu
lsblk
lspci
lsusb

# Memory usage
free -h
cat /proc/meminfo

# Disk usage
df -h
du -sh /home/*
```

### Voice Command Examples for HAL

```python
# HAL skill: System info
async def system_info():
    result = await exec_command('neofetch --stdout')
    return result.output

# HAL skill: Battery status
async def battery_status():
    result = await exec_command('upower -i /org/freedesktop/UPower/devices/battery_BAT0')
    # Parse battery percentage and status
    return f"Battery: {percent}%, {status}"

# HAL skill: Disk usage
async def disk_usage():
    result = await exec_command('df -h / /home')
    return f"Disk usage:\n{result.output}"
```

---

## Power Management

### systemctl

```bash
# Shutdown
sudo systemctl poweroff

# Reboot
sudo systemctl reboot

# Suspend
sudo systemctl suspend

# Hibernate
sudo systemctl hibernate
```

### UPower (Battery)

```bash
# List power devices
upower -e

# Get battery info
upower -i /org/freedesktop/UPower/devices/battery_BAT0

# Monitor battery
upower --monitor
```

### Voice Command Examples for HAL

```python
# HAL skill: Shutdown system
async def shutdown():
    cmd = 'sudo systemctl poweroff'
    await exec_command(cmd)
    return "Shutting down"

# HAL skill: Reboot system
async def reboot():
    cmd = 'sudo systemctl reboot'
    await exec_command(cmd)
    return "Rebooting"

# HAL skill: Check battery
async def check_battery():
    result = await exec_command('upower -i /org/freedesktop/UPower/devices/battery_BAT0')
    # Parse percentage and time remaining
    return f"Battery at {percent}%, {time_remaining} remaining"
```

---

## Troubleshooting

### Issue: Commands Not Found

**Solutions:**
1. Install missing packages: `sudo apt install network-manager bluez brightnessctl`
2. Check PATH: `echo $PATH`
3. Use full path: `/usr/bin/nmcli`

### Issue: Permission Denied

**Solutions:**
1. Use sudo where required
2. Add user to appropriate groups: `sudo usermod -aG network,bluetooth,audio openclaw`
3. Configure sudoers for specific commands

### Issue: Commands Hang

**Solutions:**
1. Add timeout: `timeout 5 nmcli device wifi list`
2. Check service status: `systemctl status NetworkManager`
3. Restart services: `sudo systemctl restart bluetooth`

---

## References

### Official Documentation

- **nmcli:** https://networkmanager.pages.freedesktop.org/NetworkManager/NetworkManager/nmcli.html
- **bluetoothctl:** https://manpages.ubuntu.com/manpages/oracular/man1/bluetoothctl.1.html
- **brightnessctl:** https://github.com/Hummer12007/brightnessctl
- **notify-send:** https://manpages.ubuntu.com/manpages/resolute/en/man1/notify-send.1.html

### Tutorials

- **NetworkManager CLI:** https://linuxhint.com/connect-wifi-network-command-line-linux-networkmanager
- **Bluetooth CLI:** https://oneuptime.com/blog/post/2026-03-02-pair-bluetooth-devices-command-line-ubuntu/view
- **File Search:** https://thelinuxcode.com/find-files-in-linux-using-command-line/

---

**Document Version:** 1.0  
**Author:** OpenClaw CTO  
**License:** CC BY-SA 4.0
