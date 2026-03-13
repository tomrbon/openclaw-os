#!/bin/bash
#############################################################################
# OpenClaw OS Build Script
# 
# Automated script to build a custom Ubuntu Cinnamon Remix ISO with
# OpenClaw integrated as the primary user interface.
#
# Base: Ubuntu Cinnamon Remix 24.04.4 LTS
# Target: Desktop OS with HAL 9000 voice assistant
# Author: OpenClaw CTO
# Version: 1.0
# Last Updated: March 10, 2026
#############################################################################

set -e  # Exit on error

# Configuration
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_DIR="${SCRIPT_DIR}"
readonly BUILD_DIR="${HOME}/cubic/openclaw-os"
readonly BASE_ISO_URL="https://cdimage.ubuntu.com/ubuntucinnamon/releases/24.04/release/ubuntucinnamon-24.04.4-desktop-amd64.iso"
readonly BASE_ISO_NAME="ubuntucinnamon-24.04.4-desktop-amd64.iso"
readonly CUSTOM_ISO_NAME="openclaw-os-1.0-amd64.iso"
readonly OPENCLAW_VERSION="1.0.0"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

#############################################################################
# Prerequisites Check
#############################################################################
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    # Check disk space (need at least 50GB free)
    local free_space=$(df -BG /home | awk 'NR==2 {print $4}' | sed 's/G//')
    if [ "$free_space" -lt 50 ]; then
        log_error "Insufficient disk space. Need at least 50GB, have ${free_space}GB"
        exit 1
    fi
    log_info "Disk space: ${free_space}GB available"
    
    # Check RAM (need at least 4GB)
    local total_ram=$(free -g | awk 'NR==2 {print $2}')
    if [ "$total_ram" -lt 4 ]; then
        log_warning "Low RAM detected. Build may be slow with ${total_ram}GB"
    fi
    log_info "RAM: ${total_ram}GB available"
    
    # Check for required tools
    local required_tools=("wget" "sha256sum" "xorriso" "squashfs-tools")
    for tool in "${required_tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            log_error "Required tool not found: $tool"
            log_info "Install with: sudo apt install $tool"
            exit 1
        fi
    done
    log_success "All required tools found"
    
    # Check for Cubic
    if ! command -v cubic &> /dev/null; then
        log_warning "Cubic not found. Installing..."
        install_cubic
    else
        log_success "Cubic is installed"
    fi
}

#############################################################################
# Install Cubic
#############################################################################
install_cubic() {
    log_info "Installing Cubic (Custom Ubuntu ISO Creator)..."
    
    sudo add-apt-repository universe -y
    sudo add-apt-repository ppa:cubic-wizard/release -y
    sudo apt update
    sudo apt install --no-install-recommends cubic -y
    
    if command -v cubic &> /dev/null; then
        log_success "Cubic installed successfully"
    else
        log_error "Failed to install Cubic"
        exit 1
    fi
}

#############################################################################
# Download Base ISO
#############################################################################
download_base_iso() {
    log_info "Downloading Ubuntu Cinnamon Remix 24.04.4..."
    
    mkdir -p "${BUILD_DIR}"
    cd "${BUILD_DIR}"
    
    if [ ! -f "${BASE_ISO_NAME}" ]; then
        wget --show-progress "${BASE_ISO_URL}" -O "${BASE_ISO_NAME}"
    else
        log_info "Base ISO already exists, skipping download"
    fi
    
    # Verify checksum
    if [ -f "${BASE_ISO_NAME}.sha256" ]; then
        log_info "Verifying ISO checksum..."
        if sha256sum -c "${BASE_ISO_NAME}.sha256" &> /dev/null; then
            log_success "ISO checksum verified"
        else
            log_warning "Checksum verification failed. Re-downloading..."
            rm -f "${BASE_ISO_NAME}"
            wget --show-progress "${BASE_ISO_URL}" -O "${BASE_ISO_NAME}"
        fi
    else
        log_warning "No checksum file found. Downloading..."
        wget "https://cdimage.ubuntu.com/ubuntucinnamon/releases/24.04/release/SHA256SUMS" -O "${BASE_ISO_NAME}.sha256"
        sha256sum -c "${BASE_ISO_NAME}.sha256" --ignore-missing
    fi
}

