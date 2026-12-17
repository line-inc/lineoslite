# LineOS Lite 1.0 - Copyright (c) Line Inc. All rights reserved.
# https://lineinc.ro
#
# Live ISO profile: Alpine Linux base, Xfce desktop, LineOS Lite branding,
# boot animation and installer. For x86 (32-bit, i586) and x86_64.
# Built by lineos-lite/build-iso.sh (needs the "lineos" repository and the
# LineOS Lite init from lineos-lite-branding on the build machine).
#
# Layout of the ISO: boot/lineos-lite.sfs is the whole system (desktop,
# installer, kernel, firmware); the live session runs from it with a RAM
# layer, the offline install unpacks it. No modloop, no package copies.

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
	boot_title="Try LineOS Lite 1.0"
	# second boot menu entry: the full-screen LineOS Setup screen (lineos-lite-setup)
	boot_setup_title="Install LineOS Lite 1.0"
	boot_setup_cmdline="lineos_setup=1"
	# third entry: graphics card trouble (no driver mode setting; Xorg vesa)
	boot_safe_title="Try LineOS Lite 1.0 - Safe graphics"
	boot_safe_cmdline="nomodeset"
	kernel_flavors="lts"
	kernel_addons=
	boot_addons="amd-ucode intel-ucode"
	initrd_ucode="/boot/amd-ucode.img /boot/intel-ucode.img"
	# boot splash in the initramfs (LineOS Lite init, "lineos-plymouth"
	# feature); no "kms": graphics drivers load from the live system
	initfs_features="$initfs_features lineos-plymouth"
	modloop_addons="mkinitfs plymouth plymouth-drm lineos-lite-branding"
	# live system: compressed image boot/lineos-lite.sfs + RAM layer (patched init)
	initfs_features="$initfs_features squashfs"
	initfs_cmdline="modules=loop,squashfs,sd-mod,usb-storage lineos_live=/boot/lineos-lite.sfs quiet splash EINFO_QUIET=YES vt.global_cursor_default=0"
	# no "vga=current": on some graphics cards the boot menu leaves a 24-bit
	# VESA mode, and the desktop drawn into it as 32-bit came out as stripes
	# and repeated pictures (HP desktop, 2026-12-13). The graphics driver sets
	# the screen mode itself.
	kernel_cmdline="loglevel=3"

	# BIOS: graphical LineOS Lite menu
	syslinux_timeout=150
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
	grub_timeout=15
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

	# packages on the ISO: only a marker repository (the boot code looks for
	# it to find the boot media); everything else is in boot/lineos-lite.sfs
	apks="lineos-lite-keys"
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
# lineos-lite-edu + veyon: the Education Edition (installer page "Edition");
# the installer removes them again for the normal edition
lineos_live_pkgs="alpine-base lineos-lite-live lineos-lite-firmware openssl lineos-lite-edu veyon"

