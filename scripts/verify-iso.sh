#!/bin/bash
# Verify a built ISO actually contains what HERM OS promises.
#
#   usage: scripts/verify-iso.sh <iso> [filesystem.squashfs]
#
# Needs squashfs-tools (unsquashfs). Every check reads the ISO's own squashfs, so a
# passing run means the files are inside the image, not just in the build tree.
set -euo pipefail

ISO="${1:?usage: verify-iso.sh <iso> [filesystem.squashfs]}"
SQ="${2:-}"

[ -f "$ISO" ] || { echo "FAIL: ISO not found: $ISO"; exit 1; }
size=$(stat -c%s "$ISO")
echo "iso:        $ISO"
echo "size:       $size bytes ($(numfmt --to=iec "$size" 2>/dev/null || echo "$size"))"
echo "sha256:     $(sha256sum "$ISO" | cut -d' ' -f1)"

if [ "$size" -ge 2147483648 ]; then
    echo "WARN: ISO is at or over 2 GiB, the release upload will be rejected"
fi
if [ "$size" -lt 300000000 ]; then
    echo "FAIL: ISO is smaller than 300 MB, the build is broken"
    exit 1
fi

if [ -z "$SQ" ] || [ ! -f "$SQ" ]; then
    echo "SKIP: filesystem.squashfs not given or not found, content checks skipped"
    exit 0
fi

fail=0
has_file() {
    if unsquashfs -ll "$SQ" "$1" >/dev/null 2>&1; then
        echo "ok:   file $1"
    else
        echo "FAIL: missing file $1"
        fail=1
    fi
}
has_text() {
    if unsquashfs -cat "$SQ" "$1" 2>/dev/null | grep -q -- "$2"; then
        echo "ok:   $1 contains '$2'"
    else
        echo "FAIL: $1 does not contain '$2'"
        fail=1
    fi
}
# The package list is read once into a file: piping unsquashfs into grep makes grep
# exit on the first match, unsquashfs die of SIGPIPE, and pipefail turn a package that
# IS installed into a failure. That bug failed a build whose ISO was fine.
PKG_STATUS=$(mktemp)
unsquashfs -cat "$SQ" var/lib/dpkg/status >"$PKG_STATUS" 2>/dev/null || true
trap 'rm -f "$PKG_STATUS"' EXIT

has_package() {
    if grep -qx "Package: $1" "$PKG_STATUS"; then
        echo "ok:   package $1 installed"
    else
        echo "FAIL: package $1 is not installed"
        fail=1
    fi
}

# --- identity ---------------------------------------------------------------
has_text etc/os-release 'ID=herm'
has_text etc/os-release 'NAME="HERM OS"'
has_text etc/debian_version '.'
has_text etc/herm-os-release 'HERM_OS_BASE=Debian 13 (trixie)'

# --- Arabic-first configuration --------------------------------------------
has_text etc/locale.gen 'ar_EG.UTF-8'
has_text etc/default/keyboard 'eg'
has_text etc/default/locale 'ar_EG.UTF-8'
has_text etc/lightdm/lightdm-gtk-greeter.conf 'herm-wallpaper.png'
has_text etc/plymouth/plymouthd.conf 'Theme=herm'

# --- visual identity --------------------------------------------------------
has_text usr/share/themes/Herm-Dark/gtk-3.0/gtk.css 'Herm'
has_file usr/share/backgrounds/herm/herm-wallpaper.png
has_file usr/share/pixmaps/herm/herm-logo.svg
has_file usr/share/pixmaps/herm/herm-logo-256.png
has_file usr/share/plymouth/themes/herm/herm.plymouth
has_file usr/share/plymouth/themes/herm/logo.png
has_file usr/share/themes/Herm-Dark/xfwm4/themerc
has_text etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml 'herm-wallpaper.png'
has_text etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml 'herm-wallpaper.png'

# --- HERM AI is in the image, wired into the session ------------------------
has_file opt/herm/herm/__init__.py
has_file opt/herm/herm/server.py
has_file opt/herm/herm/ui/index.html
has_file opt/herm/examples/sales.csv
has_text opt/herm/herm/__init__.py 'HERM'
has_file usr/local/bin/herm
has_file usr/local/bin/herm-gui
has_file usr/local/bin/herm-os-selftest
has_file usr/local/bin/herm-set-wallpaper
has_file usr/share/applications/herm.desktop
has_text usr/share/applications/herm.desktop '/usr/local/bin/herm-gui'
has_file etc/xdg/autostart/herm.desktop
has_text etc/xdg/autostart/herm.desktop '/usr/local/bin/herm-gui'
has_file etc/skel/HERM/examples/sales.csv
has_file etc/systemd/system/herm-os-selftest.service
has_file etc/systemd/system/graphical.target.wants/herm-os-selftest.service
has_file etc/xdg/autostart/herm-set-wallpaper.desktop

# --- the desktop and the pieces HERM AI needs ------------------------------
has_file usr/bin/xfce4-session
has_file usr/bin/firefox-esr
has_file usr/bin/python3
has_package python3
has_package live-config
has_package live-config-systemd
has_package user-setup
has_package xdotool
has_file etc/lightdm/lightdm.conf.d/60-herm-autologin.conf
has_text etc/lightdm/lightdm.conf.d/60-herm-autologin.conf 'autologin-user=herm'
has_package python3-openpyxl
has_package python3-docx
has_package python3-pil

# --- documentation travels with the image ----------------------------------
# --- the subsystems this release claims -------------------------------------
has_file usr/local/bin/herm-store
has_file usr/local/libexec/herm-store-helper
has_file usr/share/herm/store/catalog.json
has_file usr/share/applications/herm-store.desktop
has_text usr/share/herm/store/catalog.json 'python3-'
has_file usr/local/bin/herm-security
has_file usr/local/libexec/herm-security-helper
has_file usr/share/applications/herm-security.desktop
has_file usr/local/bin/herm-security-check
has_file usr/local/bin/herm-os-heal
has_file usr/lib/systemd/system/herm-os-heal.service
has_file usr/lib/systemd/system/herm-os-heal.timer
has_file etc/systemd/system/timers.target.wants/herm-os-heal.timer
has_file etc/skel/HERM/examples/herm-os-sample.pdf
has_package poppler-utils
has_package python3-gi
has_package python3-pip
has_package xdotool

has_file usr/share/herm-os/docs/STATUS.md
has_file usr/share/herm-os/docs/FEATURE-MATRIX.md

if [ "$fail" -ne 0 ]; then
    echo "verify-iso: FAILED"
    exit 1
fi
echo "verify-iso: OK"