#############################################################################
# Prepare OpenClaw Packages
#############################################################################
prepare_openclaw_packages() {
    log_info "Preparing OpenClaw packages..."
    
    mkdir -p "${BUILD_DIR}/packages"
    cd "${BUILD_DIR}/packages"
    
    # Download OpenClaw and dependencies
    # Note: Replace with actual OpenClaw package URLs
    log_info "Downloading OpenClaw packages..."
    
    # Example packages (replace with actual OpenClaw packages)
    # wget "https://github.com/openclaw/openclaw/releases/download/v${OPENCLAW_VERSION}/openclaw_${OPENCLAW_VERSION}_amd64.deb"
    # wget "https://github.com/openclaw/openclaw/releases/download/v${OPENCLAW_VERSION}/openclaw-voice_${OPENCLAW_VERSION}_amd64.deb"
    
    # For now, create placeholder
    cat > openclaw-placeholder.txt << 'EOF'
OpenClaw packages should be placed in this directory:
- openclaw_<version>_amd64.deb
- openclaw-voice_<version>_amd64.deb
- openclaw-gui_<version>_amd64.deb

Download from: https://github.com/openclaw/openclaw/releases
EOF
    
    log_warning "OpenClaw packages not found. Please download and place in ${BUILD_DIR}/packages/"
    log_info "Continuing with base system customization only..."
}

#############################################################################
# Create Cubic Project
#############################################################################
create_cubic_project() {
    log_info "Creating Cubic project..."
    
    # Cubic projects are typically created via GUI
    # This script prepares the structure for manual import
    
    mkdir -p "${BUILD_DIR}/customization"
    
    # Create customization scripts
    create_customization_scripts
    
    log_success "Cubic project structure created"
}

