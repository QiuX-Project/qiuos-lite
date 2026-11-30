#!/bin/sh -e
# ==============================================================================
#  QiuOS Lite 1.0 (Cyber Edition) — Alpine Overlay (.apkovl.tar.gz) Generator
#  Called automatically by Alpine's mkimage.sh with HOSTNAME as $1
# ==============================================================================

HOSTNAME="${1:-qiuos-lite}"
OVERLAY_SRC="${QIUOS_OVERLAY_DIR:-/workspace/overlay}"

cleanup() {
    rm -rf "$tmp"
}

tmp="$(mktemp -d)"
trap cleanup EXIT

rc_add() {
    mkdir -p "$tmp/etc/runlevels/$2"
    ln -sf "/etc/init.d/$1" "$tmp/etc/runlevels/$2/$1"
}

# 1. Copy all QiuOS Lite overlay files (configs, scripts, branding, wallpaper)
if [ -d "$OVERLAY_SRC" ]; then
    cp -a "$OVERLAY_SRC/." "$tmp/"
else
    echo "ERROR: QIUOS_OVERLAY_DIR not found at $OVERLAY_SRC" >&2
    exit 1
fi

# 2. Normalize CRLF -> LF on text configs/scripts (safe if edited on Windows)
find "$tmp/etc" "$tmp/usr/local/bin" -type f 2>/dev/null | while IFS= read -r f; do
    sed -i 's/\r$//' "$f" 2>/dev/null || true
done

# 3. Set executable permissions on scripts
chmod 0755 "$tmp/etc/local.d/10-qiuos-init.start"
chmod 0755 "$tmp/usr/local/bin/qiuos-session"
chmod 0755 "$tmp/usr/local/bin/qiuos-powermenu"
chmod 0755 "$tmp/usr/local/bin/qiuos-welcome"
chmod 0755 "$tmp/usr/local/bin/qiuos-install"
chmod 0600 "$tmp/etc/doas.d/doas.conf"

# 4. Configure hostname & /etc/hosts
echo "$HOSTNAME" > "$tmp/etc/hostname"
cat > "$tmp/etc/hosts" <<EOF
127.0.0.1   localhost.localdomain localhost $HOSTNAME
::1         localhost localhost.localdomain $HOSTNAME
EOF

# 5. Configure auto-login on tty1 as user 'qiu' (launches Hyprland via .profile)
cat > "$tmp/etc/inittab" <<'EOF'
::sysinit:/sbin/openrc sysinit
::sysinit:/sbin/openrc boot
::wait:/sbin/openrc default

tty1::respawn:/sbin/agetty --autologin qiu --noclear tty1 38400 linux
tty2::respawn:/sbin/getty 38400 tty2

::ctrlaltdel:/sbin/reboot
::shutdown:/sbin/openrc shutdown
EOF

# 6. Enable Alpine 3.21 main + community repositories
mkdir -p "$tmp/etc/apk"
cat > "$tmp/etc/apk/repositories" <<'EOF'
https://dl-cdn.alpinelinux.org/alpine/v3.21/main
https://dl-cdn.alpinelinux.org/alpine/v3.21/community
EOF

# 7. Define live system /etc/apk/world (auto-installed from ISO's offline apks/)
cat > "$tmp/etc/apk/world" <<'EOF'
alpine-base
doas
util-linux
pciutils
eudev
dbus
dbus-openrc
seatd
seatd-openrc
polkit
chrony
networkmanager
networkmanager-openrc
networkmanager-cli
networkmanager-wifi
wpa_supplicant
linux-firmware-none
xf86-video-vmware
xf86-video-modesetting
xf86-video-vesa
mesa-dri-gallium
mesa-egl
mesa-vulkan-swrast
xorg-server
xinit
openbox
tint2
feh
rofi-wayland
picom
xfce4-terminal
zsh
wayland
xwayland
open-vm-tools
labwc
waybar
wofi
mako
swaybg
foot
grim
slurp
wl-clipboard
thunar
fastfetch
htop
nano
curl
pipewire
wireplumber
pipewire-pulse
font-jetbrains-mono-nerd
font-dejavu
papirus-icon-theme
EOF

# 8. Enable OpenRC services across sysinit, boot, and default runlevels
rc_add devfs sysinit
rc_add dmesg sysinit
rc_add udev sysinit
rc_add udev-trigger sysinit
rc_add udev-settle sysinit
rc_add hwdrivers sysinit

rc_add modules boot
rc_add sysctl boot
rc_add hostname boot
rc_add bootmisc boot
rc_add syslog boot

rc_add dbus default
rc_add seatd default
rc_add networkmanager default
rc_add chronyd default
rc_add local default

# 9. Pack the final overlay archive expected by Alpine mkimage.sh
tar -c -C "$tmp" etc usr | gzip -9n > "$HOSTNAME.apkovl.tar.gz"
