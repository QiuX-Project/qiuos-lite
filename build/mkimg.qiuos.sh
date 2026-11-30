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

    # Kernel command line: quiet boot + enable DRM KMS for VMware/QEMU/real GPUs
    kernel_cmdline="quiet"

    # Offline package pool embedded inside the ISO (boots into full desktop offline!)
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
        mesa-dri-gallium
        mesa-egl
        mesa-vulkan-swrast
        wayland
        xwayland
        open-vm-tools
        labwc
        hyprland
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
