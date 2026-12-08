<p align="center"><img src="lineos-lite/logo.png" width="128" alt="LineOS Lite"></p>

<h1 align="center">LineOS Lite 1.0</h1>

<p align="center"><b>The lightweight LineOS by Line Inc.</b> - Xfce desktop on Alpine Linux, live from USB or DVD.<br>
<a href="https://lineinc.ro">lineinc.ro</a> · big sister: <a href="https://github.com/Line-Incorporated/lineiso">LineOS 1.0</a></p>

---

## What it is

LineOS Lite is the light LineOS: the same look and tools as LineOS 1.0, on
Alpine Linux, for old and new PCs - **32-bit (x86, i586) and 64-bit (x86_64)**.

* **Alpine Linux 3.25 base** (musl, OpenRC, apk) - small, fast, secure
* **Xfce desktop** with the LineOS look: 12 LineOS wallpapers, LineOS start
  button, dark theme with LineOS green, LineOS login screen
* **LineOS Lite 1.0 boot animation** (Plymouth): the LineOS intro with
  "Lite 1.0", or the simple logo with spinner (setting "Boot Animation")
* **LineOS Lite installer** (Calamares): offline from the ISO or online with
  the latest packages; BIOS and UEFI (32 and 64 bit), GRUB with LineOS Lite look
* **LineOS Lite Welcome**: install, update, boot animation, profile picture
* **11 LineOS profile pictures**, `fastfetch` with the Line Inc. logo
* **Signed LineOS Lite package repository**: updates arrive with the
  normal Alpine updates (`lineos-lite-update` or `apk upgrade`)

## System requirements

| | Minimum | Recommended |
|---|---|---|
| CPU | i586 (32-bit) or x86_64 | 2 cores |
| RAM | 1 GB (installed), 2 GB (live) | 4 GB |
| Disk | 6 GB | 20 GB |
| Boot | BIOS or UEFI (32/64-bit), from USB/DVD | |

## Packages (`lineos/`, repository `lineos`)

| Package | What |
|---|---|
| `lineos-lite-branding` | os-release, boot animation (themes, OpenRC services, `lineos-boot-animation`), wallpapers, icons, avatars, Xfce + login screen look |
| `lineos-lite-welcome` | LineOS Lite Welcome, `lineos-lite-update` |
| `lineos-lite-keys` | public key of the signed repository, repository entry |
| `lineos-lite-desktop` | the whole Xfce desktop (meta package) |
| `lineos-lite-firmware` | firmware for common PCs and laptops (meta package) |
| `lineos-lite-live` | live session: live user `lineos`, automatic login, install icon |
| `lineos-lite-calamares` | installer settings, branding and install steps |
| `calamares` | the Calamares installer (not packaged by Alpine) |
| `mkinitfs` | Alpine's mkinitfs with the boot splash in the initramfs |

The repository is built and signed by GitHub Actions
(`.github/workflows/lineos-lite-repo.yml`) and published on GitHub Pages:
`https://line-inc.github.io/lineoslite/v3.25/lineos`.

## Build

Needs Docker.

```sh
# packages (x86_64; use --platform linux/386 for x86)
docker run --rm -v "$PWD:/src" -v "$PWD/out:/out" -v ~/.lineos-lite-keys/lineos-lite.rsa:/key:ro \
    alpine:3.25 sh /src/lineos-lite/build-packages.sh /src /out /key
# ISO (uses the published repository, or a local one as 3rd argument)
lineos-lite/build-iso.sh x86      # -> out/LineOS-Lite-1.0-x86.iso
lineos-lite/build-iso.sh x86_64   # -> out/LineOS-Lite-1.0-x86_64.iso
```

## Where things are

| Path | What |
|---|---|
| `lineos/` | the LineOS Lite packages |
| `scripts/mkimg.lineoslite.sh` | ISO profile (packages, boot menus, boot splash) |
| `scripts/genapkovl-lineoslite.sh` | live system: installed packages, services |
| `lineos-lite/iso/` | boot menu artwork |
| `lineos-lite/build-*.sh` | container builds of the packages and the ISO |

The rest of this repository is the Alpine Linux package tree (`aports`) it is
forked from; see [README.alpine.md](README.alpine.md). LineOS Lite is based on
[Alpine Linux](https://alpinelinux.org) and is not affiliated with it.

---
© Line Inc. All rights reserved. Alpine Linux packages keep their own licenses.
