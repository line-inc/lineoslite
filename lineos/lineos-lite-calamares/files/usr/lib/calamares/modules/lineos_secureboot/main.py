#!/usr/bin/env python3
#
# LineOS Lite installer: UEFI Secure Boot (64-bit PCs with Secure Boot on)
# Copyright (c) Line Inc. License: GPL-3.0-only. - https://lineinc.ro
#
# Runs after the bootloader step. When the firmware has Secure Boot turned on,
# lineos-lite-secureboot puts Microsoft-signed shim in front of GRUB, signs
# GRUB and the kernel with a key made for this computer and asks MokManager
# to enroll it: at the next start a blue MokManager screen appears, choose
# "Enroll MOK", "Continue", "Yes" and type the password of the user created
# here. Without Secure Boot nothing changes.

import os

import libcalamares
from libcalamares.utils import target_env_call


def pretty_name():
    return "Setting up Secure Boot"


def secure_boot_on():
    path = "/sys/firmware/efi/efivars/SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c"
    try:
        with open(path, "rb") as f:
            data = f.read()
        return len(data) >= 5 and data[4] == 1
    except OSError:
        return False


def firmware_64bit():
    try:
        return open("/sys/firmware/efi/fw_platform_size").read().strip() == "64"
    except OSError:
        return False


def needed():
    return os.path.isdir("/sys/firmware/efi") and firmware_64bit() and secure_boot_on()


def run():
    if not needed():
        libcalamares.utils.debug("lineos_secureboot: Secure Boot off or not 64-bit UEFI, nothing to do")
        return None
    root = libcalamares.globalstorage.value("rootMountPoint")
    user = libcalamares.globalstorage.value("username") or ""
    if not os.path.exists(os.path.join(root, "usr/sbin/lineos-lite-secureboot")):
        return ("Secure Boot support is missing",
                "The package lineos-lite-secureboot is not installed.")
    rc = target_env_call(["/usr/sbin/lineos-lite-secureboot", "setup", user])
    if rc != 0:
        return ("Setting up Secure Boot failed",
                "lineos-lite-secureboot setup exited with code {}. Turn Secure Boot "
                "off in the firmware settings to start LineOS Lite.".format(rc))
    return None
