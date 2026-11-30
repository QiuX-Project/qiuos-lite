#!/bin/sh
# ==============================================================================
#  QiuOS Lite 1.0 (Cyber Edition) — Real Bootable ISO Builder
#  Run inside Alpine Linux 3.21 (Docker, WSL, native Alpine, or GitHub Actions)
# ==============================================================================
set -eu

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/dist}"
ALPINE_VER="3.21"
QIUOS_TAG="1.0"
ARCH="${ARCH:-x86_64}"

echo "============================================================"
echo "  ◈ Building QiuOS Lite ${QIUOS_TAG} (${ARCH}) on Alpine ${ALPINE_VER}"
echo "============================================================"

mkdir -p "$OUT_DIR"

# 1. Install Alpine ISO build toolchain
apk update
apk add --no-cache \
    alpine-sdk \
    alpine-conf \
    syslinux \
    xorriso \
    squashfs-tools \
    grub \
    grub-efi \
    mtools \
    dosfstools \
    doas \
    git \
    bash \
    python3

# 2. Ensure wallpaper exists (generate if missing)
if [ ! -f "$REPO_ROOT/overlay/usr/share/backgrounds/qiuos/qiuos-cyber.png" ]; then
    python3 "$REPO_ROOT/scripts/generate_wallpaper.py"
fi

# 3. Prepare abuild signing keys (required by mkimage.sh)
if [ ! -d /root/.abuild ] || [ -z "$(ls -A /root/.abuild/*.rsa 2>/dev/null || true)" ]; then
    abuild-keygen -a -n
    mkdir -p /etc/apk/keys
    cp /root/.abuild/*.rsa.pub /etc/apk/keys/
fi

# 4. Clone official Alpine aports scripts for v3.21
APORTS_DIR="/tmp/aports"
rm -rf "$APORTS_DIR"
git clone --depth 1 --branch "${ALPINE_VER}-stable" \
    https://gitlab.alpinelinux.org/alpine/aports.git "$APORTS_DIR"

# 5. Install QiuOS Lite profile & overlay generator into aports/scripts
cp "$REPO_ROOT/build/mkimg.qiuos.sh" "$APORTS_DIR/scripts/mkimg.qiuos.sh"
cp "$REPO_ROOT/build/genapkovl-qiuos.sh" "$APORTS_DIR/scripts/genapkovl-qiuos.sh"
sed -i 's/\r$//' "$APORTS_DIR/scripts/mkimg.qiuos.sh" "$APORTS_DIR/scripts/genapkovl-qiuos.sh"
chmod +x "$APORTS_DIR/scripts/genapkovl-qiuos.sh"

# 6. Build the bootable hybrid BIOS + UEFI ISO
export QIUOS_OVERLAY_DIR="$REPO_ROOT/overlay"

cd "$APORTS_DIR/scripts"
sh mkimage.sh \
    --tag "$QIUOS_TAG" \
    --outdir "$OUT_DIR" \
    --arch "$ARCH" \
    --repository "https://dl-cdn.alpinelinux.org/alpine/v${ALPINE_VER}/main" \
    --extra-repository "https://dl-cdn.alpinelinux.org/alpine/v${ALPINE_VER}/community" \
    --profile qiuos

# 7. Generate SHA256 checksum
cd "$OUT_DIR"
ISO_FILE="qiuos-lite-${QIUOS_TAG}-${ARCH}.iso"
if [ -f "$ISO_FILE" ]; then
    sha256sum "$ISO_FILE" > "${ISO_FILE}.sha256"
    echo ""
    echo "============================================================"
    echo "  ✓ SUCCESS! Built: $OUT_DIR/$ISO_FILE"
    ls -lh "$OUT_DIR/$ISO_FILE"
    echo "============================================================"
else
    echo "ERROR: Expected ISO not found at $OUT_DIR/$ISO_FILE" >&2
    ls -la "$OUT_DIR"
    exit 1
fi
