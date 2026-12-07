#!/bin/sh
# LineOS Lite: after package updates, keep the LineOS Lite identity (an
# alpine-release / alpine-baselayout update must not bring back Alpine) and
# the boot animation set up (mkinitfs may be installed after this package)
/usr/bin/lineos-lite-branding
/usr/bin/lineos-boot-animation --setup >/dev/null 2>&1
exit 0
