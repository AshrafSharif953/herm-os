#!/bin/bash
# Build the HERM AI package from the staged image tree.
#
#   scripts/make-herm-deb.sh <build-dir> <out-dir>
#
# Why a .deb exists at all: the live image gets these files by staging them, but an
# *installed* system is built by debian-installer from packages, not by copying the
# squashfs. Without a package, a person who installs HERM OS gets a desktop with no
# HERM on it. So the same tree that is staged into the image is also packaged, put on
# the ISO, and installed by the installer's last step.
set -euo pipefail

BUILD="${1:-build}"
OUT="${2:-dist}"
SRC="$(cd "$(dirname "$0")/.." && pwd)"
INC="$SRC/$BUILD/config/includes.chroot"
VER="${HERM_VERSION:-0.1.0}"
PKG="herm-ai_${VER}_all.deb"

[ -d "$INC" ] || { echo "make-herm-deb: $INC not found (run stage-branding first)"; exit 1; }
mkdir -p "$OUT"

ROOT=$(mktemp -d)
trap 'rm -rf "$ROOT"' EXIT
mkdir -p "$ROOT/DEBIAN"

copy() {  # copy <path inside the image>
    if [ -e "$INC/$1" ]; then
        mkdir -p "$ROOT/$(dirname "$1")"
        cp -a "$INC/$1" "$ROOT/$1"
    else
        echo "make-herm-deb: WARNING $1 is not staged, the package will not contain it"
    fi
}

copy opt/herm
copy usr/local/bin/herm
copy usr/local/bin/herm-gui
copy usr/local/bin/herm-os-selftest
copy usr/local/bin/herm-os-heal
copy usr/local/bin/herm-store
copy usr/local/bin/herm-security
copy usr/local/bin/herm-security-check
copy usr/local/bin/herm-set-wallpaper
copy usr/local/libexec/herm-store-helper
copy usr/local/libexec/herm-security-helper
copy usr/share/applications/herm.desktop
copy usr/share/applications/herm-store.desktop
copy usr/share/applications/herm-security.desktop
copy usr/share/applications/herm-security-check.desktop
copy usr/share/herm/store/catalog.json
copy etc/xdg/autostart/herm.desktop
copy etc/systemd/system/herm-os-selftest.service
copy usr/lib/systemd/system/herm-os-heal.service
copy usr/lib/systemd/system/herm-os-heal.timer
copy etc/skel/HERM

installed_size=$(du -sk "$ROOT" | awk '{print $1}')

cat > "$ROOT/DEBIAN/control" <<CONTROL
Package: herm-ai
Version: ${VER}
Section: misc
Priority: optional
Architecture: all
Installed-Size: ${installed_size}
Depends: python3, python3-gi, gir1.2-gtk-3.0, curl, xdotool
Recommends: firefox-esr
Maintainer: HERM OS <https://github.com/AshrafSharif953/herm-os>
Homepage: https://github.com/AshrafSharif953/herm-os
Description: HERM AI - the local AI workforce
 Plans, staffs, executes and verifies work on your own machine, in Arabic or English.
 Ships the application, its launchers, the desktop entry, the boot self-test and the
 self-healing pass, so an installed HERM OS has HERM on it.
CONTROL

cat > "$ROOT/DEBIAN/postinst" <<'POSTINST'
#!/bin/sh
# Enable the two units the application owns, and make the directories it writes to.
set -e
mkdir -p /var/lib/herm-os /var/log/herm-os /var/lib/herm
chmod 0755 /var/lib/herm-os /var/log/herm-os /var/lib/herm
if [ -f /etc/systemd/system/herm-os-selftest.service ]; then
    mkdir -p /etc/systemd/system/graphical.target.wants
    ln -sf /etc/systemd/system/herm-os-selftest.service \
        /etc/systemd/system/graphical.target.wants/herm-os-selftest.service
fi
if [ -f /usr/lib/systemd/system/herm-os-heal.timer ]; then
    mkdir -p /etc/systemd/system/timers.target.wants
    ln -sf /usr/lib/systemd/system/herm-os-heal.timer \
        /etc/systemd/system/timers.target.wants/herm-os-heal.timer
fi
chmod 0755 /usr/local/bin/herm /usr/local/bin/herm-gui /usr/local/bin/herm-os-selftest \
    /usr/local/bin/herm-os-heal /usr/local/bin/herm-store /usr/local/bin/herm-security \
    /usr/local/bin/herm-security-check /usr/local/bin/herm-set-wallpaper \
    /usr/local/libexec/herm-store-helper /usr/local/libexec/herm-security-helper 2>/dev/null || true
systemctl daemon-reload >/dev/null 2>&1 || true
exit 0
POSTINST
chmod 0755 "$ROOT/DEBIAN/postinst"

cat > "$ROOT/DEBIAN/prerm" <<'PRERM'
#!/bin/sh
set -e
rm -f /etc/systemd/system/graphical.target.wants/herm-os-selftest.service
rm -f /etc/systemd/system/timers.target.wants/herm-os-heal.timer
systemctl daemon-reload >/dev/null 2>&1 || true
exit 0
PRERM
chmod 0755 "$ROOT/DEBIAN/prerm"

dpkg-deb --build --root-owner-group "$ROOT" "$OUT/$PKG" >/dev/null
echo "make-herm-deb: $OUT/$PKG ($(du -h "$OUT/$PKG" | cut -f1), $(dpkg-deb -f "$OUT/$PKG" Installed-Size) KiB installed)"
dpkg-deb -c "$OUT/$PKG" | awk '{print $6}' | grep -c . | xargs -I{} echo "make-herm-deb: {} files in the package"
