#!/usr/bin/env python3
#
# LineOS Lite installer: install the system into the target with apk
# Copyright (c) Line Inc. License: GPL-3.0-only. - https://lineinc.ro
#
# Configuration (lineos_install@offline.conf / @online.conf):
#   source:   offline  - unpack the live system image of the ISO
#                        (boot/lineos-lite.sfs, no internet), then remove the
#                        live-only packages
#             online   - latest packages from the Alpine mirrors + LineOS Lite repo
#   packages: packages installed besides the ones of the live system

import glob
import os
import re
import shutil
import subprocess

import libcalamares

LIVE_ONLY = {
    # live session only: not wanted on the installed system
    "calamares", "lineos-lite-calamares", "lineos-lite-live", "lineos-lite-setup",
}
# LineOS Lite Education Edition (installer page "Edition", packagechooser@edition)
EDU_PKGS = ["lineos-lite-edu", "veyon", "veyon-openrc"]
ALPINE_MIRROR = "https://dl-cdn.alpinelinux.org/alpine"
LINEOS_REPO = "https://line-inc.github.io/lineoslite"


def pretty_name():
    return "Installing LineOS Lite"


def alpine_branch():
    try:
        ver = open("/etc/alpine-release").read().strip()
    except OSError:
        return "edge"
    m = re.match(r"(\d+\.\d+)", ver)
    return "v" + m.group(1) if m else "edge"


def live_world():
    try:
        names = open("/etc/apk/world").read().split()
    except OSError:
        names = []
    return [n for n in names if re.split(r"[<>=~]", n)[0] not in LIVE_ONLY]


def live_image():
    """the LineOS Lite system image on the boot media"""
    for path in sorted(glob.glob("/media/*/boot/lineos-lite.sfs")):
        if os.path.isfile(path):
            return path
    return None


def run_progress(cmd, pattern, scale=1.0, offset=0.0):
    """run cmd, report progress from lines matching pattern (group 1 of 2 or %)"""
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            text=True, bufsize=1)
    last = []
    for line in proc.stdout:
        for part in line.replace("\r", "\n").split("\n"):
            part = part.strip()
            if not part:
                continue
            libcalamares.utils.debug(cmd[0] + ": " + part)
            last = (last + [part])[-15:]
            m = re.search(pattern, part)
            if m:
                if m.lastindex == 2:
                    frac = int(m.group(1)) / max(int(m.group(2)), 1)
                else:
                    frac = int(m.group(1)) / 100.0
                libcalamares.job.setprogress(offset + scale * min(frac, 1.0))
    return proc.wait(), "\n".join(last)


def low_memory_options():
    """unsquashfs wants 512 MB for its caches and stops when that is more than
    75% of the RAM: small caches on netbooks and other PCs with 1 GB or less"""
    try:
        with open("/proc/meminfo") as f:
            mb = int(re.search(r"MemTotal:\s+(\d+)", f.read()).group(1)) // 1024
    except (OSError, AttributeError):
        return []
    return ["-mem", "96M"] if mb < 1100 else []


def education():
    """True when "LineOS Lite Education Edition" was chosen in the installer."""
    return libcalamares.globalstorage.value("packagechooser_edition") == "edu"


def online_repos(branch):
    repos = [f"{ALPINE_MIRROR}/{branch}/main",
             f"{ALPINE_MIRROR}/{branch}/community",
             f"{LINEOS_REPO}/{branch}/lineos"]
    if education():
        # its own repository: Education updates (new Veyon, ...) come from here
        repos.append(f"{LINEOS_REPO}/{branch}/lineos-edu")
    return repos


def secure_boot_on():
    path = "/sys/firmware/efi/efivars/SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c"
    try:
        with open(path, "rb") as f:
            data = f.read()
        return len(data) >= 5 and data[4] == 1
    except OSError:
        return False


def packages_to_install(conf):
    packages = live_world() + list(conf.get("packages", []))
    if education():
        packages += EDU_PKGS[:2]
    else:
        packages = [p for p in packages if p not in EDU_PKGS]
    # firmware: the boot loader for this computer
    packages.append("grub-efi" if os.path.isdir("/sys/firmware/efi") else "grub-bios")
    # Secure Boot on (64-bit UEFI): shim + signing (lineos_secureboot step)
    if os.path.isdir("/sys/firmware/efi") and secure_boot_on():
        try:
            if open("/sys/firmware/efi/fw_platform_size").read().strip() == "64":
                packages.append("lineos-lite-secureboot")
        except OSError:
            pass
    seen, pkgs = set(), []
    for p in packages:
        if p not in seen:
            seen.add(p)
            pkgs.append(p)
    return pkgs


