#!/bin/bash
# Create UTM VM for OpenClaw OS testing
# Usage: ./create-vm.sh /path/to/ubuntu.iso

set -e

ISO_PATH="$1"
VM_NAME="OpenClaw-OS-Test"
VM_DIR="$HOME/UTM VMs/$VM_NAME"

if [ -z "$ISO_PATH" ]; then
    echo "Usage: $0 /path/to/ubuntu.iso"
    exit 1
fi

if [ ! -f "$ISO_PATH" ]; then
    echo "Error: ISO not found: $ISO_PATH"
    exit 1
fi

echo "🚀 Creating UTM VM: $VM_NAME"
echo "   ISO: $ISO_PATH"
echo "   Location: $VM_DIR"

# Create VM directory
mkdir -p "$VM_DIR"

# Create UTM config (UTM uses .utm bundles which are directories)
cat > "$VM_DIR/config.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Configuration</key>
    <dict>
        <key>Boot</key>
        <dict>
            <key>MacOS</key>
            <false/>
        </dict>
        <key>CPU</key>
        <dict>
            <key>CPUCount</key>
            <integer>4</integer>
            <key>CPUID</key>
            <dict/>
        </dict>
        <key>Memory</key>
        <dict>
            <key>MemorySize</key>
            <integer>8192</integer>
        </dict>
        <key>Storage</key>
        <array>
            <dict>
                <key>ImagePath</key>
                <string>$ISO_PATH</string>
                <key>IsCD</key>
                <true/>
            </dict>
            <dict>
                <key>DiskSize</key>
                <integer>50</integer>
                <key>ImagePath</key>
                <string>disk.qcow2</string>
            </dict>
        </array>
        <key>Network</key>
        <dict>
            <key>NetworkModel</key>
            <string>virtio</string>
        </dict>
        <key>Display</key>
        <dict>
            <key>DisplayCard</key>
            <string>virtio-gpu</string>
        </dict>
    </dict>
</dict>
</plist>
EOF

# Create disk image (50GB)
echo "   Creating 50GB disk image..."
qemu-img create -f qcow2 "$VM_DIR/disk.qcow2" 50G

echo "✅ VM created: $VM_DIR"
echo ""
echo "Next steps:"
echo "1. Open UTM app"
echo "2. Import: $VM_DIR"
echo "3. Start VM"
echo "4. Install Ubuntu"
echo "5. Run installer: bash install-openclaw-os.sh"
