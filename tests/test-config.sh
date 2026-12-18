#!/bin/bash
# Validate the desktop and branding configuration files that end up in the ISO:
# XML must parse, .desktop files must have the required keys, and every path the
# branding refers to must exist in the repository.
set -uo pipefail
cd "$(dirname "$0")/.."

python3 - <<'PY'
import glob
import os
import sys
import xml.etree.ElementTree as ET

errors = []

for path in sorted(glob.glob("core/live-build/config/includes.chroot/**/*.xml", recursive=True)):
    try:
        ET.parse(path)
    except ET.ParseError as exc:
        errors.append("%s: invalid XML: %s" % (path, exc))

required = {"Type", "Name", "Exec"}
for path in sorted(glob.glob("core/live-build/config/includes.chroot/**/*.desktop", recursive=True)):
    keys = set()
    for line in open(path, encoding="utf-8"):
        if "=" in line and not line.startswith("#"):
            keys.add(line.split("=", 1)[0].strip())
    missing = required - keys
    if missing:
        errors.append("%s: missing desktop keys %s" % (path, sorted(missing)))

for path in [
    "themes/herm-logo/herm-logo.svg",
    "themes/herm-logo/herm-logo.png",
    "themes/herm-wallpaper/herm-wallpaper-2560x1440.png",
    "themes/herm-plymouth/herm.plymouth",
    "themes/herm-plymouth/herm.script",
    "themes/herm-theme/index.theme",
    "themes/herm-theme/gtk-3.0/gtk.css",
    "themes/herm-theme/gtk-4.0/gtk.css",
    "system-manager/herm-welcome/herm-welcome.py",
    "cybersecurity/herm-security-check/herm-security-check",
    "ai/herm-assistant/herm-assistant.py",
    "ai/herm-assistant/herm-assistant.desktop",
    "system-manager/herm-system/herm-system.py",
    "system-manager/herm-system/herm-system.desktop",
    "system-manager/herm-system/herm-system-helper",
]:
    if not os.path.exists(path):
        errors.append("missing branding file: %s" % path)

# every image the plymouth theme loads must exist next to it
script = "themes/herm-plymouth/herm.script"
if os.path.exists(script):
    for line in open(script, encoding="utf-8"):
        if 'Image("' in line:
            name = line.split('Image("', 1)[1].split('"', 1)[0]
            if name != "logo.png":
                errors.append("%s: unexpected image %s" % (script, name))

# the wallpaper and logo the configs point at must exist in the staged tree names
for path, needle in [
    ("core/live-build/config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml",
     "/usr/share/backgrounds/herm/herm-wallpaper.png"),
    ("core/live-build/config/includes.chroot/etc/lightdm/lightdm-gtk-greeter.conf",
     "/usr/share/backgrounds/herm/herm-wallpaper.png"),
]:
    if needle not in open(path, encoding="utf-8").read():
        errors.append("%s: does not reference %s" % (path, needle))

# window decorations: xfwm4 must use the HERM theme, and the theme must ship its assets
xfwm_xml = "core/live-build/config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml"
if 'name="theme" type="string" value="Herm-Dark"' not in open(xfwm_xml, encoding="utf-8").read():
    errors.append("%s: xfwm4 still uses the stock Default theme" % xfwm_xml)
for asset in ("themerc", "title-1-active.png", "top-left-active.png"):
    path = os.path.join("themes/herm-theme/xfwm4", asset)
    if not os.path.exists(path):
        errors.append("%s: missing from the xfwm4 theme" % path)

if errors:
    for e in errors:
        print("FAIL:", e)
    sys.exit(1)
print("test-config: OK")
PY