#############################################################################
# Create Customization Scripts
#############################################################################
create_customization_scripts() {
    log_info "Creating customization scripts..."
    
    # Script to run inside Cubic chroot
    cat > "${BUILD_DIR}/customization/chroot-setup.sh" << 'CHROOT_SCRIPT'
#!/bin/bash
# OpenClaw OS Chroot Setup Script
# Run this inside Cubic chroot environment

set -e

echo "=== OpenClaw OS Customization ==="

# Update package lists
echo "[1/10] Updating package lists..."
apt update

# Install system dependencies
echo "[2/10] Installing system dependencies..."
apt install -y \
    python3-pip \
    python3-venv \
    python3-dev \
    nodejs \
    npm \
    git \
    curl \
    wget \
    htop \
    neofetch \
    vim \
    nano \
    pulseaudio-utils \
    pavucontrol \
    network-manager \
    bluez \
    brightnessctl \
    portaudio19-dev \
    libasound2-dev \
    libfftw3-dev \
    sox \
    libsox-fmt-all \
    libnotify-bin \
    xdg-utils \
    gnome-terminal \
    nemo \
    cinnamon-tweaks \
    --no-install-recommends

# Install voice system dependencies
echo "[3/10] Installing voice system dependencies..."
pip3 install --break-system-packages \
    pvporcupine \
    pyaudio \
    TTS \
    sounddevice \
    numpy

# Install Whisper.cpp
echo "[4/10] Installing Whisper.cpp..."
cd /opt
if [ ! -d "whisper.cpp" ]; then
    git clone https://github.com/ggerganov/whisper.cpp
    cd whisper.cpp
    make
    ./models/download-ggml-model.sh base.en
fi

# Install OpenClaw packages (if available)
echo "[5/10] Installing OpenClaw packages..."
if ls /tmp/packages/*.deb 1> /dev/null 2>&1; then
    dpkg -i /tmp/packages/*.deb || apt install -f -y
else
    echo "No OpenClaw packages found, skipping..."
fi

# Create OpenClaw user
echo "[6/10] Creating OpenClaw user..."
if ! id "openclaw" &>/dev/null; then
    useradd --system \
        --no-create-home \
        --shell /usr/sbin/nologin \
        --groups audio,bluetooth \
        openclaw
fi

# Create configuration directories
echo "[7/10] Creating configuration directories..."
mkdir -p /etc/openclaw
mkdir -p /var/lib/openclaw
mkdir -p /var/log/openclaw
mkdir -p /opt/openclaw
chown -R openclaw:openclaw /var/lib/openclaw /var/log/openclaw

# Create default configuration
echo "[8/10] Creating default configuration..."
cat > /etc/openclaw/config.yaml << 'EOF'
# OpenClaw Configuration
openclaw:
  version: "1.0.0"
  wake_word: "hal"
  voice:
    stt: "whisper"
    tts: "xttsv2"
    model: "base.en"
  audio:
    input_device: "default"
    output_device: "default"
  system:
    auto_start: true
    debug: false
EOF

# Create systemd service
echo "[9/10] Creating systemd services..."
cat > /etc/systemd/system/openclaw.service << 'EOF'
[Unit]
Description=OpenClaw Voice Assistant Core Service
After=network-online.target sound.target
Wants=network-online.target

[Service]
Type=simple
User=openclaw
Group=openclaw
WorkingDirectory=/opt/openclaw
ExecStart=/opt/openclaw/bin/openclaw --config /etc/openclaw/config.yaml
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# Create desktop autostart
echo "[10/10] Creating desktop autostart entries..."
cat > /etc/xdg/autostart/openclaw.desktop << 'EOF'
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
EOF

# Copy to skeleton for new users
mkdir -p /etc/skel/.config/autostart
cp /etc/xdg/autostart/openclaw.desktop /etc/skel/.config/autostart/

# Clean up
echo "Cleaning up..."
apt clean
rm -rf /var/cache/apt/archives/*

echo "=== OpenClaw OS Customization Complete ==="
CHROOT_SCRIPT

    chmod +x "${BUILD_DIR}/customization/chroot-setup.sh"
    
    # Script for Plymouth theme customization
    cat > "${BUILD_DIR}/customization/plymouth-theme.sh" << 'PLYMOUTH_SCRIPT'
#!/bin/bash
# Plymouth Boot Theme Customization

set -e

THEME_NAME="openclaw-theme"
THEME_DIR="/usr/share/plymouth/themes/${THEME_NAME}"

echo "Creating OpenClaw Plymouth theme..."

# Create theme directory
mkdir -p "${THEME_DIR}"

# Create theme configuration
cat > "${THEME_DIR}/${THEME_NAME}.plymouth" << 'EOF'
[Plymouth Theme]
Name=OpenClaw Theme
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/openclaw-theme
ScriptFile=openclaw-theme.script
EOF

# Create theme script (simplified)
cat > "${THEME_DIR}/${THEME_NAME}.script" << 'EOF'
var root_image = Image("background.png");
var logo_image = Image("logo.png");

function refresh_screen()
{
    var screen_width = Graphics.GetWidth();
    var screen_height = Graphics.GetHeight();
    
    root_image.SetX(0);
    root_image.SetY(0);
    root_image.Draw();
    
    logo_image.SetX((screen_width - logo_image.GetWidth()) / 2);
    logo_image.SetY((screen_height - logo_image.GetHeight()) / 2);
    logo_image.Draw();
    
    Graphics.Flush();
}
EOF

# Create placeholder images (replace with actual graphics)
# Background (1920x1080)
convert -size 1920x1080 xc:'#1a1a2e' "${THEME_DIR}/background.png"

# Logo placeholder (512x512)
convert -size 512x512 xc:'#0f3460' -fill '#e94560' \
    -gravity center -pointsize 72 -annotate 0 "HAL" \
    "${THEME_DIR}/logo.png"

# Set as default theme
update-alternatives --install \
    /usr/share/plymouth/themes/default.plymouth \
    default.plymouth \
    "${THEME_DIR}/${THEME_NAME}.plymouth" \
    100

# Configure as default
plymouth-set-default-theme "${THEME_NAME}" -R

# Update initramfs
update-initramfs -u

echo "Plymouth theme installed successfully"
PLYMOUTH_SCRIPT

    chmod +x "${BUILD_DIR}/customization/plymouth-theme.sh"
    
    log_success "Customization scripts created"
}

#############################################################################
# Build ISO with Cubic (Automated)
#############################################################################
build_iso_cubic() {
    log_info "Building ISO with Cubic..."
    log_warning "Note: Cubic requires GUI interaction. This script prepares everything."
    log_info ""
    log_info "Manual steps required:"
    log_info "1. Launch Cubic: cubic"
    log_info "2. Create new project in: ${BUILD_DIR}"
    log_info "3. Select base ISO: ${BUILD_DIR}/${BASE_ISO_NAME}"
    log_info "4. In chroot terminal, run: ${BUILD_DIR}/customization/chroot-setup.sh"
    log_info "5. Copy packages from: ${BUILD_DIR}/packages/"
    log_info "6. Run Plymouth customization: ${BUILD_DIR}/customization/plymouth-theme.sh"
    log_info "7. Configure boot options and compression"
    log_info "8. Generate ISO"
    log_info ""
    
    # Alternative: Use Cubic CLI if available (future feature)
    if command -v cubic-cli &> /dev/null; then
        log_info "Cubic CLI detected. Attempting automated build..."
        # cubic-cli --project-dir "${BUILD_DIR}" \
        #           --base-iso "${BUILD_DIR}/${BASE_ISO_NAME}" \
        #           --custom-script "${BUILD_DIR}/customization/chroot-setup.sh" \
        #           --output "${BUILD_DIR}/${CUSTOM_ISO_NAME}"
        log_warning "Cubic CLI automation not yet implemented"
    fi
}

#############################################################################
# Alternative: Manual ISO Remastering
#############################################################################
build_iso_manual() {
    log_info "Building ISO manually (advanced method)..."
    
    local WORK_DIR="${BUILD_DIR}/work"
    local EXTRACT_DIR="${WORK_DIR}/extract"
    local SQUASH_DIR="${WORK_DIR}/squashfs"
    local NEW_ISO_DIR="${WORK_DIR}/new_iso"
    
    mkdir -p "${EXTRACT_DIR}" "${SQUASH_DIR}" "${NEW_ISO_DIR}"
    
    # Extract ISO
    log_info "Extracting ISO..."
    xorriso -osirrox on -indev "${BUILD_DIR}/${BASE_ISO_NAME}" \
        -extract / "${EXTRACT_DIR}"
    
    # Extract squashfs
    log_info "Extracting squashfs filesystem..."
    unsquashfs -d "${SQUASH_DIR}" "${EXTRACT_DIR}/casper/filesystem.squashfs"
    
    # Mount for chroot
    log_info "Setting up chroot environment..."
    mount --bind /dev "${SQUASH_DIR}/dev"
    mount --bind /proc "${SQUASH_DIR}/proc"
    mount --bind /sys "${SQUASH_DIR}/sys"
    mount --bind /run "${SQUASH_DIR}/run"
    
    # Copy customization scripts
    cp "${BUILD_DIR}/customization/chroot-setup.sh" "${SQUASH_DIR}/tmp/"
    cp -r "${BUILD_DIR}/packages" "${SQUASH_DIR}/tmp/"
    
    log_info "Running customization in chroot..."
    chroot "${SQUASH_DIR}" /bin/bash /tmp/chroot-setup.sh
    
    # Cleanup chroot mounts
    umount "${SQUASH_DIR}/run"
    umount "${SQUASH_DIR}/sys"
    umount "${SQUASH_DIR}/proc"
    umount "${SQUASH_DIR}/dev"
    
    # Rebuild squashfs
    log_info "Rebuilding squashfs filesystem..."
    mksquashfs "${SQUASH_DIR}" "${NEW_ISO_DIR}/casper/filesystem.squashfs" \
        -comp xz -Xbcj x86 -b 1M -no-recovery
    
    # Copy boot files
    log_info "Copying boot files..."
    cp -r "${EXTRACT_DIR}/casper/vmlinuz" "${NEW_ISO_DIR}/casper/"
    cp -r "${EXTRACT_DIR}/casper/initrd" "${NEW_ISO_DIR}/casper/"
    cp -r "${EXTRACT_DIR}/EFI" "${NEW_ISO_DIR}/"
    cp -r "${EXTRACT_DIR}/isolinux" "${NEW_ISO_DIR}/"
    
    # Update boot configuration
    log_info "Updating boot configuration..."
    sed -i 's/Ubuntu Cinnamon/OpenClaw OS/g' "${NEW_ISO_DIR}/isolinux/txt.cfg"
    sed -i 's/Ubuntu Cinnamon/OpenClaw OS/g' "${NEW_ISO_DIR}/EFI/boot/grub.cfg"
    
    # Create new ISO
    log_info "Creating new ISO..."
    xorriso -as mkisofs \
        -iso-level 3 \
        -rock \
        -J \
        -V "OpenClaw-OS-${OPENCLAW_VERSION}" \
        -id "OPENCLAW_OS" \
        -b isolinux/isolinux.bin \
        -c isolinux/boot.cat \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        -eltorito-alt-boot \
        -e EFI/boot/grub.efi \
        -no-emul-boot \
        -o "${BUILD_DIR}/${CUSTOM_ISO_NAME}" \
        "${NEW_ISO_DIR}"
    
    log_success "ISO built successfully: ${BUILD_DIR}/${CUSTOM_ISO_NAME}"
    
    # Calculate checksum
    log_info "Calculating SHA256 checksum..."
    sha256sum "${BUILD_DIR}/${CUSTOM_ISO_NAME}" > "${BUILD_DIR}/${CUSTOM_ISO_NAME}.sha256"
    cat "${BUILD_DIR}/${CUSTOM_ISO_NAME}.sha256"
}

#############################################################################
# Test ISO in VM
#############################################################################
test_iso_vm() {
    log_info "Testing ISO in virtual machine..."
    
    if ! command -v qemu-system-x86_64 &> /dev/null; then
        log_warning "QEMU not found. Install with: sudo apt install qemu-system-x86"
        return
    fi
    
    log_info "Launching QEMU with OpenClaw OS ISO..."
    log_info "Press Ctrl+A then X to exit"
    
    qemu-system-x86_64 \
        -cdrom "${BUILD_DIR}/${CUSTOM_ISO_NAME}" \
        -boot d \
        -m 4096 \
        -cpu host \
        -enable-kvm \
        -vga virtio \
        -usb \
        -device usb-tablet
}

#############################################################################
# Create Bootable USB
#############################################################################
create_bootable_usb() {
    log_info "Creating bootable USB..."
    
    if [ -z "$1" ]; then
        log_error "USB device not specified. Usage: $0 create-usb /dev/sdX"
        exit 1
    fi
    
    local USB_DEVICE="$1"
    
    log_warning "This will DESTROY all data on ${USB_DEVICE}!"
    read -p "Are you sure? (yes/no): " confirm
    
    if [ "$confirm" != "yes" ]; then
        log_info "Aborted"
        return
    fi
    
    log_info "Writing ISO to USB..."
    sudo dd if="${BUILD_DIR}/${CUSTOM_ISO_NAME}" of="${USB_DEVICE}" bs=4M status=progress
    sync
    
    log_success "Bootable USB created successfully"
}

#############################################################################
# Cleanup
#############################################################################
cleanup() {
    log_info "Cleaning up temporary files..."
    
    # Keep ISO and packages, remove work directories
    rm -rf "${BUILD_DIR}/work"
    
    log_success "Cleanup complete"
}

#############################################################################
# Help
#############################################################################
show_help() {
    cat << EOF
OpenClaw OS Build Script

Usage: $0 [command]

Commands:
    check           Check prerequisites
    download        Download base ISO
    prepare         Prepare OpenClaw packages
    build-cubic     Build ISO using Cubic (recommended)
    build-manual    Build ISO manually (advanced)
    test            Test ISO in VM
    create-usb      Create bootable USB
    cleanup         Clean temporary files
    all             Run complete build process
    help            Show this help

Examples:
    $0 check                    # Check if system is ready
    $0 download                 # Download Ubuntu Cinnamon ISO
    $0 prepare                  # Prepare OpenClaw packages
    $0 build-cubic              # Build ISO with Cubic
    $0 build-manual             # Build ISO manually
    $0 test                     # Test in QEMU
    $0 create-usb /dev/sdX      # Create bootable USB
    $0 all                      # Complete automated build

Notes:
    - Requires at least 50GB free disk space
    - Requires at least 4GB RAM
    - Cubic GUI required for build-cubic
    - Manual intervention needed for package installation

EOF
}

#############################################################################
# Main
#############################################################################
main() {
    local command="${1:-help}"
    
    case "$command" in
        check)
            check_prerequisites
            ;;
        download)
            download_base_iso
            ;;
        prepare)
            prepare_openclaw_packages
            ;;
        build-cubic)
            create_cubic_project
            build_iso_cubic
            ;;
        build-manual)
            build_iso_manual
            ;;
        test)
            test_iso_vm
            ;;
        create-usb)
            create_bootable_usb "$2"
            ;;
        cleanup)
            cleanup
            ;;
        all)
            log_info "Starting complete OpenClaw OS build process..."
            check_prerequisites
            download_base_iso
            prepare_openclaw_packages
            create_cubic_project
            build_iso_cubic
            log_success "Build process complete!"
            log_info "Next steps:"
            log_info "1. Follow Cubic GUI instructions to complete customization"
            log_info "2. Test ISO with: $0 test"
            log_info "3. Create USB with: $0 create-usb /dev/sdX"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            log_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
