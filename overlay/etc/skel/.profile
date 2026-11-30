# Auto-launch QiuOS Lite Wayland/Hyprland session on tty1
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty 2>/dev/null)" = "/dev/tty1" ]; then
    exec /usr/local/bin/qiuos-session
fi
