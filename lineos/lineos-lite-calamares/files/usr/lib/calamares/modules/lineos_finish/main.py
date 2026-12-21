#!/usr/bin/env python3
#
# LineOS Lite installer: finishing touches on the installed system
# Copyright (c) Line Inc. License: GPL-3.0-only. - https://lineinc.ro
#
#  - locale for login shells and the desktop session (/etc/locale.conf)
#  - doas for the "wheel" group (sudo is configured by the users step)
#  - LineOS Lite identity, boot animation (theme, services, mkinitfs feature)
#  - initramfs for every installed kernel
#  - Education Edition turned on when it was chosen (page "Edition")
#  - live session leftovers removed
#  - how GRUB is installed (/etc/lineos-lite/bootloader), so that GRUB updates
#    re-install the boot loader (lineos-lite-branding trigger)

import os
import subprocess

import libcalamares
from libcalamares.utils import target_env_call


def pretty_name():
    return "Finishing LineOS Lite"


def write(root, path, text, mode=0o644):
    full = os.path.join(root, path.lstrip("/"))
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w") as f:
        f.write(text)
    os.chmod(full, mode)


def stable_device(dev):
    """a /dev/disk/by-id name for dev (kept when disk letters change)"""
    try:
        real = os.path.realpath(dev)
        byid = "/dev/disk/by-id"
        names = sorted(os.listdir(byid), key=lambda n: (not n.startswith(("ata-", "nvme-", "virtio-", "scsi-")), n))
        for n in names:
            if "-part" in n:
                continue
            if os.path.realpath(os.path.join(byid, n)) == real:
                return os.path.join(byid, n)
    except OSError:
        pass
    return dev


def record_bootloader(root):
    gs = libcalamares.globalstorage
    if os.path.isdir("/sys/firmware/efi"):
        try:
            bits = open("/sys/firmware/efi/fw_platform_size").read().strip()
        except OSError:
            bits = "64"
        target = "x86_64-efi" if bits == "64" else "i386-efi"
        efi_dir = gs.value("efiSystemPartition") or "/boot/efi"
        text = ("firmware=efi\ntarget={}\nefi_dir={}\nbootloader_id=lineos-lite\n"
                .format(target, efi_dir))
    else:
        bl = gs.value("bootLoader") or {}
        dev = bl.get("installPath") if isinstance(bl, dict) else None
        if not dev:
            return
        text = "firmware=bios\ndevice={}\n".format(stable_device(dev))
    write(root, "/etc/lineos-lite/bootloader",
          "# LineOS Lite: how GRUB is installed (re-installed after GRUB updates)\n" + text)
    # the installer installs the current GRUB right after this step
    try:
        out = subprocess.run(["chroot", root, "apk", "info", "-v", "grub", "grub-efi", "grub-bios"],
                             capture_output=True, text=True).stdout
        stamp = " ".join(sorted(out.split())) + " "
        write(root, "/var/lib/lineos-lite/grub-installed", stamp + "\n")
    except OSError:
        pass


def run():
    root = libcalamares.globalstorage.value("rootMountPoint")
    if not root:
        return ("No target", "rootMountPoint is not set")

    # locale: musl reads LANG from the environment
    write(root, "/etc/profile.d/lineos-locale.sh",
          "# LineOS Lite: language chosen in the installer (/etc/locale.conf)\n"
          "if [ -r /etc/locale.conf ]; then\n"
          "\tset -a; . /etc/locale.conf; set +a\n"
          "fi\n")

    # doas for administrators, like sudo
    write(root, "/etc/doas.d/20-wheel.conf", "permit persist :wheel\n", 0o600)

    # GRUB's apk trigger: on again (kernel and GRUB updates refresh grub.cfg)
    try:
        os.remove(os.path.join(root, "etc/update-grub.conf"))
    except OSError:
        pass

    # no live session leftovers
    for f in ("/etc/lineos-lite-live", "/etc/doas.d/lineos-live.conf",
              "/etc/lightdm/lightdm.conf.d/50-lineos-live.conf"):
        try:
            os.remove(os.path.join(root, f.lstrip("/")))
        except OSError:
            pass

    record_bootloader(root)

    # LineOS Lite identity and boot animation (the package scripts skip the
    # parts that need a running system when they run in a chroot)
    target_env_call(["/usr/bin/lineos-lite-branding"])
    target_env_call(["/usr/bin/lineos-boot-animation", "--setup"])

    # LineOS Lite Education Edition: rules on, Education Panel setup at the
    # administrator's first login (the student account is made there)
    if libcalamares.globalstorage.value("packagechooser_edition") == "edu":
        rc = target_env_call(["/usr/sbin/lineos-edu-enable"])
        if rc != 0:
            return ("Setting up the Education Edition failed",
                    "lineos-edu-enable exited with code {}".format(rc))

    # initramfs for every installed kernel, with the boot animation feature
    modules = os.path.join(root, "lib/modules")
    for kver in sorted(os.listdir(modules)) if os.path.isdir(modules) else []:
        flavor = kver.rsplit("-", 1)[-1]
        if not os.path.exists(os.path.join(root, "boot", "vmlinuz-" + flavor)):
            continue
        rc = target_env_call(["mkinitfs", "-o", "/boot/initramfs-" + flavor, kver])
        if rc != 0:
            return ("Creating the initramfs failed",
                    "mkinitfs for {} exited with code {}".format(kver, rc))
    return None
