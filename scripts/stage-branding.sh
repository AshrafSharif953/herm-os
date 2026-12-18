#!/bin/bash
# Stage everything HERM OS adds on top of Debian into the live-build includes tree.
#
#   HERM_SRC=<path to the HERM AI source> scripts/stage-branding.sh <build-dir>
#
# The HERM AI application is not vendored into this repository: it lives in its own
# private repository (github.com/AshrafSharif953/herm-ai) and is fetched at build
# time. This script is the single place that decides where every file lands inside
# the image, so the ISO layout can be read from one file.
set -euo pipefail

BUILD="${1:-build}"
SRC="$(cd "$(dirname "$0")/.." && pwd)"
INC="$SRC/$BUILD/config/includes.chroot"
VER="${HERM_VERSION:-0.1.0}"
CODENAME="${HERM_CODENAME:-nawah}"
INSTALLER="${HERM_INSTALLER:-live}"
HERM_SRC="${HERM_SRC:-$SRC/../herm-ai}"

[ -d "$SRC/$BUILD/config" ] || { echo "stage-branding: $BUILD/config not found (run build-iso.sh)"; exit 1; }
[ -f "$HERM_SRC/herm/__init__.py" ] || {
    echo "stage-branding: HERM AI source not found at $HERM_SRC (set HERM_SRC)"
    echo "stage-branding: refusing to build an ISO that does not contain the application"
    exit 1
}

mkdir -p \
    "$INC/etc" \
    "$INC/etc/xdg/autostart" \
    "$INC/opt/herm" \
    "$INC/usr/local/bin" \
    "$INC/usr/share/applications" \
    "$INC/usr/share/themes/Herm-Dark" \
    "$INC/usr/share/backgrounds/herm" \
    "$INC/usr/share/pixmaps/herm" \
    "$INC/usr/share/plymouth/themes/herm" \
    "$INC/usr/share/herm-os/docs" \
    "$INC/usr/share/doc/herm-os" \
    "$INC/etc/skel/HERM/examples"

# ---- os-release: the identity the running system reports --------------------
cat > "$INC/etc/os-release" <<OSR
NAME="HERM OS"
PRETTY_NAME="HERM OS ${VER} (${CODENAME})"
ID=herm
ID_LIKE=debian
VERSION_ID="${VER}"
VERSION="${VER} (${CODENAME})"
VERSION_CODENAME=${CODENAME}
DEBIAN_CODENAME=trixie
HOME_URL="https://github.com/AshrafSharif953/herm-os"
DOCUMENTATION_URL="https://github.com/AshrafSharif953/herm-os/blob/main/docs"
SUPPORT_URL="https://github.com/AshrafSharif953/herm-os/issues"
BUG_REPORT_URL="https://github.com/AshrafSharif953/herm-os/issues"
ANSI_COLOR="0;33"
LOGO=herm-logo
OSR

cat > "$INC/etc/issue" <<ISSUE
  HERM OS ${VER} (${CODENAME})  \\n  \\l
ISSUE
cp "$INC/etc/issue" "$INC/etc/issue.net"

cat > "$INC/etc/herm-os-release" <<REL
HERM_OS_VERSION=${VER}
HERM_OS_CODENAME=${CODENAME}
HERM_OS_BASE=Debian 13 (trixie)
HERM_OS_ARCH=amd64
HERM_AI_VERSION=$(sed -n 's/^version = "\(.*\)"/\1/p' "$HERM_SRC/pyproject.toml" 2>/dev/null | head -n1)
REL

# ---- theme, wallpaper, logo, boot splash ------------------------------------
cp -a "$SRC/themes/herm-theme/." "$INC/usr/share/themes/Herm-Dark/"
cp -a "$SRC/themes/herm-wallpaper/herm-wallpaper-2560x1440.png" "$INC/usr/share/backgrounds/herm/herm-wallpaper.png"
cp -a "$SRC/themes/herm-logo/herm-logo.svg" "$INC/usr/share/pixmaps/herm/herm-logo.svg"
cp -a "$SRC/themes/herm-logo/herm-logo.png" "$INC/usr/share/pixmaps/herm/herm-logo.png"
cp -a "$SRC/themes/herm-logo/herm-logo-256.png" "$INC/usr/share/pixmaps/herm/herm-logo-256.png"
cp -a "$SRC/themes/herm-plymouth/herm.plymouth" "$INC/usr/share/plymouth/themes/herm/herm.plymouth"
cp -a "$SRC/themes/herm-plymouth/herm.script" "$INC/usr/share/plymouth/themes/herm/herm.script"
cp -a "$SRC/themes/herm-plymouth/logo.png" "$INC/usr/share/plymouth/themes/herm/logo.png"

