# Ubuntu ISO Customization Guide for OpenClaw OS

**Base Distribution:** Ubuntu Cinnamon Remix 24.04.4 LTS (Noble Numbat)  
**Target:** Custom ISO with OpenClaw integrated as the primary user interface  
**Last Updated:** March 10, 2026

---

## Table of Contents

1. [Overview](#overview)
2. [Recommended Tools](#recommended-tools)
3. [Prerequisites](#prerequisites)
4. [Step-by-Step ISO Customization with Cubic](#step-by-step-iso-customization-with-cubic)
5. [Adding Packages to ISO](#adding-packages-to-iso)
6. [Setting Default Autostart Applications](#setting-default-autostart-applications)
7. [Customizing Plymouth Boot Screen](#customizing-plymouth-boot-screen)
8. [Troubleshooting](#troubleshooting)
9. [References](#references)

---

## Overview

Creating a custom Ubuntu-based distribution requires remastering the official ISO to include pre-installed packages, custom configurations, and branded boot experiences. This guide focuses on **Cubic (Custom Ubuntu ISO Creator)**, the most beginner-friendly and actively maintained tool for Ubuntu ISO customization.

### Why Cubic?

| Feature | Cubic | UCK | Customizer | ArchISO |
|---------|-------|-----|------------|---------|
| GUI Support | ✅ Full GUI | ⚠️ CLI + partial | ❌ Deprecated | ❌ CLI only |
| Base OS | Ubuntu/Debian | Ubuntu | Ubuntu | Arch |
| Chroot Editing | ✅ Built-in | ✅ Shell | ✅ Yes | ✅ Yes |
| Bootloader Editing | ✅ Easy GUI | ⚠️ Manual | ⚠️ Partial | ✅ Manual |
| Beginner Friendly | ⭐⭐⭐⭐⭐ | ⭐⭐ | ⭐ | ⭐ |
| Active Maintenance | ✅ Yes | ⚠️ Limited | ❌ No | ✅ Yes |

**Recommendation:** Use Cubic for OpenClaw OS development.

---

## Recommended Tools

### Primary Tool: Cubic (Custom Ubuntu ISO Creator)

- **GitHub:** https://github.com/PJ-Singh-001/Cubic
- **Documentation:** https://github.com/PJ-Singh-001/Cubic/wiki
- **Supported Base:** Ubuntu 18.04.5+ and Debian 11+
- **Target ISOs:** All Ubuntu versions from 14.04+, most Ubuntu derivatives

### Alternative Tools (for reference)

- **Penguin's Eggs:** Multi-distro remaster (Debian/Arch/Devuan)
- **Ubuntu Customization Kit (UCK):** Legacy tool, limited maintenance
- **Manual remastering:** Advanced users only (extract → modify → rebuild)

---

## Prerequisites

### System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| Host OS | Ubuntu 18.04.5+ | Ubuntu 24.04 LTS |
| RAM | 4 GB | 8 GB+ |
| Disk Space | 20 GB free | 50 GB+ free |
| CPU | Dual-core | Quad-core+ |
| Base ISO | ~3-5 GB | ~3-5 GB |

### Required Packages

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Cubic dependencies
sudo apt-add-repository universe
sudo apt-add-repository ppa:cubic-wizard/release
sudo apt update
sudo apt install --no-install-recommends cubic -y

# Additional tools for ISO manipulation
sudo apt install -y \
    squashfs-tools \
    genisoimage \
    xorriso \
    grub-pc-bin \
    grub-efi-amd64-bin \
    mtools
```

### Download Base ISO

**Ubuntu Cinnamon Remix 24.04.4 LTS:**
- **Official Download:** https://cdimage.ubuntu.com/ubuntucinnamon/releases/24.04/release/
- **File:** `ubuntucinnamon-24.04.4-desktop-amd64.iso`
- **Size:** ~3.5 GB
- **SHA256:** Verify checksum from official release page

```bash
# Download and verify
cd ~/Downloads
wget https://cdimage.ubuntu.com/ubuntucinnamon/releases/24.04/release/ubuntucinnamon-24.04.4-desktop-amd64.iso
wget https://cdimage.ubuntu.com/ubuntucinnamon/releases/24.04/release/SHA256SUMS
sha256sum -c SHA256SUMS --ignore-missing
```

---

## Step-by-Step ISO Customization with Cubic

### Step 1: Launch Cubic

```bash
# Launch from terminal
cubic

# Or find in Applications menu → Cubic
```

### Step 2: Create New Project

1. **Start Page:**
   - Click "Next" to create a new project
   - Choose a project directory (e.g., `~/cubic/openclaw-os`)
   - Cubic will create necessary subdirectories

2. **Select Base ISO:**
   - Browse to your downloaded Ubuntu Cinnamon ISO
   - Click "Next"
   - Cubic extracts the ISO (takes 2-5 minutes)

### Step 3: Enter Chroot Environment

1. **Terminal Page Opens:**
   - You're now in a chroot environment inside the ISO filesystem
   - All commands affect the live system that will boot from the ISO
   - Root access is automatic (no sudo needed)

2. **Initial Setup:**
   ```bash
   # Update package lists inside chroot
   apt update
   
   # Upgrade existing packages (optional, increases ISO size)
   apt upgrade -y
   
   # Clean package cache to reduce ISO size
   apt clean
   rm -rf /var/cache/apt/archives/*
   ```

### Step 4: Customize the System

See [Adding Packages to ISO](#adding-packages-to-iso) for detailed instructions.

### Step 5: Configure Boot Options

1. **Options Page → Boot Tab:**
   - Modify boot menu title (e.g., "OpenClaw OS 1.0")
   - Set default boot timeout
   - Configure kernel parameters if needed

2. **Options Page → Preseed Tab:**
   - Configure automated installation options
   - Set default user, timezone, keyboard layout
   - Enable/disable auto-login

### Step 6: Compression Settings

1. **Compression Page:**
   - Choose compression algorithm:
     - `gzip` - Fast, larger ISO
     - `xz` - Slower, smaller ISO (recommended)
     - `lz4` - Very fast, medium compression
   - Compression level: 6-9 for xz (balance speed/size)

### Step 7: Generate ISO

1. **Generate Page:**
   - Review settings
   - Click "Generate"
   - Wait for ISO creation (5-15 minutes depending on compression)

2. **Output:**
   - Custom ISO saved to project directory
   - Expected size: 4-6 GB (with OpenClaw and dependencies)

### Step 8: Test the ISO

```bash
# Create bootable USB (replace /dev/sdX with your USB device)
sudo dd if=~/cubic/openclaw-os/openclaw-os-*.iso of=/dev/sdX bs=4M status=progress

# OR use balenaEtcher (GUI tool)
# Download: https://www.balena.io/etcher/
```

---

## Adding Packages to ISO

### Method 1: Interactive Installation (Recommended)

Inside the Cubic chroot terminal:

```bash
# Update package lists
apt update

# Install OpenClaw and dependencies
apt install -y openclaw

# Install additional tools
apt install -y \
    python3-pip \
    python3-venv \
    nodejs \
    npm \
    git \
    curl \
    wget \
    htop \
    neofetch \
    vim \
    pulseaudio-utils \
    pavucontrol \
    network-manager \
    bluez \
    brightnessctl

# Install voice system dependencies
apt install -y \
    portaudio19-dev \
    libasound2-dev \
    libfftw3-dev \
    sox \
    libsox-fmt-all

# Clean up
apt clean
rm -rf /var/cache/apt/archives/*
```

### Method 2: Install from Local .deb Files

```bash
# Copy .deb files to chroot environment
# In Cubic GUI, use "File" → "Copy to chroot"

# Install inside chroot
dpkg -i /path/to/package.deb
apt install -f -y  # Fix dependencies
```

### Method 3: Add Custom Repositories

```bash
# Add repository key
wget -qO - https://example.com/key.gpg | apt-key add -

# Add repository
echo "deb https://example.com/repo $(lsb_release -cs) main" > /etc/apt/sources.list.d/example.list

# Update and install
apt update
apt install -y package-name
```

### Important Notes

⚠️ **Packages Missing in Final ISO?**  
Some users report packages installed via apt in Cubic don't appear in the final ISO. This is typically caused by:

1. **Package cache not included in squashfs**
   - Solution: Ensure packages are fully installed (not just downloaded)
   - Verify: `dpkg -l | grep package-name`

2. **Clean command removed packages**
   - Don't run `apt clean` before verifying installations
   - Clean only after all packages are confirmed installed

3. **Dependencies not resolved**
   - Always run `apt install -f` after manual .deb installations

---

## Setting Default Autostart Applications

### For Live Session (ISO Boot)

#### Method 1: Modify Live Session Autostart

Inside Cubic chroot:

```bash
# Create autostart directory for live user
mkdir -p /etc/xdg/autostart

# Create custom autostart entry for OpenClaw
cat > /etc/xdg/autostart/openclaw.desktop << 'EOF'
[Desktop Entry]
Type=Application
Name=OpenClaw
Comment=OpenClaw Voice Assistant
Exec=/usr/bin/openclaw start
X-GNOME-Autostart-enabled=true
Hidden=false
NoDisplay=false
X-GNOME-Autostart-Delay=5
EOF

# Make it executable
chmod +x /etc/xdg/autostart/openclaw.desktop
```

#### Method 2: Modify User Skeleton

```bash
# Copy autostart to skeleton directory (new users)
mkdir -p /etc/skel/.config/autostart
cp /etc/xdg/autostart/openclaw.desktop /etc/skel/.config/autostart/

# For existing live user
mkdir -p /home/ubuntu/.config/autostart
cp /etc/xdg/autostart/openclaw.desktop /home/ubuntu/.config/autostart/
chown -R ubuntu:ubuntu /home/ubuntu/.config/autostart
```

### For Installed System

After installation, autostart entries should be in:
- System-wide: `/etc/xdg/autostart/`
- User-specific: `~/.config/autostart/`

---

## Customizing Plymouth Boot Screen

### Overview

Plymouth handles the boot splash screen in Ubuntu. Customization includes:
- Boot animation theme
- Logo replacement
- Progress bar styling
- Shutdown animation

### Step 1: Install Plymouth Themes

#### Option A: Install from Repository

```bash
# Search available themes
apt search plymouth-theme

# Install popular themes
apt install -y \
    plymouth-theme-ubuntu-logo \
    plymouth-theme-ubuntu-text \
    plymouth-theme-spinner \
    plymouth-theme-fade-in \
    plymouth-theme-script
```

#### Option B: Install Custom Themes

```bash
# Download theme (example: Vortex Ubuntu)
cd /tmp
wget https://github.com/Example/vortex-ubuntu/archive/main.zip
unzip main.zip

# Install theme
cd vortex-ubuntu-main
chmod u+x install && ./install

# OR manually copy
sudo mv vortex-ubuntu /usr/share/plymouth/themes/
sudo chown -R root:root /usr/share/plymouth/themes/vortex-ubuntu
```

### Step 2: Create Custom Plymouth Theme

#### Theme Structure

```
/usr/share/plymouth/themes/openclaw-theme/
├── openclaw-theme.plymouth    # Theme configuration
├── openclaw-theme.script      # Animation script
├── background.png             # Background image (1920x1080)
├── logo.png                   # OpenClaw logo
├── bullet.png                 # Progress indicator
└── entry.png                  # Text entry box
```

#### Example Theme Configuration

Create `/usr/share/plymouth/themes/openclaw-theme/openclaw-theme.plymouth`:

```ini
[Plymouth Theme]
Name=OpenClaw Theme
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/openclaw-theme
ScriptFile=openclaw-theme.script
```

#### Example Animation Script

Create `/usr/share/plymouth/themes/openclaw-theme/openclaw-theme.script`:

```javascript
var root_image = Image("background.png");
var logo_image = Image("logo.png");
var bullet_image = Image("bullet.png");

function refresh_screen()
{
    var screen_width = Graphics.GetWidth();
    var screen_height = Graphics.GetHeight();
    
    // Draw background
    root_image.SetX(0);
    root_image.SetY(0);
    root_image.Draw();
    
    // Draw logo centered
    logo_image.SetX((screen_width - logo_image.GetWidth()) / 2);
    logo_image.SetY((screen_height - logo_image.GetHeight()) / 2);
    logo_image.Draw();
    
    // Draw progress indicator
    // ... (progress logic)
    
    Graphics.Flush();
}
```

### Step 3: Set Default Theme

```bash
# Install theme as alternative
sudo update-alternatives --install \
    /usr/share/plymouth/themes/default.plymouth \
    default.plymouth \
    /usr/share/plymouth/themes/openclaw-theme/openclaw-theme.plymouth \
    100

# Configure default theme (interactive)
sudo update-alternatives --config default.plymouth

# OR set directly (non-interactive)
sudo plymouth-set-default-theme openclaw-theme -R
```

### Step 4: Test Theme Without Reboot

```bash
# Start plymouth daemon
sudo plymouthd

# Show splash screen
sudo plymouth --show-splash

# Wait 5 seconds then quit
sleep 5
sudo plymouth --quit

# Check current theme
plymouth-set-default-theme --show
```

### Step 5: Update Initramfs

```bash
# Rebuild initramfs to include new theme
sudo update-initramfs -u

# Verify theme is included
lsinitramfs /boot/initrd.img-$(uname -r) | grep plymouth
```

### Recommended Image Sizes

| Asset | Resolution | Format | Notes |
|-------|------------|--------|-------|
| Background | 1920x1080 | PNG | Full HD, transparent OK |
| Logo | 512x512 | PNG | Centered on boot |
| Progress bar | 200x20 | PNG | Animated frames |
| Icons | 64x64 | PNG | Various states |

---

## Troubleshooting

### Issue: ISO Won't Boot

**Symptoms:** Black screen, boot loop, or error messages

**Solutions:**
1. Verify ISO checksum: `sha256sum openclaw-os.iso`
2. Test in VM first (VirtualBox/VMware)
3. Check boot mode (UEFI vs Legacy BIOS)
4. Verify bootloader configuration in Cubic Options → Boot

### Issue: Packages Missing After Boot

**Symptoms:** Installed packages not found in live session

**Solutions:**
1. Verify installation inside chroot: `dpkg -l | grep package-name`
2. Check squashfs compression didn't corrupt files
3. Ensure packages aren't in cache only: `apt list --installed`
4. Rebuild ISO with different compression (try gzip instead of xz)

### Issue: Plymouth Theme Not Showing

**Symptoms:** Default theme appears instead of custom theme

**Solutions:**
1. Verify theme is set: `plymouth-set-default-theme --show`
2. Rebuild initramfs: `sudo update-initramfs -u`
3. Check theme files permissions: `ls -la /usr/share/plymouth/themes/`
4. Test theme: `sudo plymouthd && sudo plymouth --show-splash`
5. Check logs: `journalctl -b | grep plymouth`

### Issue: Autostart Not Working

**Symptoms:** OpenClaw doesn't start automatically

**Solutions:**
1. Verify .desktop file syntax: `desktop-file-validate /etc/xdg/autostart/openclaw.desktop`
2. Check executable path in Exec= line
3. Ensure file is executable: `chmod +x /etc/xdg/autostart/openclaw.desktop`
4. Check X-GNOME-Autostart-enabled=true
5. Review logs: `journalctl --user | grep openclaw`

### Issue: ISO Size Too Large

**Symptoms:** ISO exceeds 8GB (DVD limit) or desired size

**Solutions:**
1. Remove unnecessary packages: `apt remove --purge package-name`
2. Clean package cache: `apt clean && rm -rf /var/cache/apt/archives/*`
3. Remove documentation: `rm -rf /usr/share/doc/*`
4. Use higher compression: xz with level 9
5. Remove unused kernels: `apt autoremove --purge`

---

## References

### Official Documentation

- **Cubic Wiki:** https://github.com/PJ-Singh-001/Cubic/wiki
- **Cubic Installation:** https://github.com/PJ-Singh-001/Cubic/wiki/Install-Cubic
- **Ubuntu Cinnamon:** https://ubuntucinnamon.org/
- **Plymouth Documentation:** https://www.freedesktop.org/wiki/Software/Plymouth/

### Tutorials & Guides

- **Cubic ISO Guide:** https://shadil-rayyan.github.io/cubic_iso_guide/
- **Plymouth Theme Tutorial:** https://www.baeldung.com/linux/plymouth-themes-splash-screen
- **Ubuntu Boot Animation:** https://ossmalta.eu/install-change-boot-animation-screen-theme-on-ubuntu-24-04/

### Community Support

- **AskUbuntu - Cubic Tag:** https://askubuntu.com/questions/tagged/cubic
- **Ubuntu Cinnamon Discord:** https://discord.gg/ubuntucinnamon
- **Cubic GitHub Issues:** https://github.com/PJ-Singh-001/Cubic/issues

---

## Next Steps

After completing ISO customization, proceed to:

1. **SYSTEM_INTEGRATION.md** - systemd services, autostart, desktop integration
2. **VOICE_SYSTEM.md** - Wake word, STT, TTS, audio routing
3. **SYSTEM_CONTROL_SKILLS.md** - CLI commands for system operations
4. **BUILD_SCRIPT.sh** - Automated script to build the custom ISO

---

**Document Version:** 1.0  
**Author:** OpenClaw CTO  
**License:** CC BY-SA 4.0
