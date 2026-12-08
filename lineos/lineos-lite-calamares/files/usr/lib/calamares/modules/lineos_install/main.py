#!/usr/bin/env python3
#
# LineOS Lite installer: install the system into the target with apk
# Copyright (c) Line Inc. All rights reserved. - https://lineinc.ro
#
# Configuration (lineos_install@offline.conf / @online.conf):
#   source:   offline  - packages from the LineOS Lite ISO (no internet)
#             online   - latest packages from the Alpine mirrors + LineOS Lite repo
#   packages: packages installed besides the ones of the live system

import os
import re
import shutil
import subprocess

import libcalamares

LIVE_ONLY = {
    # live session only: not wanted on the installed system
    "calamares", "lineos-lite-calamares", "lineos-lite-live",
}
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


def boot_media_repos():
    """the package repositories on the LineOS Lite ISO (/media/*/apks)"""
    repos = []
    try:
        for line in open("/etc/apk/repositories"):
            line = line.strip()
            if line.startswith("/") and os.path.isdir(line):
                repos.append(line)
    except OSError:
        pass
    return repos


def online_repos(branch):
    return [f"{ALPINE_MIRROR}/{branch}/main",
            f"{ALPINE_MIRROR}/{branch}/community",
            f"{LINEOS_REPO}/{branch}/lineos"]


def run():
    root = libcalamares.globalstorage.value("rootMountPoint")
    if not root:
        return ("No target to install to", "rootMountPoint is not set")
    conf = libcalamares.job.configuration or {}
    source = conf.get("source", "offline")
    branch = alpine_branch()

    if source == "online":
        repos = online_repos(branch)
    else:
        repos = boot_media_repos()
        if not repos:
            return ("The LineOS Lite packages were not found",
                    "No package repository of the live ISO in /etc/apk/repositories.")

    # target basics: keys, repositories for the install
    os.makedirs(os.path.join(root, "etc/apk"), exist_ok=True)
    keys = os.path.join(root, "etc/apk/keys")
    if os.path.isdir(keys):
        shutil.rmtree(keys)
    shutil.copytree("/etc/apk/keys", keys)
    # GRUB's apk trigger (update-grub) must not run before the installer has
    # written /etc/default/grub and installed the boot loader (the bootloader
    # step makes grub.cfg); lineos_finish turns it on again for updates.
    with open(os.path.join(root, "etc/update-grub.conf"), "w") as f:
        f.write("# LineOS Lite installer: off during the install\ndisable_trigger=1\n")
    repofile = "/tmp/lineos-install-repositories"
    with open(repofile, "w") as f:
        f.write("\n".join(repos) + "\n")

    packages = live_world() + list(conf.get("packages", []))
    # firmware: the boot loader for this computer
    packages.append("grub-efi" if os.path.isdir("/sys/firmware/efi") else "grub-bios")
    seen, pkgs = set(), []
    for p in packages:
        if p not in seen:
            seen.add(p)
            pkgs.append(p)
    libcalamares.utils.debug("lineos_install: {} packages from {}".format(len(pkgs), repos))

    cmd = ["apk", "add", "--root", root, "--initdb", "--no-progress",
           "--repositories-file", repofile]
    if source == "offline":
        cmd.append("--no-network")
    cmd += pkgs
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
