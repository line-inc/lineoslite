#!/usr/bin/env bash
# LineOS Lite ISO build - Copyright (c) Line Inc. All rights reserved.
# https://lineinc.ro
#
# Builds the LineOS Lite live ISO in a throw-away Alpine container (Docker):
#
#   lineos-lite/build-iso.sh <x86|x86_64> [outdir] [lineos repo]
#
#   lineos repo: the signed "lineos" package repository; a local folder
#   (containing lineos/<arch>/) or the published one (default):
#   https://line-inc.github.io/lineoslite/v3.25
#
# Result: <outdir>/LineOS-Lite-1.0-<arch>.iso (+ .sha256)
set -euo pipefail
ARCH="${1:?usage: $0 <x86|x86_64> [outdir] [repo]}"
SRC="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$(mkdir -p "${2:-$SRC/out}" && cd "${2:-$SRC/out}" && pwd)"
REPO="${3:-https://line-inc.github.io/lineoslite/v3.25}"
ALPINE=v3.25
TAG="${LINEOS_LITE_VERSION:-1.0}"
PLATFORM=linux/amd64; [[ $ARCH == x86 ]] && PLATFORM=linux/386

mounts=(-v "$SRC:/src:ro" -v "$OUT:/out")
if [[ -d $REPO ]]; then
	mounts+=(-v "$(cd "$REPO" && pwd):/repo:ro"); REPO=/repo
fi

docker run --rm --privileged --platform "$PLATFORM" "${mounts[@]}" \
	-e TAG="$TAG" -e ALPINE="$ALPINE" -e REPO="$REPO" -e OUT_UID="$(id -u)" \
	alpine:"${ALPINE#v}" sh -euc '
	M=https://dl-cdn.alpinelinux.org/alpine
	printf "%s\n" "$M/$ALPINE/main" "$M/$ALPINE/community" "$REPO/lineos" > /etc/apk/repositories
	install -Dm644 /src/lineos/lineos-lite-keys/lineos-lite.rsa.pub /etc/apk/keys/lineos-lite.rsa.pub
	apk add -q --no-progress alpine-sdk alpine-conf syslinux xorriso squashfs-tools \
		grub grub-efi mtools dosfstools doas fakeroot
	# the LineOS Lite mkinitfs (boot splash) builds the initramfs of the ISO
	apk add -q --no-progress "mkinitfs>3.15.0-r99"
	adduser -D build && addgroup build abuild
	echo "permit nopass build" > /etc/doas.d/build.conf
	cp -a /src /home/build/lineoslite && chown -R build /home/build/lineoslite
	# key that signs the modloop of the ISO (made for this build only)
	su build -c "abuild-keygen -a -i -n >/dev/null 2>&1"
	mkdir -p /tmp/work /tmp/iso && chown build /tmp/work /tmp/iso
	su build -c "cd /home/build/lineoslite/scripts && sh ./mkimage.sh \
		--profile lineoslite --hostkeys --arch $(apk --print-arch) --tag $TAG \
		--workdir /tmp/work --outdir /tmp/iso \
		--repository $M/$ALPINE/main --repository $M/$ALPINE/community \
		--repository $REPO/lineos"
	cd /tmp/iso
	for f in *.iso; do sha256sum "$f" > "$f.sha256"; done
	cp -f *.iso *.iso.sha256 /out/
	chown "$OUT_UID" /out/*
	ls -la /out
'
