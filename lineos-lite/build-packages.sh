#!/bin/sh
# LineOS Lite packages - Copyright (c) Line Inc. All rights reserved.
# https://lineinc.ro
#
# Builds every package of the "lineos" repository (lineos/*) for one
# architecture and signs the repository. Runs inside an Alpine container of
# that architecture (alpine:3.25 for x86_64, --platform linux/386 for x86):
#
#   build-packages.sh <source dir> <output dir> <private key>
#
# Result: <output dir>/lineos/<arch>/*.apk + APKINDEX.tar.gz (signed).
# LINEOS_PKGREL sets the release of the LineOS Lite packages (CI: commit count).
set -eu
SRC=$(readlink -f "$1"); OUT=$(readlink -f "$2"); KEY=$(readlink -f "$3")
KEYNAME=lineos-lite.rsa
# build order: dependencies first
PKGS="mkinitfs calamares lineos-lite-keys lineos-lite-branding lineos-lite-welcome
	lineos-lite-firmware lineos-lite-desktop lineos-lite-calamares lineos-lite-live"

apk add -q alpine-sdk sudo
id build >/dev/null 2>&1 || { adduser -D build; addgroup build abuild; }
echo "build ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/build
install -d -o build /home/build/.abuild
install -m600 -o build "$KEY" /home/build/.abuild/$KEYNAME
openssl rsa -in "$KEY" -pubout -out /home/build/.abuild/$KEYNAME.pub 2>/dev/null
cp /home/build/.abuild/$KEYNAME.pub /etc/apk/keys/
# DISTFILES_MIRROR: Alpine's copy of every source (gitlab.alpinelinux.org
# refuses downloads from CI machines)
printf 'PACKAGER_PRIVKEY=/home/build/.abuild/%s\nPACKAGER="Line Inc. <packages@lineinc.ro>"\nDISTFILES_MIRROR=https://distfiles.alpinelinux.org/distfiles/v3.25\n' \
	"$KEYNAME" > /home/build/.abuild/abuild.conf
chown build /home/build/.abuild/abuild.conf
mkdir -p "$OUT"; chown build "$OUT"
grep -q "^$OUT/lineos\$" /etc/apk/repositories || echo "$OUT/lineos" >> /etc/apk/repositories

rm -rf /tmp/aports; mkdir -p /tmp/aports/lineos
cp -a "$SRC"/lineos/. /tmp/aports/lineos/
chown -R build /tmp/aports
for p in $PKGS; do
	echo "==> $p"
	# LineOS Lite packages (scripts, artwork, meta packages) need nothing to
	# build: -d skips installing their runtime dependencies (the whole desktop)
	case $p in lineos-lite-*) opt=-d ;; *) opt=-r ;; esac
	su build -c "cd /tmp/aports/lineos/$p && abuild checksum && REPODEST='$OUT' LINEOS_PKGREL='${LINEOS_PKGREL:-0}' abuild $opt"
	# a build may remove lineos-lite-keys again (installed as dependency)
	cp /home/build/.abuild/$KEYNAME.pub /etc/apk/keys/
done
echo "==> done:"; ls "$OUT"/lineos/*/
