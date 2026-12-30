#!/bin/sh
# LineOS Lite packages - Copyright (c) Line Inc. License: GPL-3.0-only.
# https://lineinc.ro
#
# Builds every package of the "lineos" repository (lineos/*) for one
# architecture and signs the repository. Runs inside an Alpine container of
# that architecture and Alpine release (alpine:3.25 for x86_64,
# --platform linux/386 for x86; any newer alpine:3.x for the next release):
#
#   build-packages.sh <source dir> <output dir> <private key>
#
# Result: <output dir>/lineos/<arch>/*.apk + APKINDEX.tar.gz (signed), and the
# Education Edition repository <output dir>/lineos-edu/<arch>/ (lineos-edu/*:
# lineos-lite-edu, veyon), updated on its own page.
# LINEOS_PKGREL sets the release of every package (CI: run number, so it only
# goes up and a rebuild against newer Alpine libraries reaches the users).
set -eu
SRC=$(readlink -f "$1"); OUT=$(readlink -f "$2"); KEY=$(readlink -f "$3")
KEYNAME=lineos-lite.rsa
# build order: dependencies first (LINEOS_PKGS / LINEOS_EDU_PKGS: only these)
PKGS="${LINEOS_PKGS-calamares lineos-lite-keys lineos-lite-branding lineos-lite-crash lineos-lite-account lineos-lite-settings lineos-lite-setup lineos-lite-welcome lineos-lite-secureboot
	lineos-lite-firmware lineos-lite-hardware lineos-lite-vm lineos-lite-desktop lineos-lite-env lineos-lite-calamares lineos-lite-live}"
EDU_PKGS="${LINEOS_EDU_PKGS-lineos-lite-edu veyon}"

BRANCH=v$(cut -d. -f1,2 /etc/alpine-release)
# alpine-sdk; mkinitfs + patch: lineos-lite-branding makes the LineOS Lite init
# from the init of Alpine's current mkinitfs
apk add -q alpine-sdk sudo mkinitfs patch
id build >/dev/null 2>&1 || { adduser -D build; addgroup build abuild; }
echo "build ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/build
install -d -o build /home/build/.abuild
install -m600 -o build "$KEY" /home/build/.abuild/$KEYNAME
openssl rsa -in "$KEY" -pubout -out /home/build/.abuild/$KEYNAME.pub 2>/dev/null
cp /home/build/.abuild/$KEYNAME.pub /etc/apk/keys/
# DISTFILES_MIRROR: Alpine's copy of every source (gitlab.alpinelinux.org
# refuses downloads from CI machines)
printf 'PACKAGER_PRIVKEY=/home/build/.abuild/%s\nPACKAGER="Line Inc. <packages@lineinc.ro>"\nDISTFILES_MIRROR=https://distfiles.alpinelinux.org/distfiles/%s\n' \
	"$KEYNAME" "$BRANCH" > /home/build/.abuild/abuild.conf
chown build /home/build/.abuild/abuild.conf
mkdir -p "$OUT"; chown build "$OUT"
grep -q "^$OUT/lineos\$" /etc/apk/repositories || echo "$OUT/lineos" >> /etc/apk/repositories

rm -rf /tmp/aports; mkdir -p /tmp/aports/lineos /tmp/aports/lineos-edu
cp -a "$SRC"/lineos/. /tmp/aports/lineos/
cp -a "$SRC"/lineos-edu/. /tmp/aports/lineos-edu/
chown -R build /tmp/aports
# Line Browser takes hours to compile, so it is not built here: its packages
# (linebrowser repository: desktop/alpine) are files of the Line Browser
# release, signed with the same key. LINEBROWSER_APK: a local package instead.
ARCH=$(apk --print-arch); . "$SRC"/lineos-lite/linebrowser.env
install -d -o build "$OUT/lineos" "$OUT/lineos/$ARCH"
LB=$OUT/lineos/$ARCH/linebrowser-$LINEBROWSER_VERSION-r$LINEBROWSER_PKGREL.apk
echo "==> linebrowser $LINEBROWSER_VERSION"
if [ -n "${LINEBROWSER_APK:-}" ]; then
	cp "$LINEBROWSER_APK" "$LB"
else
	wget -q -O "$LB" "$LINEBROWSER_URL/v$LINEBROWSER_VERSION/linebrowser-$LINEBROWSER_VERSION-r$LINEBROWSER_PKGREL-alpine-$BRANCH-$ARCH.apk" \
		|| { echo "ERROR: no Line Browser $LINEBROWSER_VERSION package for Alpine $BRANCH $ARCH" >&2; exit 1; }
fi
apk verify "$LB" || { echo "ERROR: the Line Browser package is not signed with the LineOS Lite key" >&2; exit 1; }
chown build "$LB"
for p in $PKGS; do
	echo "==> $p"
	# LineOS Lite packages (scripts, artwork, meta packages) need nothing to
	# build: -d skips installing their runtime dependencies (the whole desktop)
	case $p in lineos-lite-*) opt=-d ;; *) opt=-r ;; esac
	su build -c "cd /tmp/aports/lineos/$p && abuild checksum && REPODEST='$OUT' LINEOS_PKGREL='${LINEOS_PKGREL:-0}' abuild $opt"
	# a build may remove lineos-lite-keys again (installed as dependency)
	cp /home/build/.abuild/$KEYNAME.pub /etc/apk/keys/
done
grep -q "^$OUT/lineos-edu\$" /etc/apk/repositories || echo "$OUT/lineos-edu" >> /etc/apk/repositories
for p in $EDU_PKGS; do
	echo "==> $p (Education Edition)"
	case $p in lineos-lite-*) opt=-d ;; *) opt=-r ;; esac
	su build -c "cd /tmp/aports/lineos-edu/$p && abuild checksum && REPODEST='$OUT' LINEOS_PKGREL='${LINEOS_PKGREL:-0}' abuild $opt"
	cp /home/build/.abuild/$KEYNAME.pub /etc/apk/keys/
done
echo "==> done:"; ls "$OUT"/lineos/*/ "$OUT"/lineos-edu/*/
