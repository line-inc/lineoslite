<p align="center"><img src="lineos-lite/logo.png" width="128" alt="LineOS Lite"></p>

<h1 align="center">LineOS Lite 1.0</h1>

<p align="center"><b>The lightweight LineOS by Line Inc.</b> - Xfce desktop on Alpine Linux for old and new PCs.<br>
<a href="https://line-inc.github.io/lineoslite/">Website</a> · <a href="https://lineinc.ro">lineinc.ro</a> · big sister: <a href="https://github.com/Line-Incorporated/lineiso">LineOS 1.0</a></p>

<p align="center">
  <img src="docs/gallery/desktop.png" width="49%" alt="LineOS Lite desktop">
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
* **LineOS Setup**: choose *Install LineOS Lite* in the boot menu and the
  installer opens full screen. At the first start a short assistant helps with
  Wi-Fi and the Line account; it opens once and never again
* **LineOS Lite installer** (Calamares): offline from the ISO (unpacks the
  system image, a few minutes) or online with the latest packages; BIOS and
  UEFI (32 and 64 bit), GRUB with the LineOS Lite theme
* **Secure Boot** on 64-bit PCs: no need to turn it off (see below)
* **Lots of drivers**: graphics from 3dfx, S3, SiS, ATI Rage and NVIDIA Riva
  cards to current AMD, Intel and NVIDIA; Intel/Realtek/Atheros/Broadcom/
  MediaTek/TI/Marvell Wi-Fi and Bluetooth; laptop sound (Intel SOF, Cirrus);
  printers (CUPS, driverless); mobile broadband modems; NTFS/exFAT; phones (MTP)
* **Made for little memory**: compressed memory (zram), a guard that closes the
  biggest program before the computer freezes (earlyoom), no window effects
  below 1.7 GB of RAM
* **Old Wi-Fi cards**: Broadcom (b43) and Intel PRO/Wireless 2100/2200 firmware,
  which Alpine Linux does not have, is downloaded at the first wired connection
* **Two browsers**: Line Browser, and NetSurf for very old PCs with little memory
* **LineOS Lite Welcome**: install, update, boot animation, profile picture
* **Update notifications**: a notification when updates are ready, one click
  updates everything (`lineos-lite-update`)
* **11 LineOS profile pictures**, `fastfetch` with the Line Inc. logo
* **Signed LineOS Lite package repository** with an offline backup key
  ([KEYS.md](KEYS.md))

## New editions and tools

Part of LineOS Lite 1.0, now in testing before the release. Some pictures show the Romanian interface; English is included too.

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/gallery/edition-senior.png" alt="Senior: six big buttons" /><br/><sub><b>Senior: six big buttons</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/senior-family.png" alt="Senior: set up by the family" /><br/><sub><b>Senior: set up by the family</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/senior-reminder.png" alt="Senior: reminders" /><br/><sub><b>Senior: reminders</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/gallery/edition-family.png" alt="Family: time limits and web filter" /><br/><sub><b>Family: time limits and web filter</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/edition-kiosk.png" alt="Kiosk: a public computer" /><br/><sub><b>Kiosk: a public computer</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/edition-studio.png" alt="Studio: for creators" /><br/><sub><b>Studio: for creators</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/gallery/edition-server.png" alt="Server: the family server page" /><br/><sub><b>Server: the family server page</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/homework-teacher.png" alt="Education: collecting homework" /><br/><sub><b>Education: collecting homework</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/line-apps-linux.png" alt="Line Apps: Linux apps" /><br/><sub><b>Line Apps: Linux apps</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/gallery/line-apps-windows.png" alt="Line Apps: Windows apps (Wine)" /><br/><sub><b>Line Apps: Windows apps (Wine)</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/line-doctor.png" alt="Line Doctor" /><br/><sub><b>Line Doctor</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/move-from-windows.png" alt="Move from Windows" /><br/><sub><b>Move from Windows</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="docs/gallery/save-my-photos.png" alt="Save my photos" /><br/><sub><b>Save my photos</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/new-owner.png" alt="A donated computer greets its new owner" /><br/><sub><b>A donated computer greets its new owner</b></sub></td>
    <td align="center" width="33%"><img src="docs/gallery/crash-screen.png" alt="Crash screen with a LINE code" /><br/><sub><b>Crash screen with a LINE code</b></sub></td>
  </tr>
</table>

## System requirements

