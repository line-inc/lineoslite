# LineOS Lite 1.0 - Copyright (c) Line Inc. All rights reserved.
# https://lineinc.ro
#
# Live ISO profile: Alpine Linux base, Xfce desktop, LineOS Lite branding,
# boot animation and installer. For x86 (32-bit, i586) and x86_64.
# Built by lineos-lite/build-iso.sh (needs the "lineos" repository and the
# LineOS Lite mkinitfs on the build machine).

profile_lineoslite() {
	profile_standard
	title="LineOS Lite"
	desc="LineOS Lite 1.0 by Line Inc.
		Lightweight Xfce desktop on Alpine Linux.
		Live system with installer."
	profile_abbrev="lite"
	image_ext="iso"
	output_format="iso"
	output_filename="LineOS-Lite-${RELEASE}-${ARCH}.iso"
	arch="x86 x86_64"
	hostname="lineos"
	apkovl="genapkovl-lineoslite.sh"
	volid_prefix="LINEOS"
	boot_title="LineOS Lite 1.0"
	kernel_flavors="lts"
	kernel_addons=
	boot_addons="amd-ucode intel-ucode"
	initrd_ucode="/boot/amd-ucode.img /boot/intel-ucode.img"
	# boot splash in the initramfs (patched mkinitfs, "plymouth" feature);
	# no "kms": the graphics firmware is only in the modloop
	initfs_features="$initfs_features plymouth"
	modloop_addons="mkinitfs plymouth plymouth-drm lineos-lite-branding"
	# live system: compressed image boot/lineos-lite.sfs + RAM layer (patched init)
	initfs_features="$initfs_features squashfs"
	initfs_cmdline="modules=loop,squashfs,sd-mod,usb-storage lineos_live=/boot/lineos-lite.sfs quiet splash EINFO_QUIET=YES vt.global_cursor_default=0"
	kernel_cmdline="vga=current loglevel=3"

	# BIOS: graphical LineOS Lite menu
	syslinux_timeout=50
	syslinux_prompt=0
	syslinux_extra_files="vesamenu.c32"
	syslinux_menu="UI vesamenu.c32
MENU TITLE LineOS Lite 1.0 by Line Inc. - https://lineinc.ro
MENU BACKGROUND splash.png
MENU RESOLUTION 640 480
MENU WIDTH 78
MENU MARGIN 4
MENU ROWS 4
MENU VSHIFT 12
MENU TABMSGROW 18
MENU CMDLINEROW 18
MENU TIMEOUTROW 20
MENU COLOR border       30;44   #40ffffff #a0000000 std
MENU COLOR title        1;36;44 #ff39c653 #a0000000 std
MENU COLOR sel          7;37;40 #ff000000 #ff39c653 all
MENU COLOR unsel        37;44   #c0ffffff #a0000000 std
MENU COLOR timeout_msg  37;40   #80ffffff #00000000 std
MENU COLOR timeout      1;37;40 #c0ffffff #00000000 std
MENU COLOR tabmsg       31;40   #30ffffff #00000000 std
MENU CLEAR"

	# UEFI: GRUB with the LineOS Lite background
	grub_timeout=5
	grub_mod="$grub_mod png gfxterm gfxterm_background gfxmenu font all_video"
	grub_theme='insmod all_video
insmod gfxterm
insmod gfxterm_background
insmod gfxmenu
insmod png
if loadfont /boot/grub/fonts/unicode.pf2; then
	set gfxmode=auto
	terminal_output gfxterm
	set theme=/boot/grub/themes/lineos-lite/theme.txt
fi
set gfxpayload=keep'

	apks="$apks
		alpine-base lineos-lite-live lineos-lite-desktop lineos-lite-firmware
		lineos-lite-calamares calamares mkinitfs
		grub grub-bios grub-efi efibootmgr e2fsprogs dosfstools
		"
	local _k
	for _k in $kernel_flavors; do
		apks="$apks linux-$_k"
	done
}

# LineOS Lite boot menu artwork: syslinux background, GRUB background + font
build_lineos_boot_theme() {
	local _here
	_here="$(readlink -f "$scriptdir")/../lineos-lite/iso"
	mkdir -p "$DESTDIR"/boot/syslinux "$DESTDIR"/boot/grub/fonts
	cp "$_here"/splash.png "$DESTDIR"/boot/syslinux/splash.png
	# the LineOS Lite GRUB theme of the installed system (lineos-lite-branding)
	mkdir -p "$DESTDIR"/boot/grub/themes
	cp -r "$_here"/../../lineos/lineos-lite-branding/files/usr/share/grub/themes/lineos-lite \
		"$DESTDIR"/boot/grub/themes/
	apk fetch --root "$APKROOT" --quiet --stdout grub | tar -C "$WORKDIR" -zx usr/share/grub/unicode.pf2
	cp "$WORKDIR"/usr/share/grub/unicode.pf2 "$DESTDIR"/boot/grub/fonts/unicode.pf2
}

section_lineos_boot_theme() {
	[ "$PROFILE" = lineoslite ] || return 0
	build_section lineos_boot_theme $( (cat "$(readlink -f "$scriptdir")"/../lineos-lite/iso/*.png "$(readlink -f "$scriptdir")"/../lineos/lineos-lite-branding/files/usr/share/grub/themes/lineos-lite/*; echo 3) | checksum)
}

# LineOS Lite live system image (boot/lineos-lite.sfs): the live packages
# installed once at build time and compressed. The patched init mounts it
# with a RAM layer on top instead of installing every package into RAM.
lineos_live_pkgs="alpine-base lineos-lite-live openssl"

build_lineos_live_root() {
	local _root="$WORKDIR/lineos-live-root" _d
	doas rm -rf "$_root"
	mkdir -p "$_root"/etc/apk "$_root"/proc "$_root"/sys "$_root"/dev
	cp -a "$APKROOT"/etc/apk/keys "$_root"/etc/apk/
	for _d in proc sys dev; do doas mount --bind /$_d "$_root"/$_d; done
	doas apk add --root "$_root" --initdb --arch "$ARCH" --no-progress \
		--repositories-file "$APKROOT"/etc/apk/repositories \
		--cache-dir "$APKROOT"/etc/apk/cache \
		$lineos_live_pkgs
	local _rc=$?
	for _d in dev sys proc; do doas umount "$_root"/$_d; done
	[ $_rc -eq 0 ] || return 1
	# repositories, hostname and services come from the apkovl / the init
	doas rm -f "$_root"/etc/apk/repositories
	doas rm -rf "$_root"/etc/apk/cache "$_root"/var/cache/apk/*
	# the modloop has /lib/modules/<version>/vmlinuz -> /boot/vmlinuz-<flavor>;
	# the kernel is on the boot media only, a placeholder keeps depmod quiet
	local _f
	for _f in $kernel_flavors; do doas mkdir -p "$_root"/boot; doas touch "$_root"/boot/vmlinuz-$_f; done
	mkdir -p "$DESTDIR"/boot
	doas mksquashfs "$_root" "$DESTDIR"/boot/lineos-lite.sfs -comp xz -Xbcj x86 \
		-noappend -no-progress -wildcards -e "proc/*" "sys/*" "dev/*"
	doas chown "$(id -u)" "$DESTDIR"/boot/lineos-lite.sfs
	doas rm -rf "$_root"
}

section_lineos_live_root() {
	[ "$PROFILE" = lineoslite ] || return 0
	build_section lineos_live_root $ARCH $( (apk fetch --root "$APKROOT" --simulate --recursive $lineos_live_pkgs | sort; echo 1) | checksum)
}
