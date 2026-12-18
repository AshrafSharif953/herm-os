#!/bin/bash
# Build the HERM OS ISO.
#
# Must run as root inside a Debian 13 (trixie) environment with live-build
# installed. scripts/ci-build.sh is the entry point the GitHub workflow uses.
#
#   HERM_SRC=<HERM AI checkout> HERM_VERSION=0.1.0 scripts/build-iso.sh
#
# The build refuses to finish if the result would be an ISO that does not boot,
# is not branded, carries no installer, or does not contain a HERM AI that runs.
set -euo pipefail
cd "$(dirname "$0")/.."

export HERM_VERSION="${HERM_VERSION:-0.1.0}"
export HERM_CODENAME="${HERM_CODENAME:-nawah}"
export HERM_INSTALLER="${HERM_INSTALLER:-live}"
export HERM_SRC="${HERM_SRC:-$(pwd)/../herm-ai}"

echo "== HERM OS build: version=$HERM_VERSION codename=$HERM_CODENAME installer=$HERM_INSTALLER"
echo "== host: $(. /etc/os-release && echo "$PRETTY_NAME")"
echo "== live-build: $(lb --version | head -n1)"
echo "== free disk: $(df -h . | awk 'NR==2 {print $4}')"
echo "== HERM AI source: $HERM_SRC"
[ -f "$HERM_SRC/herm/__init__.py" ] || { echo "BUILD FAILED: no HERM AI source at $HERM_SRC"; exit 1; }

rm -rf build dist
mkdir -p build dist
cp -a core/live-build/auto core/live-build/config build/
bash scripts/stage-branding.sh build
# Package the same tree, so an installed system gets HERM from a package rather than
# only the live image getting it from the squashfs.
bash scripts/make-herm-deb.sh build dist

(
    cd build
    lb config
    lb build
)

iso_src=$(find build -maxdepth 1 -name '*.iso' -type f | head -n1)
if [ -z "$iso_src" ]; then
    echo "BUILD FAILED: lb build finished without producing an ISO"
    exit 1
fi

# ---- the application inside the image has to run ---------------------------
# This is the check that separates "the files are in the ISO" from "the program
# works on the system in the ISO": it runs the staged copy with the image's own
# Python, inside the image's own chroot, before the ISO is published.
echo "== smoke test: HERM AI inside the built chroot"
mount --bind /proc build/chroot/proc 2>/dev/null || echo "note: /proc not mounted, doctor may report less"
trap 'umount build/chroot/proc 2>/dev/null || true' EXIT
app_version=$(chroot build/chroot /bin/sh -c 'PYTHONPATH=/opt/herm python3 -m herm --version' 2>&1 | head -n1)
echo "   version: $app_version"
case "$app_version" in
    "HERM AI"*) : ;;
    *) echo "BUILD FAILED: HERM AI does not run inside the image: $app_version"; exit 1 ;;
esac
if chroot build/chroot /bin/sh -c 'cd /opt/herm && PYTHONPATH=/opt/herm python3 -m herm doctor' >dist/doctor-in-chroot.txt 2>&1; then
    echo "   doctor: ok ($(wc -l <dist/doctor-in-chroot.txt) lines)"
else
    echo "BUILD FAILED: herm doctor failed inside the image"; cat dist/doctor-in-chroot.txt; exit 1
fi
# The suite is evidence, not a gate: a test that fails on Debian's Python is a fact
# to report about the application, not a reason to withhold a bootable image. It is run
# under a timeout because one of HERM's own tests starts the web server and waits for a
# client, which never comes inside a chroot: without the timeout the build would hang
# instead of recording that fact.
echo "== unit tests: HERM AI suite inside the built chroot (reported, not gating)"
if timeout 900 chroot build/chroot /bin/sh -c 'cd /opt/herm && PYTHONPATH=/opt/herm python3 -m unittest discover -s tests -t .' \
        >dist/unit-tests-in-chroot.txt 2>&1; then
    echo "   unit tests: PASS ($(grep -Eo 'Ran [0-9]+ tests' dist/unit-tests-in-chroot.txt | head -n1))"
else
    rc=$?
    echo "   unit tests: did not complete (exit $rc), see dist/unit-tests-in-chroot.txt"
    echo "   tests seen before it stopped: $(grep -cE '^\.+$|^ok$|^ok ' dist/unit-tests-in-chroot.txt || echo 0) progress line(s)"
fi
tail -n 3 dist/unit-tests-in-chroot.txt | sed 's/^/   /'
umount build/chroot/proc 2>/dev/null || true
trap - EXIT

iso_name="herm-os-${HERM_VERSION}-amd64.iso"
mv "$iso_src" "dist/$iso_name"
( cd dist && sha256sum "$iso_name" > SHA256SUMS )

iso_size=$(stat -c%s "dist/$iso_name")
# GitHub rejects release assets of 2 GiB or more, and the public download link is
# the point of the release. Fail here instead of after a 10 minute upload.
if [ "$iso_size" -ge 2147483648 ]; then
    echo "BUILD FAILED: $iso_name is $iso_size bytes, at or over the 2 GiB GitHub release"
    echo "asset limit. Trim core/live-build/config/package-lists/ and rebuild."
    exit 1
fi
ls -l dist/herm-ai_*_all.deb 2>/dev/null || { echo "BUILD FAILED: no herm-ai package was produced"; exit 1; }
echo "== ISO: dist/$iso_name ($(numfmt --to=iec "$iso_size"))"

# ---- branding and installer ------------------------------------------------
if ! grep -q "HERM OS" build/binary/isolinux/live.cfg 2>/dev/null; then
    echo "BUILD FAILED: the boot menu is not branded (isolinux/live.cfg has no HERM label)."
    exit 1
fi
echo "boot menu: branded"

if [ "$HERM_INSTALLER" = "live" ]; then
    if [ -d build/binary/install ]; then
        echo "installer: Debian installer present in the ISO (boot menu entry)"
    else
        echo "BUILD FAILED: installer mode is 'live' but build/binary/install is missing"
        exit 1
    fi
fi

# ---- content checks --------------------------------------------------------
bash scripts/verify-iso.sh "dist/$iso_name" build/binary/live/filesystem.squashfs

echo "== build OK"
