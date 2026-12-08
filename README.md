<p align="center"><img src="lineos-lite/logo.png" width="128" alt="LineOS Lite"></p>

<h1 align="center">LineOS Lite 1.0</h1>

<p align="center"><b>The lightweight LineOS by Line Inc.</b> - Xfce desktop on Alpine Linux for old and new PCs.<br>
<a href="https://line-inc.github.io/lineoslite/">Website</a> · <a href="https://lineinc.ro">lineinc.ro</a> · big sister: <a href="https://github.com/Line-Incorporated/lineiso">LineOS 1.0</a></p>

<p align="center">
  <img src="docs/screenshots/desktop.png" width="49%" alt="LineOS Lite desktop">
  <img src="docs/screenshots/boot-animation.png" width="49%" alt="LineOS Lite boot animation"><br>
  <img src="docs/screenshots/installer.png" width="49%" alt="LineOS Lite installer">
  <img src="docs/screenshots/login.png" width="49%" alt="LineOS Lite login screen">
</p>

---

## What it is

LineOS Lite is the light LineOS: the same look and tools as LineOS 1.0, on
Alpine Linux, for old and new PCs - **32-bit (x86) and 64-bit (x86_64)**.

* **Alpine Linux 3.25 base** (musl, OpenRC, apk) - small, fast, secure
* **Xfce desktop** with the LineOS look: 17 LineOS wallpapers, LineOS start
  button, dark theme with LineOS green, LineOS login screen
* **LineOS Lite 1.0 boot animation** (Plymouth): the LineOS intro with
  "Lite 1.0", or the simple logo with spinner (setting "Boot Animation")
* **LineOS Lite installer** (Calamares): offline from the ISO (unpacks the
  system image, a few minutes) or online with the latest packages; BIOS and
  UEFI (32 and 64 bit), GRUB with the LineOS Lite theme
* **Secure Boot** on 64-bit PCs: no need to turn it off (see below)
* **Lots of drivers**: graphics from 3dfx, S3, SiS, ATI Rage and NVIDIA Riva
  cards to current AMD, Intel and NVIDIA; Intel/Realtek/Atheros/Broadcom/
  MediaTek/TI/Marvell Wi-Fi and Bluetooth; laptop sound (Intel SOF, Cirrus);
  printers (CUPS, driverless); mobile broadband modems; NTFS/exFAT; phones (MTP)
* **Two browsers**: Firefox, and NetSurf for very old PCs with little memory
* **LineOS Lite Welcome**: install, update, boot animation, profile picture
* **Update notifications**: a notification when updates are ready, one click
  updates everything (`lineos-lite-update`)
* **11 LineOS profile pictures**, `fastfetch` with the Line Inc. logo
* **Signed LineOS Lite package repository** with an offline backup key
  ([KEYS.md](KEYS.md))

## System requirements

| | Minimum | Recommended |
|---|---|---|
| CPU | 32-bit x86 with SSE2 (Pentium 4, Pentium M, Atom, Athlon 64 or newer) or any x86_64 | 64-bit, 2 cores |
| RAM | 1 GB | 2 GB or more |
| Disk | 8 GB | 20 GB |
| Boot | BIOS or UEFI (32/64-bit), from USB/DVD | |

Alpine Linux builds its 32-bit packages for Pentium M class processors (SSE2),
so original Pentium / Pentium MMX / Pentium III / Athlon XP PCs are not supported.

## Tested

Every release is tested in virtual machines, screenshots in
[docs/screenshots](docs/screenshots):

| | x86 (32-bit) | x86_64 (64-bit) |
|---|---|---|
| Live boot, BIOS | ✔ | ✔ |
| Live boot, UEFI | ✔ (32-bit UEFI) | ✔ |
| Live boot, UEFI with Secure Boot | - | ✔ |
| Offline install + first start | ✔ | ✔ |
| 1 GB RAM | ✔ | ✔ |

## Secure Boot

64-bit LineOS Lite starts with Secure Boot turned on. It uses *shim* signed by
Microsoft (from Debian, see `lineos/lineos-lite-secureboot`):

* **Live USB/DVD**: the first time, a blue *MokManager* screen appears:
  choose **Enroll key from disk** → `EFIBOOT` → `LineOS-Lite-SecureBoot.cer`
  → **Continue** → **Yes** → **Reboot**. Done once per computer.
* **Installed system**: the installer makes a key for this computer and signs
  GRUB and the kernel with it. At the first restart MokManager asks to enroll
  it: **Enroll MOK** → **Continue** → **Yes** → type **your password** →
  **Reboot**. Kernel and GRUB updates are signed again automatically.

## Updates that do not break

* `lineos-lite-update` (or the update notification) updates Alpine Linux and
  LineOS Lite together.
* **Alpine updates cannot remove LineOS Lite changes**: the LineOS Lite boot
  code is its own file (`/usr/share/lineos-lite/initramfs-init`), so Alpine
  can update `mkinitfs` freely; after a GRUB update the boot loader on the disk
  is re-installed automatically (Alpine itself leaves that to the user).