build_lineos_live_root() {
	local _root="$WORKDIR/lineos-live-root" _d _k _kpkgs=
	for _k in $kernel_flavors; do _kpkgs="$_kpkgs linux-$_k"; done
	doas rm -rf "$_root"
	mkdir -p "$_root"/etc/apk "$_root"/proc "$_root"/sys "$_root"/dev
	cp -a "$APKROOT"/etc/apk/keys "$_root"/etc/apk/
	# no grub.cfg in the image (the installer makes it): GRUB's trigger off
	echo "disable_trigger=1" > "$_root"/etc/update-grub.conf
	for _d in proc sys dev; do doas mount --bind /$_d "$_root"/$_d; done
	doas apk add --root "$_root" --initdb --arch "$ARCH" --no-progress \
		--repositories-file "$APKROOT"/etc/apk/repositories \
		--cache-dir "$APKROOT"/etc/apk/cache \
		$lineos_live_pkgs $_kpkgs
	local _rc=$?
	for _d in dev sys proc; do doas umount "$_root"/$_d; done
	[ $_rc -eq 0 ] || return 1
	# repositories, hostname and services come from the apkovl / the init
	doas rm -f "$_root"/etc/apk/repositories "$_root"/etc/update-grub.conf
	doas rm -rf "$_root"/etc/apk/cache "$_root"/var/cache/apk/*
	mkdir -p "$DESTDIR"/boot
	doas mksquashfs "$_root" "$DESTDIR"/boot/lineos-lite.sfs -comp xz -Xbcj x86 \
		-noappend -no-progress -wildcards -e "proc/*" "sys/*" "dev/*"
	doas chown "$(id -u)" "$DESTDIR"/boot/lineos-lite.sfs
	doas rm -rf "$_root"
}

section_lineos_live_root() {
	[ "$PROFILE" = lineoslite ] || return 0
	local _k _kpkgs=
	for _k in $kernel_flavors; do _kpkgs="$_kpkgs linux-$_k"; done
	build_section lineos_live_root $ARCH $( (apk fetch --root "$APKROOT" --simulate --recursive $lineos_live_pkgs $_kpkgs | sort; echo 2) | checksum)
}

# no modloop on the LineOS Lite ISO: kernel modules and firmware are in the
# live system image (boot/lineos-lite.sfs); update-kernel still makes the
# kernel and initramfs. Called by mkimage.sh after the sections are merged.
post_merge_lineoslite() {
	rm -f "$DESTDIR"/boot/modloop-*
	lineos_secure_boot
}

# UEFI Secure Boot (x86_64): shim signed by Microsoft (lineos-lite-secureboot)
# starts GRUB and the kernel signed with the LineOS Lite Secure Boot key.
# The first time, MokManager asks to enroll the key: "Enroll key from disk"
# -> EFIBOOT -> LineOS-Lite-SecureBoot.cer. Needs the key in ~/sbkey (see
# lineos-lite/build-iso.sh); without it the ISO starts as before.
lineos_secure_boot() {
	local _k="$HOME/sbkey" _sb _g _f
	[ "$ARCH" = x86_64 ] || return 0
	[ -s "$_k/iso.key" ] || { msg "no Secure Boot key: ISO without Secure Boot"; return 0; }
	_sb="$(readlink -f "$scriptdir")/../lineos/lineos-lite-secureboot/files/usr/share/lineos-lite/secureboot"
	_g="$DESTDIR/efi/boot"
	# GRUB with SBAT data and every module built in (no module loading
	# under Secure Boot), signed
	grub_gen_earlyconf > "$WORKDIR/grub_early.sb.cfg"
	rm -f "$_g"/bootx64.efi
	grub-mkimage --config="$WORKDIR/grub_early.sb.cfg" \
		--directory="$WORKDIR"/usr/lib/grub/x86_64-efi --prefix="/boot/grub" \
		--output="$_g/grubx64.efi.unsigned" --format=x86_64-efi --compression=xz \
		--sbat "$_sb/sbat.csv" \
		$grub_mod $(sed -n '/^GRUB_MODULES="/,/"$/p' "$_sb"/../../../sbin/lineos-lite-secureboot | tr -d '"' | sed 's/GRUB_MODULES=//') \
		|| return 1
	sbsign --key "$_k/iso.key" --cert "$_k/iso.crt" --output "$_g/grubx64.efi" "$_g/grubx64.efi.unsigned" || return 1
	rm -f "$_g/grubx64.efi.unsigned"
	cp "$_sb/shimx64.efi" "$_g/bootx64.efi"
	cp "$_sb/mmx64.efi" "$_g/mmx64.efi"
	cp "$_k/iso.cer" "$DESTDIR/efi/LineOS-Lite-SecureBoot.cer"
	cp "$_k/iso.cer" "$DESTDIR/LineOS-Lite-SecureBoot.cer"
	# the kernel(s)
	for _f in "$DESTDIR"/boot/vmlinuz-*; do
		sbsign --key "$_k/iso.key" --cert "$_k/iso.crt" --output "$_f.signed" "$_f" || return 1
		rm -f "$_f"; mv "$_f.signed" "$_f"
	done
	msg "Secure Boot: shim + signed GRUB and kernel"
}
