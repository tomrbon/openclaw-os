# OpenClaw OS - Technical Documentation

**Build a custom Ubuntu-based Linux distribution with OpenClaw integrated as the primary user interface.**

---

## Project Overview

**OpenClaw OS** is a custom Ubuntu Cinnamon Remix 24.04.4 LTS derivative where HAL 9000 (OpenClaw) serves as the system's primary voice interface. The OS provides:

- 🎤 **Always-listening voice control** with wake word detection
- 🖥️ **Cinnamon desktop integration** with system tray applets
- 🔧 **Full system control** via voice commands
- 🚀 **Optimized boot experience** with custom Plymouth theme
- 📦 **Pre-configured packages** for voice processing

---

## Quick Start

### Prerequisites

- **Host OS:** Ubuntu 18.04.5+ (Ubuntu 24.04 recommended)
- **RAM:** 8 GB minimum (16 GB recommended)
- **Disk Space:** 50 GB free
- **CPU:** Quad-core processor

### Build Process

```bash
# Navigate to project directory
cd /path/to/openclaw-os

# Check prerequisites
./BUILD_SCRIPT.sh check

# Download base ISO
./BUILD_SCRIPT.sh download

# Prepare OpenClaw packages
./BUILD_SCRIPT.sh prepare

# Build ISO (requires Cubic GUI)
./BUILD_SCRIPT.sh build-cubic

# Test in VM
./BUILD_SCRIPT.sh test

# Create bootable USB
./BUILD_SCRIPT.sh create-usb /dev/sdX
```

---

## Documentation

### 1. [ISO_CUSTOMIZATION.md](./ISO_CUSTOMIZATION.md)

Complete guide to customizing Ubuntu ISOs using Cubic (Custom Ubuntu ISO Creator).

**Topics covered:**
- Installing and using Cubic
- Adding packages to ISO
- Setting default autostart applications
- Customizing Plymouth boot screen
- Troubleshooting ISO build issues

**Key tools:** Cubic, squashfs-tools, xorriso, Plymouth

---

### 2. [SYSTEM_INTEGRATION.md](./SYSTEM_INTEGRATION.md)

Systemd services, desktop autostart, and Cinnamon integration.

**Topics covered:**
- Creating systemd services for OpenClaw
- Desktop autostart entries (.desktop files)
- Cinnamon desktop integration
- Building system tray applets
- User session management

**Key tools:** systemd, .desktop files, Cinnamon applets, D-Bus

---

### 3. [VOICE_SYSTEM.md](./VOICE_SYSTEM.md)

Wake word detection, speech-to-text, TTS, and audio routing.

**Topics covered:**
- Porcupine wake word detection
- Whisper.cpp speech-to-text
- XTTSv2 text-to-speech integration
- PipeWire audio routing
- Voice processing pipeline optimization

**Key tools:** Porcupine, Whisper.cpp, Coqui TTS, PipeWire

---

### 4. [SYSTEM_CONTROL_SKILLS.md](./SYSTEM_CONTROL_SKILLS.md)

CLI commands for HAL 9000 to control system functions.

**Topics covered:**
- WiFi control (nmcli)
- Bluetooth control (bluetoothctl)
- Display brightness (brightnessctl)
- Application launching (xdg-open, gtk-launch)
- File system operations (find, locate, grep)
- System notifications (notify-send)
- Audio control (pactl, pw-cli)

**Key tools:** nmcli, bluetoothctl, brightnessctl, xdg-open, pactl

---

### 5. [BUILD_SCRIPT.sh](./BUILD_SCRIPT.sh)

Automated build script for creating the custom ISO.

**Commands:**
- `check` - Verify prerequisites
- `download` - Download Ubuntu Cinnamon ISO
- `prepare` - Prepare OpenClaw packages
- `build-cubic` - Build ISO using Cubic (recommended)
- `build-manual` - Build ISO manually (advanced)
- `test` - Test ISO in QEMU VM
- `create-usb` - Create bootable USB
- `all` - Complete automated build