* **Every week** GitHub Actions checks the published packages against the
  current Alpine Linux packages: the whole system installs, the installer
  finds all its libraries and starts, the boot code builds a working
  initramfs. If anything broke, everything is rebuilt and users get the fix as
  a normal update; a run that fails leaves the working repository in place.
* **New Alpine releases** (3.26, ...) are built and tested automatically.
  Once they pass, `lineos-lite-update --release` (or the notification) moves
  the system to the new release.

## Packages (`lineos/`, repository `lineos`)

| Package | What |
|---|---|
| `lineos-lite-branding` | os-release, boot animation (themes, OpenRC services, LineOS Lite init, `lineos-boot-animation`), wallpapers, icons, avatars, Xfce + login screen look, Firefox/NetSurf home page, GRUB re-install after updates |
| `lineos-lite-welcome` | LineOS Lite Welcome, `lineos-lite-update`, update notifier |
| `lineos-lite-keys` | public keys of the signed repository (main + backup), repository entry |
| `lineos-lite-desktop` | the whole Xfce desktop, apps and drivers (meta package) |
| `lineos-lite-firmware` | firmware for old and new PCs and laptops (meta package) |
| `lineos-lite-secureboot` | shim, signed GRUB and kernel, `lineos-lite-secureboot` |
| `lineos-lite-live` | live session: live user `lineos`, automatic login, install icon |
| `lineos-lite-calamares` | installer settings, branding and install steps |
| `calamares` | the Calamares installer (not packaged by Alpine) |

The repository is built, tested and signed by GitHub Actions
(`.github/workflows/lineos-lite-repo.yml`) and published on GitHub Pages
together with the [website](https://line-inc.github.io/lineoslite/):
`https://line-inc.github.io/lineoslite/<release>/lineos`, supported releases in
[releases.txt](https://line-inc.github.io/lineoslite/releases.txt).

## Education Edition (`lineos-edu/`, repository `lineos-edu`)

The installer's **Edition** page offers **LineOS Lite** or **LineOS Lite Education Edition**. The Education Edition is the same as LineOS Education Edition: one code base, kept in the LineOS repository (`edu/files`) and copied here with `lineos-edu/sync-edu.sh`.

| Package | What |
|---|---|
| `lineos-lite-edu` | student/administrator accounts, LineOS Education Panel, student terminal (off / administrator password / allowed commands / open), banned programs, administrator commands via doas, templates, settings / USB / software / network locks, family web filter, consoles off, boot password, student reset at start (OpenRC service), re-applied by an apk trigger after updates |
| `veyon` (+ `veyon-openrc`) | Veyon 4.11 classroom management: the teacher computer watches and controls the student computers |

Published separately, with its own [update page](https://line-inc.github.io/lineoslite/edu/):
`https://line-inc.github.io/lineoslite/<release>/lineos-edu`.

## Build

Needs Docker.

```sh
# packages (x86_64; use --platform linux/386 for x86)
docker run --rm -v "$PWD:/src" -v "$PWD/out:/out" -v ~/.lineos-lite-keys/lineos-lite.rsa:/key:ro \
    alpine:3.25 sh /src/lineos-lite/build-packages.sh /src /out /key
# check a repository against the current Alpine packages
docker run --rm -v "$PWD:/src" alpine:3.25 sh /src/lineos-lite/check-repo.sh /src/out \
    /src/lineos/lineos-lite-keys/lineos-lite.rsa.pub
# ISO (uses the published repository, or a local one as 3rd argument);
# the x86_64 ISO is signed for Secure Boot with ~/.lineos-lite-keys/secureboot/iso.key
lineos-lite/build-iso.sh x86      # -> out/LineOS-Lite-1.0-x86.iso
lineos-lite/build-iso.sh x86_64   # -> out/LineOS-Lite-1.0-x86_64.iso
```

## Where things are

| Path | What |
|---|---|
| `lineos/` | the LineOS Lite packages |
| `scripts/mkimg.lineoslite.sh` | ISO profile (system image, boot menus, boot splash, Secure Boot) |
| `scripts/genapkovl-lineoslite.sh` | live system: services |
| `lineos-lite/iso/` | boot menu artwork |
| `lineos-lite/site/` | the website |
| `lineos-lite/build-*.sh`, `check-repo.sh` | container builds and checks |
| `lineos-lite/alpine-releases` | Alpine releases LineOS Lite is built for |
| `docs/screenshots/` | screenshots of the tests |
| `KEYS.md` | signing keys and the backup plan |

The rest of this repository is the Alpine Linux package tree (`aports`) it is
forked from; see [README.alpine.md](README.alpine.md). LineOS Lite is based on
[Alpine Linux](https://alpinelinux.org) and is not affiliated with it.

---
© Line Inc. All rights reserved. Alpine Linux packages keep their own licenses.
