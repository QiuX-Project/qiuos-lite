#!/usr/bin/env bash
# ==============================================================================
#  QiuOS 1.0 (Full Ubuntu 24.04 LTS Desktop + Yaru-Purple-Dark Overlay)
#  Real Ubuntu GNOME (Settings, Wi-Fi, Bluetooth, Dock, Window Buttons, Apps)
#  + Graphical GRUB + Plymouth QiuX Project Boot Splash + GTK3 Setup/Live GUI
# ==============================================================================
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/dist}"
WORK_DIR="/tmp/qiuos-ubuntu-build"
CHROOT="$WORK_DIR/chroot"
ISO_DIR="$WORK_DIR/iso"
ISO_NAME="qiuos-1.0-amd64.iso"

echo "============================================================"
echo "  ◈ Building FULL QiuOS 1.0 (Ubuntu 24.04 LTS Desktop)"
echo "============================================================"

rm -rf "$WORK_DIR"
mkdir -p "$CHROOT" "$ISO_DIR/live" "$ISO_DIR/boot/grub" "$OUT_DIR"

# 1. Host build dependencies
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools

# 2. Bootstrap Ubuntu 24.04 (Noble Numbat)
debootstrap --arch=amd64 noble "$CHROOT" http://archive.ubuntu.com/ubuntu/
chown root:root "$CHROOT"

# 3. Mount virtual filesystems for chroot
mount --bind /dev "$CHROOT/dev"
mount --bind /dev/pts "$CHROOT/dev/pts"
mount -t proc proc "$CHROOT/proc"
mount -t sysfs sysfs "$CHROOT/sys"

cleanup() {
    umount -lf "$CHROOT/dev/pts" 2>/dev/null || true
    umount -lf "$CHROOT/dev" 2>/dev/null || true
    umount -lf "$CHROOT/proc" 2>/dev/null || true
    umount -lf "$CHROOT/sys" 2>/dev/null || true
}
trap cleanup EXIT

# 4. Configure apt repositories inside chroot
cat > "$CHROOT/etc/apt/sources.list" <<'EOF'
deb http://archive.ubuntu.com/ubuntu/ noble main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu/ noble-updates main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu/ noble-security main restricted universe multiverse
EOF

# 5. Install FULL Ubuntu 24.04 Desktop (ubuntu-desktop-minimal) + Plymouth + Apps
chroot "$CHROOT" /bin/bash -e <<'CHROOT_EOF'
export DEBIAN_FRONTEND=noninteractive
apt-get update

apt-get install -y \
    linux-image-generic \
    live-boot \
    ubuntu-desktop-minimal \
    yaru-theme-gtk \
    yaru-theme-icon \
    yaru-theme-gnome-shell \
    grub-pc \
    parted \
    rsync \
    dosfstools \
    plymouth \
    plymouth-themes \
    plymouth-label \
    falkon \
    python3 \
    python3-pip \
    python3-gi \
    python3-gi-cairo \
    gir1.2-gtk-3.0 \
    gir1.2-gdkpixbuf-2.0 \
    python3-tk \
    open-vm-tools-desktop \
    locales

locale-gen en_US.UTF-8 pl_PL.UTF-8
CHROOT_EOF

# 6. Copy QiuOS overlay (Plymouth QiuX theme, Wallpaper, GNOME dconf purple defaults, Setup GUI)
cp -a "$REPO_ROOT/overlay/." "$CHROOT/"
find "$CHROOT/etc" "$CHROOT/usr/local/bin" "$CHROOT/usr/share/plymouth" "$CHROOT/usr/share/applications" -type f 2>/dev/null | while IFS= read -r f; do
    sed -i 's/\r$//' "$f" 2>/dev/null || true
done
chmod 0755 "$CHROOT/usr/local/bin/qiuos-"*

# 7. Finalize branding, user, GDM3 autologin, dconf, and Plymouth inside chroot
chroot "$CHROOT" /bin/bash -e <<'CHROOT_EOF'
# Brand OS as QiuOS 1.0
cat > /etc/os-release <<'OSREL'
PRETTY_NAME="QiuOS 1.0 (Ubuntu 24.04 LTS)"
NAME="QiuOS"
VERSION_ID="1.0"
VERSION="1.0 (Violet Edition)"
ID=qiuos
ID_LIKE=ubuntu
HOME_URL="https://github.com/QiuX-Project/qiuos-lite"
OSREL
echo "qiuos" > /etc/hostname

# Create live user 'qiu' (password: qiu) with passwordless sudo
groupadd -f netdev
if ! id qiu >/dev/null 2>&1; then
    useradd -m -s /bin/bash -G sudo,video,audio,netdev qiu
    echo "qiu:qiu" | chpasswd
fi
echo "qiu ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/qiu
chmod 0440 /etc/sudoers.d/qiu

# Configure GDM3 autologin directly into real Ubuntu GNOME desktop
mkdir -p /etc/gdm3
cat > /etc/gdm3/custom.conf <<'EOF'
[daemon]
AutomaticLoginEnable=True
AutomaticLogin=qiu
WaylandEnable=false
EOF

# Compile GNOME dconf purple overlay defaults
dconf update

# Set QiuOS Plymouth Boot Splash (glowing QiuX Project logo + framebuffer)
mkdir -p /etc/initramfs-tools/conf.d
echo "FRAMEBUFFER=y" > /etc/initramfs-tools/conf.d/splash
printf "vmwgfx\nvirtio_gpu\nbochs\nsimpledrm\nfbcon\n" >> /etc/initramfs-tools/modules
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
    /usr/share/plymouth/themes/qiuos/qiuos.plymouth 200
update-alternatives --set default.plymouth /usr/share/plymouth/themes/qiuos/qiuos.plymouth
update-initramfs -u -k all

# Enable NetworkManager & GDM3
systemctl enable NetworkManager
systemctl enable gdm3

# Clean apt cache
apt-get clean
rm -rf /var/lib/apt/lists/*
CHROOT_EOF

# 8. Unmount chroot virtual filesystems before packing squashfs
cleanup

# 9. Copy kernel & initrd to ISO
cp "$CHROOT"/boot/vmlinuz-* "$ISO_DIR/live/vmlinuz"
cp "$CHROOT"/boot/initrd.img-* "$ISO_DIR/live/initrd"

# 10. Pack root filesystem into squashfs
mksquashfs "$CHROOT" "$ISO_DIR/live/filesystem.squashfs" -comp zstd -Xcompression-level 12 -noappend

# 11. Configure graphical GRUB bootloader (loads video modules so Plymouth QiuX logo shows!)
cat > "$ISO_DIR/boot/grub/grub.cfg" <<'EOF'
insmod all_video
insmod gfxterm
set gfxmode=1024x768,auto
set gfxpayload=keep
terminal_output gfxterm

set timeout=1
set default=0

menuentry "QiuOS 1.0 — Uruchom (Live / Instalator)" {
    linux /live/vmlinuz boot=live components quiet splash vt.global_cursor_default=0 loglevel=0
    initrd /live/initrd
}

menuentry "QiuOS 1.0 — Tryb bezpiecznej grafiki" {
    linux /live/vmlinuz boot=live components nomodeset quiet splash loglevel=0
    initrd /live/initrd
}
EOF

# 12. Build hybrid BIOS + UEFI bootable ISO
grub-mkrescue -o "$OUT_DIR/$ISO_NAME" "$ISO_DIR" -- -volid "QIUOS"

cd "$OUT_DIR"
sha256sum "$ISO_NAME" > "${ISO_NAME}.sha256"
ls -lh "$OUT_DIR/$ISO_NAME"