---

## Architecture

### System Components

```
┌─────────────────────────────────────────────────────────┐
│                  OpenClaw OS                             │
│                                                          │
│  ┌──────────────────────────────────────────────────┐   │
│  │              Cinnamon Desktop                     │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐       │   │
│  │  │ OpenClaw │  │ System   │  │ Desktop  │       │   │
│  │  │  Applet  │  │  Tray    │  │  Apps    │       │   │
│  │  └──────────┘  └──────────┘  └──────────┘       │   │
│  └──────────────────────────────────────────────────┘   │
│                          │                               │
│  ┌──────────────────────────────────────────────────┐   │
│  │              Voice Processing                     │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐       │   │
│  │  │   Wake   │  │   STT    │  │   TTS    │       │   │
│  │  │  Word    │──▶│ (Whisper)│──▶│ (XTTSv2) │       │   │
│  │  │ (Porcupine)│          │          │       │   │
│  │  └──────────┘  └──────────┘  └──────────┘       │   │
│  └──────────────────────────────────────────────────┘   │
│                          │                               │
│  ┌──────────────────────────────────────────────────┐   │
│  │              System Services                      │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐       │   │
│  │  │ OpenClaw │  │  Audio   │  │  Network │       │   │
│  │  │  Core    │  │ (PipeWire)│  │ Manager  │       │   │
│  │  └──────────┘  └──────────┘  └──────────┘       │   │
│  └──────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

### Voice Command Flow

```
User speaks "HAL, turn on the lights"
         │
         ▼
┌─────────────────┐
│ Wake Word       │ Porcupine detects "HAL"
│ Detection       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Speech-to-Text  │ Whisper.cpp transcribes
│ (Whisper.cpp)   │ "turn on the lights"
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ HAL 9000        │ Process intent, generate
│ Processing      │ response
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Text-to-Speech  │ XTTSv2 generates audio
│ (XTTSv2)        │
└────────┬────────┘
         │
         ▼
    Audio output through speakers
```

---

## System Requirements

### Minimum

- **CPU:** Dual-core 2.0 GHz
- **RAM:** 4 GB
- **Storage:** 25 GB
- **Audio:** Microphone and speakers

### Recommended

- **CPU:** Quad-core 3.0 GHz+
- **RAM:** 8-16 GB
- **Storage:** 50 GB SSD
- **Audio:** USB microphone, quality speakers
- **Network:** WiFi or Ethernet

### Voice Processing Performance

| Component | Model | CPU Usage | RAM | Latency |
|-----------|-------|-----------|-----|---------|
| **Wake Word** | Porcupine | 2-5% | 50 MB | <100ms |
| **STT** | Whisper base | 20-40% | 440 MB | 1-3s |
| **STT** | Whisper small | 40-60% | 880 MB | 500ms-1s |
| **TTS** | XTTSv2 | 30-50% | 2 GB | 500ms-2s |

---

## Development Timeline

### Week 1-2: Foundation
- [x] Research ISO customization tools
- [x] Document ISO customization process
- [x] Document system integration
- [ ] Test Cubic with Ubuntu Cinnamon 24.04.4
- [ ] Create base customization scripts

### Week 3-4: Voice Integration
- [x] Document voice system components
- [x] Document system control commands
- [ ] Integrate Porcupine wake word detection
- [ ] Integrate Whisper.cpp STT
- [ ] Test XTTSv2 TTS integration
- [ ] Configure PipeWire audio routing

### Week 5-6: Desktop Integration
- [ ] Create Cinnamon system tray applet
- [ ] Build Cinnamon settings module
- [ ] Configure autostart entries
- [ ] Create Plymouth boot theme
- [ ] Test systemd services

### Week 7-8: Testing & Refinement
- [ ] Build first alpha ISO
- [ ] Test in VM (VirtualBox/QEMU)
- [ ] Test on physical hardware
- [ ] Optimize performance
- [ ] Fix bugs and issues
- [ ] Create release candidate

---

## File Structure

```
openclaw-os/
├── README.md                      # This file
├── ISO_CUSTOMIZATION.md           # ISO customization guide
├── SYSTEM_INTEGRATION.md          # Systemd, autostart, desktop
├── VOICE_SYSTEM.md                # Wake word, STT, TTS, audio
├── SYSTEM_CONTROL_SKILLS.md       # CLI commands for system control
├── BUILD_SCRIPT.sh                # Automated build script
├── customization/
│   ├── chroot-setup.sh           # Cubic chroot customization
│   └── plymouth-theme.sh         # Boot theme customization
└── packages/
    └── (OpenClaw .deb files)     # OpenClaw packages