| | Minimum | Recommended |
|---|---|---|
| CPU | 32-bit x86 with SSE2 (Pentium 4, Pentium M, Atom, Athlon 64 or newer) or any x86_64 | 64-bit, 2 cores |
| RAM | 512 MB (1 GB to browse the web) | 2 GB or more |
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
| 512 MB RAM, Atom N270, 1024x600 (Eee PC size): live, install, first start | ✔ | - |
| 1 GB RAM | ✔ | ✔ |

### Screenshots

| Boot menu | LineOS Setup (full screen) | First start: assistant |
|:---:|:---:|:---:|
| ![Boot menu](docs/screenshots/boot-menu.png) | ![Installer](docs/screenshots/installer.png) | ![Assistant](docs/screenshots/first-start.png) |
| **Assistant: Line account** | **Assistant: ready** | **On a 1024x600 netbook screen** |
| ![Line account](docs/screenshots/first-start-account.png) | ![Ready](docs/screenshots/first-start-ready.png) | ![Netbook](docs/screenshots/netbook.png) |

| Live session | Installation | Edition page |
|:---:|:---:|:---:|
| ![Live session](docs/gallery/desktop.png) | ![Installation](docs/screenshots/installing.png) | ![Edition: LineOS Lite](docs/screenshots/edition.png) |
| **Summary** | **Installed** | **First start: system information** (492 MB RAM used) |
| ![Summary](docs/screenshots/install-summary.png) | ![Done](docs/screenshots/install-done.png) | ![fastfetch](docs/screenshots/fastfetch.png) |
| **Users** | **Last check before installing** | **Login screen** |
| ![Users](docs/screenshots/install-users.png) | ![Confirm](docs/screenshots/install-confirm.png) | ![Login](docs/screenshots/login.png) |

## In VirtualBox and VMware

Nothing to install afterwards: the guest tools are included and start by
themselves, only in a virtual machine.

| | VirtualBox | VMware |
|---|---|---|
| Type | Linux, *Other Linux* (64-bit or 32-bit, like the ISO) | Linux, *Other Linux 6.x or later kernel* |
| Memory, disk | 2 GB (32-bit: 1 GB), 20 GB | the same |
| Graphics | VMSVGA, 128 MB video memory | default |
| Firmware | BIOS or EFI (without Secure Boot) | BIOS or UEFI |
| Desktop follows the window size | yes | 64-bit |
| Shared clipboard | yes (Devices › Shared Clipboard) | 64-bit |
| Shared folders | 64-bit, in `/media/sf_NAME` | 64-bit |

VirtualBox 7.2 is tested. VMware itself is not tested yet, only its virtual disk
and network card; tell us how it works for you at https://support.lineinc.ro.

Shared folders of VirtualBox are turned off in the 32-bit edition: the kernel
driver (`vboxsf`) damages files and memory on 32-bit systems.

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
| `lineos-lite-branding` | os-release, boot animation (themes, OpenRC services, LineOS Lite init, `lineos-boot-animation`), wallpapers, icons, avatars, Xfce + login screen look, Line names and icons of the apps, Line Browser/NetSurf home page, GRUB re-install after updates |
| `lineos-lite-welcome` | LineOS Lite Welcome, `lineos-lite-update`, update notifier |
| `lineos-lite-keys` | public keys of the signed repository (main + backup), repository entry |
| `lineos-lite-setup` | LineOS Setup: the installer full screen from the boot menu |
| `lineos-lite-account` | Line Account app and the assistant of the first start |
| `lineos-lite-settings` | Settings: Line account, Wi-Fi, appearance, sound and more in one window |
| `lineos-lite-crash` | crash screen with LINE-XXXX codes ([list](LINEOS-ERROR-CODES.txt)) |
| `lineos-lite-hardware` | old computers: zram, low-memory mode, old graphics drivers, firmware for old Wi-Fi cards |
| `lineos-lite-vm` | virtual machines: guest tools for VirtualBox, VMware (64-bit) and QEMU/KVM, the desktop follows the window size |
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

## LineOS Lite Education Edition

LineOS Lite for schools. There are two kinds of accounts on every computer: the **administrator** (the teacher or the IT person) and the **student**. The administrator decides in one window, the **LineOS Education Panel**, what students can do: whether they can use a terminal and which commands, which apps, which settings, USB sticks, websites. A teacher's computer can watch and control the whole classroom with **Veyon**.

