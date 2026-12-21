#!/bin/sh
# LineOS Lite: after package updates, keep the LineOS Lite identity (an
# alpine-release / alpine-baselayout update must not bring back Alpine), the
# boot animation set up (mkinitfs may be installed after this package) and
# the GRUB boot loader on the disk matching the updated GRUB files; new or
# removed menu entries get the Line names and icons of the LineOS Lite apps
/usr/bin/lineos-lite-branding
/usr/bin/lineos-boot-animation --setup >/dev/null 2>&1
/usr/lib/lineos-lite/grub-reinstall
/usr/bin/lineos-app-names || true
exit 0