```

---

## Testing Checklist

### ISO Build
- [ ] Cubic installs successfully
- [ ] Base ISO downloads and verifies
- [ ] Customization scripts execute without errors
- [ ] ISO builds without errors
- [ ] ISO checksum is valid

### Boot Experience
- [ ] Plymouth theme displays correctly
- [ ] System boots to Cinnamon desktop
- [ ] OpenClaw autostarts on login
- [ ] No error messages in logs

### Voice System
- [ ] Wake word detection works
- [ ] Speech-to-text transcribes accurately
- [ ] TTS output is clear and natural
- [ ] Audio routing works correctly

### System Control
- [ ] WiFi commands work (nmcli)
- [ ] Bluetooth commands work (bluetoothctl)
- [ ] Brightness control works
- [ ] Application launching works
- [ ] File search works
- [ ] Notifications display correctly

### Integration
- [ ] System tray applet appears
- [ ] Cinnamon settings module loads
- [ ] Systemd service starts on boot
- [ ] Autostart entries work

---

## Troubleshooting

### Common Issues

**ISO won't boot:**
- Verify ISO checksum
- Test in VM first
- Check boot mode (UEFI vs Legacy)

**Packages missing after boot:**
- Verify installation in chroot: `dpkg -l | grep package`
- Don't run `apt clean` before verifying
- Rebuild with different compression

**Wake word not detecting:**
- Check microphone permissions
- Verify sample rate (16kHz required)
- Reduce background noise

**High CPU usage:**
- Use smaller Whisper model (tiny/base)
- Limit threads: `whisper -t 2`
- Check for runaway processes

See individual documentation files for detailed troubleshooting.

---

## Resources

### Official Documentation

- **Cubic:** https://github.com/PJ-Singh-001/Cubic
- **Ubuntu Cinnamon:** https://ubuntucinnamon.org/
- **Porcupine:** https://picovoice.ai/docs/porcupine/
- **Whisper.cpp:** https://github.com/ggerganov/whisper.cpp
- **PipeWire:** https://docs.pipewire.org/

### Community Support

- **AskUbuntu:** https://askubuntu.com/
- **Ubuntu Cinnamon Discord:** https://discord.gg/ubuntucinnamon
- **Cubic GitHub Issues:** https://github.com/PJ-Singh-001/Cubic/issues

---

## Contributing

This is an OpenClaw project. Contributions welcome!

### How to Help

1. Test build scripts on your hardware
2. Report bugs and issues
3. Improve documentation
4. Create Cinnamon applets
5. Optimize voice processing pipeline

---

## License

**Documentation:** CC BY-SA 4.0  
**Build Scripts:** MIT License  
**OpenClaw:** See https://github.com/openclaw/openclaw/LICENSE

---

## Contact

**Project Lead:** OpenClaw CTO  
**Email:** cto@openclaw.io  
**GitHub:** https://github.com/openclaw/openclaw-os

---

**Last Updated:** March 10, 2026  
**Version:** 1.0.0-alpha
