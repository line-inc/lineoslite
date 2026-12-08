#!/usr/bin/env python3
#
# LineOS Lite installer: finishing touches on the installed system
# Copyright (c) Line Inc. All rights reserved. - https://lineinc.ro
#
#  - locale for login shells and the desktop session (/etc/locale.conf)
#  - doas for the "wheel" group (sudo is configured by the users step)
#  - LineOS Lite identity, boot animation (theme, services, mkinitfs feature)
#  - initramfs for every installed kernel
#  - live session leftovers removed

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

    # LineOS Lite identity and boot animation (the package scripts skip the
    # parts that need a running system when they run in a chroot)
    target_env_call(["/usr/bin/lineos-lite-branding"])
    target_env_call(["/usr/bin/lineos-boot-animation", "--setup"])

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
