#!/bin/sh
# LineOS Lite repository check - Copyright (c) Line Inc. License: GPL-3.0-only.
# https://lineinc.ro
#
# Checks that a "lineos" repository still works with the current Alpine Linux
# packages of a release: the whole LineOS Lite system installs, the installer
# (Calamares, built by us against Alpine's Qt/KDE libraries) finds every
# library and starts, and the LineOS Lite init builds a working initramfs.
# Runs inside a throw-away Alpine container of that release and architecture:
#
#   check-repo.sh <repository: URL or folder containing lineos/<arch>> <public key>
#
# Exit code: 0 = works, 1 = broken (rebuild or fix needed),
#            3 = works, but the LineOS Lite init is based on an older Alpine
#                mkinitfs than the current one (rebuild to follow Alpine)
set -eu
REPO="$1"; KEY="$2"
BRANCH=v$(cut -d. -f1,2 /etc/alpine-release)
M=https://dl-cdn.alpinelinux.org/alpine
fail() { echo "CHECK FAILED: $*" >&2; exit 1; }

printf '%s\n' "$M/$BRANCH/main" "$M/$BRANCH/community" "$REPO/lineos" > /etc/apk/repositories
cp "$KEY" /etc/apk/keys/
apk update -q || fail "repositories not reachable"
# a container has no boot disk: GRUB's trigger (grub-mkconfig) cannot work here
echo "disable_trigger=1" > /etc/update-grub.conf

echo "==> the whole LineOS Lite system installs ($BRANCH, $(apk --print-arch))"
out=$(apk add -q --no-progress lineos-lite-live lineos-lite-firmware linux-lts 2>&1) \
	|| { echo "$out" | tail -20; fail "apk add lineos-lite-live"; }
apk info -e lineos-lite-live calamares lineos-lite-desktop >/dev/null || fail "packages missing after install"

echo "==> every installer library resolves"
missing=$( { ldd /usr/bin/calamares; find /usr/lib/calamares /usr/lib/libcalamares* -name '*.so*' -type f -exec ldd {} \; ; } 2>&1 | grep "not found" | sort -u || true)
[ -z "$missing" ] || fail "Calamares libraries missing:
$missing"

echo "==> the installer starts"
QT_QPA_PLATFORM=offscreen timeout 60 calamares --version || fail "calamares --version"

echo "==> Line Browser starts, the apps have their Line names"
missing=$(ldd /usr/lib/linebrowser/libxul.so 2>&1 | grep "not found" | grep -v "lib\(mozsandbox\|gkcodecs\|lgpllibs\|mozsqlite3\|mozgtk\|mozwayland\).so" || true)
[ -z "$missing" ] || fail "Line Browser libraries missing:
$missing"
linebrowser --version | grep -q LineBrowser || fail "linebrowser --version"
grep -q "^Name=Line Files" /usr/local/share/applications/thunar.desktop || fail "lineos-app-names"

echo "==> the LineOS Lite init builds an initramfs"
INIT=/usr/share/lineos-lite/initramfs-init
[ -x "$INIT" ] || fail "$INIT missing"
sh -n "$INIT" || fail "$INIT syntax"
kver=$(ls /lib/modules | head -1)
mkinitfs -i "$INIT" -F "base lineos-plymouth squashfs" -o /tmp/initramfs "$kver" \
	|| fail "mkinitfs with the LineOS Lite init"
mkdir -p /tmp/unpacked; cd /tmp/unpacked
gzip -dc /tmp/initramfs 2>/dev/null | cpio -id 2>/dev/null \
	|| zstd -dc /tmp/initramfs 2>/dev/null | cpio -id 2>/dev/null || true
grep -q lineos_live_mount init || fail "initramfs has no LineOS Lite init"
[ -e usr/sbin/plymouthd ] || fail "initramfs has no plymouthd (lineos-plymouth feature)"

echo "==> LineOS Lite is OK on $BRANCH $(apk --print-arch)"
base=$(cat /usr/share/lineos-lite/initramfs-init.base 2>/dev/null || echo unknown)
cur=$(apk list -I mkinitfs 2>/dev/null | cut -d' ' -f1)
if [ "$base" != "$cur" ]; then
	echo "NOTE: LineOS Lite init made from $base, Alpine now has $cur (rebuild to follow it)"
	exit 3
fi
exit 0
