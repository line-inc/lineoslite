#!/bin/sh -e
# LineOS Lite - Copyright (c) Line Inc. All rights reserved. https://lineinc.ro
#
# Generates the overlay (apkovl) of the LineOS Lite live ISO: the packages
# installed at boot (/etc/apk/world) and the OpenRC services of the live
# system. Everything else comes from the LineOS Lite packages.

HOSTNAME="$1"
if [ -z "$HOSTNAME" ]; then
	echo "usage: $0 hostname"
	exit 1
fi

cleanup() {
	rm -rf "$tmp"
}

makefile() {
	OWNER="$1"
	PERMS="$2"
	FILENAME="$3"
	cat > "$FILENAME"
	chown "$OWNER" "$FILENAME"
	chmod "$PERMS" "$FILENAME"
}

rc_add() {
	mkdir -p "$tmp"/etc/runlevels/"$2"
	ln -sf /etc/init.d/"$1" "$tmp"/etc/runlevels/"$2"/"$1"
}

tmp="$(mktemp -d)"
trap cleanup EXIT

mkdir -p "$tmp"/etc

makefile root:root 0644 "$tmp"/etc/hostname <<EOT
$HOSTNAME
EOT

makefile root:root 0644 "$tmp"/etc/hosts <<EOT
127.0.0.1	$HOSTNAME localhost
::1		$HOSTNAME localhost
EOT

mkdir -p "$tmp"/etc/network
makefile root:root 0644 "$tmp"/etc/network/interfaces <<EOT
auto lo
iface lo inet loopback
EOT

# packages installed into the live system at boot (all are on the ISO);
# lineos-lite-live pulls in the whole LineOS Lite desktop and the installer
mkdir -p "$tmp"/etc/apk
makefile root:root 0644 "$tmp"/etc/apk/world <<EOT
alpine-base
lineos-lite-live
openssl
EOT

# devices: udev (needed by Xorg / libinput) instead of mdev
rc_add devfs sysinit
rc_add dmesg sysinit
rc_add udev sysinit
rc_add udev-trigger sysinit
rc_add udev-settle sysinit
rc_add lineos-plymouth sysinit

rc_add hwclock boot
rc_add modules boot
rc_add sysctl boot
rc_add hostname boot
rc_add bootmisc boot
rc_add syslog boot
rc_add lineos-hardware boot

rc_add udev-postmount default
rc_add dbus default
rc_add elogind default
rc_add networkmanager default
rc_add chronyd default
rc_add earlyoom default
rc_add bluetooth default
rc_add cupsd default
rc_add lineos-live default
rc_add lineos-vm default
rc_add lineos-plymouth-quit default
rc_add lightdm default

rc_add mount-ro shutdown
rc_add killprocs shutdown
rc_add savecache shutdown

tar -c -C "$tmp" etc | gzip -9n > $HOSTNAME.apkovl.tar.gz
