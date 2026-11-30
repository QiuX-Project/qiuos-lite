# Auto-launch QiuOS Lite graphical desktop on tty1 (for zsh login shell)
if [ -z "$DISPLAY" ] && [ "$(tty 2>/dev/null)" = "/dev/tty1" ]; then
    exec /usr/local/bin/qiuos-session
fi