# ---- HERM AI itself --------------------------------------------------------
# The whole package, its examples and its own test suite: the tests travel with the
# image so anybody can run them on the installed system, and so the build can run
# them inside the chroot before the ISO is written.
( cd "$HERM_SRC" && tar -cf - \
    --exclude='.git' --exclude='__pycache__' --exclude='*.pyc' --exclude='build' \
    --exclude='dist' --exclude='.venv' \
    herm pyproject.toml README.md LICENSE examples docs tests scripts ) \
    | ( cd "$INC/opt/herm" && tar -xf - )
find "$INC/opt/herm" -type d -exec chmod 0755 {} +
find "$INC/opt/herm" -type f -exec chmod 0644 {} +
find "$INC/opt/herm" -name '*.sh' -o -name 'herm' -type f | xargs -r chmod 0755
chmod 0755 "$INC/opt/herm/herm" 2>/dev/null || true

# A workspace the live user starts with: one real sample file to try the app on.
cp -a "$HERM_SRC/examples/sales.csv" "$INC/etc/skel/HERM/examples/sales.csv"
cp -a "$SRC/examples/herm-os-sample.pdf" "$INC/etc/skel/HERM/examples/herm-os-sample.pdf"
cat > "$INC/etc/skel/HERM/README.txt" <<'WSREADME'
هذا مجلد عمل هرم. الملفات هنا هي الحدود التي يعمل داخلها.
جرّب: حلل ملف examples/sales.csv وقولي أعلى ٣ منتجات بالمبيعات واكتب تقرير

This is HERM's workspace. Files here are the boundary HERM may touch.
WSREADME

# ---- applications that ship with the system --------------------------------
mkdir -p "$INC/usr/share/herm/store" "$INC/usr/local/libexec" "$INC/usr/lib/systemd/system" \
         "$INC/var/lib/herm-os" "$INC/var/log/herm-os"

install -m 0755 "$SRC/app-store/herm-store.py" "$INC/usr/local/bin/herm-store"
install -m 0755 "$SRC/app-store/herm-store-helper" "$INC/usr/local/libexec/herm-store-helper"
install -m 0644 "$SRC/app-store/herm-store.desktop" "$INC/usr/share/applications/herm-store.desktop"
install -m 0644 "$SRC/app-store/catalog.json" "$INC/usr/share/herm/store/catalog.json"

install -m 0755 "$SRC/cybersecurity/herm-security/herm-security.py" "$INC/usr/local/bin/herm-security"
install -m 0755 "$SRC/cybersecurity/herm-security/herm-security-helper" "$INC/usr/local/libexec/herm-security-helper"
install -m 0644 "$SRC/cybersecurity/herm-security/herm-security.desktop" "$INC/usr/share/applications/herm-security.desktop"
install -m 0755 "$SRC/cybersecurity/herm-security-check/herm-security-check" "$INC/usr/local/bin/herm-security-check"
install -m 0644 "$SRC/cybersecurity/herm-security-check/herm-security-check.desktop" "$INC/usr/share/applications/herm-security-check.desktop"

# Self-healing: the pass, its service, and the timer that runs it.
install -m 0755 "$SRC/self-healing/herm-os-heal" "$INC/usr/local/bin/herm-os-heal"
install -m 0644 "$SRC/self-healing/herm-os-heal.service" "$INC/usr/lib/systemd/system/herm-os-heal.service"
install -m 0644 "$SRC/self-healing/herm-os-heal.timer" "$INC/usr/lib/systemd/system/herm-os-heal.timer"

# ---- desktop integration ---------------------------------------------------
install -m 0755 "$SRC/desktop/herm-set-wallpaper" "$INC/usr/local/bin/herm-set-wallpaper"
install -m 0644 "$SRC/desktop/herm-set-wallpaper.desktop" "$INC/etc/xdg/autostart/herm-set-wallpaper.desktop"

# ---- documentation that travels with the system ----------------------------
for f in README.md docs/STATUS.md docs/FEATURE-MATRIX.md docs/TESTING.md docs/INSTALL.md docs/BUILD.md; do
    [ -f "$SRC/$f" ] && install -m 0644 "$SRC/$f" "$INC/usr/share/herm-os/docs/$(basename "$f")"
done
cp -a "$SRC/LICENSE" "$INC/usr/share/doc/herm-os/copyright" 2>/dev/null || true

echo "stage-branding: staged HERM OS ${VER} (${CODENAME}), installer=${INSTALLER}, HERM AI from ${HERM_SRC}"
