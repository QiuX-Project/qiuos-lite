# ==============================================================================
#  QiuOS Lite 1.0 (Cyber Edition) — Alpine Linux mkimage Profile
#  Produces a hybrid BIOS + UEFI bootable live ISO (~350-450 MB)
# ==============================================================================

profile_qiuos() {
    profile_standard
    title="QiuOS Lite 1.0 (Cyber Edition)"
    desc="Ultra-lightweight Alpine Linux with Minimalist Cyber Hyprland Wayland desktop."
    image_name="qiuos-lite"
    hostname="qiuos-lite"
    apkovl="genapkovl-qiuos.sh"

    # Kernel command line: completely quiet boot (no text spam)
    kernel_cmdline="quiet loglevel=0 console=tty2 splash vt.global_cursor_default=0"

    # Offline package pool embedded inside the ISO
    apks="$apks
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
    "
}