| Student | Terminal | Restrictions | Classroom |
|:---:|:---:|:---:|:---:|
| ![Student](docs/screenshots/edu-panel-student.png) | ![Terminal](docs/screenshots/edu-panel-terminal.png) | ![Restrictions](docs/screenshots/edu-panel-restrictions.png) | ![Classroom](docs/screenshots/edu-panel-classroom.png) |

**In use** (tested on an installed LineOS Lite Education Edition):

| Edition page | First login of the administrator | Login screen: teacher and student |
|:---:|:---:|:---:|
| ![Edition page](docs/screenshots/edition-edu.png) | ![First login](docs/screenshots/edu-first-login.png) | ![Login screen](docs/screenshots/edu-login-screen.png) |
| **Student desktop** (panel locked, LineOS start menu) | **Terminal: ask** (an administrator opens it with their password) | |
| ![Student desktop](docs/screenshots/edu-student-desktop.png) | ![Terminal locked](docs/screenshots/edu-terminal-locked.png) | |

### Installing

1. Boot the LineOS Lite ISO and start the installer.
2. On the **Edition** page (right after the welcome page) choose **LineOS Lite Education Edition**.
3. The account you create in the installer is the **administrator**. Use the teacher's or the IT person's name, not the students'.
4. At the administrator's first login the **Education Panel** opens for the setup:
   - pick a template
   - create the **student** account
   - choose whether this is a **teacher** or a **student** computer
   - press **Save and apply**

An installed LineOS Lite can become an Education Edition computer too:
```sh
echo "https://line-inc.github.io/lineoslite/$(cut -d. -f1,2 /etc/alpine-release | sed 's/^/v/')/lineos-edu" | doas tee -a /etc/apk/repositories
doas apk update
doas apk add lineos-lite-edu veyon
doas lineos-edu-enable
```

### How it works

| | Administrator | Student |
|---|---|---|
| Account | made in the installer, member of `wheel` | made in the Education Panel, member of `lineos-student`, never in `wheel` |
| Administrator rights (`doas`) | yes | no; only the administrator commands you allow |
| Education Panel | opens with the administrator password | cannot open it |
| Terminal | normal | as chosen in the panel |
| Rules | none | everything set in the panel |

- The rules are applied by `lineos-edu-apply` (root). It runs when you press **Save and apply**, at every start, and after every update, so an update can never undo a rule.
- Students get new rules at their next login.
- Everything set in the panel is stored in `/etc/lineos-edu/policy.json`.

### The Education Panel

Open **LineOS Education Panel** from the app menu (it asks for the administrator password).

| Tab | What you set |
|---|---|
| **Student** | template, student login name and password, reset the student account at every start (a clean desktop for each class, optionally keeping the Documents folder), "use the student's current desktop as the clean state" |
| **Terminal** | terminal mode, allowed commands, administrator commands without a password, banned programs |
| **Apps** | tick the apps students may not use: they disappear from the student's menu and cannot be started |
| **Restrictions** | settings, wallpaper, USB, software, network, web filter, browser, consoles, boot menu |
| **Classroom** | teacher or student computer, classroom key, list of student computers, Veyon Master |

### Terminal control

When a student opens a terminal, what happens depends on the mode:

| Mode | What the student gets |
|---|---|
| **Off** | "The terminal is turned off on this computer by your administrator." |
| **Administrator password** | The terminal is locked. An administrator types their password at the student's computer and the terminal opens. |
| **Allowed commands only** | A terminal where only the commands on the **Allowed commands** list run. Pipes, redirections and variables are not allowed. `commands` shows the list. |
| **Open** | A normal terminal. |

The three lists on the Terminal tab:
- **Allowed commands**: one word (e.g. `ls`, `python3`) allows that command with any arguments.
- **Run as administrator, no password**: exact commands students may run with `doas`, e.g. `doas apk update`. Nothing else runs as administrator.
- **Banned for students**: programs students cannot start at all, from the terminal, the menu or any app (e.g. `ssh`, `nmap`). The administrator can still use them.

The desktop login and apps always work normally: the rules only change what a student can do in a terminal window and which programs they may start.

### Templates

| Template | For | In short |
|---|---|---|
| **Primary school (strict)** | young pupils | terminal off, everything locked, student account reset at every start (Documents kept) |
| **Secondary school** | most classes | terminal with administrator password, settings and software locked, family web filter |
| **IT class (programming)** | programming lessons | terminal open, network attack tools banned |
| **Terminal lessons** | learning the command line | only the allowed commands run |
| **Exam mode** | tests | everything locked, nothing kept between starts |