def disable_grub_trigger(root):
    # GRUB's apk trigger (update-grub) must not run before the installer has
    # written /etc/default/grub and installed the boot loader (the bootloader
    # step makes grub.cfg); lineos_finish turns it on again for updates.
    os.makedirs(os.path.join(root, "etc"), exist_ok=True)
    with open(os.path.join(root, "etc/update-grub.conf"), "w") as f:
        f.write("# LineOS Lite installer: off during the install\ndisable_trigger=1\n")


def install_offline(root, conf, branch):
    image = live_image()
    if not image:
        return ("The LineOS Lite system image was not found",
                "No boot/lineos-lite.sfs on the boot media (/media/*).")
    libcalamares.utils.debug("lineos_install: unpacking " + image)
    rc, out = run_progress(["unsquashfs"] + low_memory_options()
                           + ["-f", "-d", root, "-percentage", image],
                           r"^(\d+)$", scale=0.85)
    if rc != 0:
        return ("Copying LineOS Lite failed",
                "unsquashfs exited with code {}:\n{}".format(rc, out))
    disable_grub_trigger(root)
    empty = "/tmp/lineos-install-no-repositories"
    open(empty, "w").close()
    apk = ["apk", "--root", root, "--no-network", "--no-progress",
           "--repositories-file", empty]
    # the packages of the installed system are all in the image: mark them as
    # wanted, then remove the live-only ones (and what only they needed)
    pkgs = packages_to_install(conf)
    rc, out = run_progress(apk + ["add"] + pkgs, r"\((\d+)/(\d+)\)", 0.05, 0.85)
    if rc != 0:
        return ("Setting up the LineOS Lite packages failed",
                "apk add exited with code {}:\n{}".format(rc, out))
    # normal edition: the Education Edition packages of the image go too
    remove = set(LIVE_ONLY) | (set() if education() else set(EDU_PKGS))
    live = [n for n in sorted(remove) if subprocess.call(
        ["apk", "--root", root, "info", "-e", n], stdout=subprocess.DEVNULL) == 0]
    if live:
        rc, out = run_progress(apk + ["del"] + live, r"\((\d+)/(\d+)\)", 0.10, 0.90)
        if rc != 0:
            return ("Removing the live session packages failed",
                    "apk del exited with code {}:\n{}".format(rc, out))
    return None


def run():
    root = libcalamares.globalstorage.value("rootMountPoint")
    if not root:
        return ("No target to install to", "rootMountPoint is not set")
    conf = libcalamares.job.configuration or {}
    source = conf.get("source", "offline")
    branch = alpine_branch()

    if source != "online":
        err = install_offline(root, conf, branch)
        if err:
            return err
        with open(os.path.join(root, "etc/apk/repositories"), "w") as f:
            f.write("\n".join(online_repos(branch)) + "\n")
        libcalamares.job.setprogress(1.0)
        return None
    repos = online_repos(branch)

    # target basics: keys, repositories for the install
    os.makedirs(os.path.join(root, "etc/apk"), exist_ok=True)
    keys = os.path.join(root, "etc/apk/keys")
    if os.path.isdir(keys):
        shutil.rmtree(keys)
    shutil.copytree("/etc/apk/keys", keys)
    disable_grub_trigger(root)
    repofile = "/tmp/lineos-install-repositories"
    with open(repofile, "w") as f:
        f.write("\n".join(repos) + "\n")

    pkgs = packages_to_install(conf)
    libcalamares.utils.debug("lineos_install: {} packages from {}".format(len(pkgs), repos))

    cmd = ["apk", "add", "--root", root, "--initdb", "--no-progress",
           "--repositories-file", repofile] + pkgs
    proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            text=True, bufsize=1)
    last = []
    for line in proc.stdout:
        line = line.rstrip()
        libcalamares.utils.debug("apk: " + line)
        last = (last + [line])[-15:]
        m = re.match(r"\((\d+)/(\d+)\)", line)
        if m:
            libcalamares.job.setprogress(int(m.group(1)) / max(int(m.group(2)), 1))
    if proc.wait() != 0:
        return ("Installing the LineOS Lite packages failed",
                "apk add exited with code {}:\n{}".format(proc.returncode, "\n".join(last)))

    # repositories of the installed system: always the online ones
    with open(os.path.join(root, "etc/apk/repositories"), "w") as f:
        f.write("\n".join(online_repos(branch)) + "\n")
    libcalamares.job.setprogress(1.0)
    return None
