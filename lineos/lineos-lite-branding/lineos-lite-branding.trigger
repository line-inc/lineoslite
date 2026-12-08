#!/bin/sh
# LineOS Lite: after package updates, keep the LineOS Lite identity (an
# alpine-release / alpine-baselayout update must not bring back Alpine), the
# boot animation set up (mkinitfs may be installed after this package) and
# the GRUB boot loader on the disk matching the updated GRUB files
/usr/bin/lineos-lite-branding
/usr/bin/lineos-boot-animation --setup >/dev/null 2>&1
/usr/lib/lineos-lite/grub-reinstall
exit 0