A template only fills in the panel: change anything you want, then press **Save and apply**.

### Restrictions

| Restriction | What it does |
|---|---|
| Lock the desktop settings | students cannot change the panel, system settings, users or network setup (Plasma kiosk, Xfce kiosk and dconf locks) |
| Lock the wallpaper | the school wallpaper stays |
| Block USB sticks and other drives | students cannot open USB sticks, memory cards or external disks |
| Block installing software and add-ons | no app installs, no Flatpaks, no browser add-ons, no administrator tools |
| Lock the network settings | Wi-Fi and network setup stay as the administrator set them |
| Family web filter | adult websites blocked and SafeSearch forced (CleanBrowsing Family DNS); private browsing off, so the filter cannot be bypassed with DNS over HTTPS |
| Turn off the browser developer tools | also blocks `about:config` in Line Browser |
| Turn off the text consoles | Ctrl+Alt+F2...F6 no longer open a text login |
| Protect the boot menu with a password | LineOS Lite starts normally; changing boot options needs the boot password (user `lineosadmin`) |

### Classroom with Veyon

[Veyon](https://veyon.io) 4.11 is included. The teacher's computer runs **Veyon Master** and can, for every student computer:
- see the screens live
- take over a computer
- lock the screens
- show the teacher's screen to everyone
- send messages
- open websites or programs
- log students off
- restart or turn the computers off

Setting up a classroom (once):
1. **Teacher computer**: Education Panel > **Classroom**. Choose **Teacher computer**, press **Create the classroom key and save it**, and save the key file on a USB stick.
2. **Every student computer**: Education Panel > **Classroom**. Choose **Student computer**, press **Import the teacher's classroom key**, then **Save and apply**.
3. **Teacher computer**: press **Find student computers on this network**, or type their names or IP addresses. Press **Save and apply**, then **Open the classroom (Veyon Master)**.

Only a computer that has the classroom key can connect to the student computers. The firewall is opened automatically: port 11100 on student computers, and 11400 on the teacher computer for showing the teacher's screen. A teacher using Windows can install Veyon for Windows and import the same key.

### Updates

The Education Edition updates together with the rest of LineOS Lite (`lineos-lite-update` or the update notification). Its packages come from their own repository, with their own page listing the latest Education updates (for example a new Veyon version): **[LineOS Lite Education Edition updates](https://line-inc.github.io/lineoslite/edu/)**.

### For administrators

| Command | What |
|---|---|
| `doas lineos-edu-panel` | the Education Panel |
| `doas lineos-edu-apply` | apply `/etc/lineos-edu/policy.json` again |
| `doas lineos-edu-enable` | turn the Education Edition on |
| `doas lineos-edu-enable --disable` | turn it off again: every rule is removed |

- The templates are in `/usr/share/lineos-edu/templates/`; you can add your own `.json` there.
- Tip: also set a BIOS/UEFI password and turn off booting from USB, so students cannot start another system.

### Packages (`lineos-edu/`, repository `lineos-edu`)

The Education Edition is one code base with LineOS Education Edition, kept in the LineOS repository (`edu/files`) and copied here with `lineos-edu/sync-edu.sh`.

| Package | What |
|---|---|
| `lineos-lite-edu` | student/administrator accounts, LineOS Education Panel, student terminal (off / administrator password / allowed commands / open), banned programs, administrator commands via doas, templates, settings / USB / software / network locks, family web filter, consoles off, boot password, student reset at start (OpenRC service), re-applied by an apk trigger after updates |
| `veyon` (+ `veyon-openrc`) | Veyon 4.11 classroom management: the teacher computer watches and controls the student computers |

Published separately: `https://line-inc.github.io/lineoslite/<release>/lineos-edu`.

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
## License

- **Our code** (`lineos/` and `lineos-lite/`) is free software under the
  **GNU General Public License, version 3** ([`LICENSE`](LICENSE)).
- **Our name and artwork** (the Line Inc., LineOS and LineOS Lite names, logos, icons,
  wallpapers, profile pictures and the Dash mascot) are © Line Inc., all rights
  reserved. You may pass on unmodified LineOS Lite images and packages with them. A
  modified version needs its own name and artwork.
- **Work by others** keeps its own license: the Alpine Linux package tree, Calamares,
  shim and every third-party package. `LICENSE` does not change those.
