#!/bin/sh
# LineOS Lite Secure Boot: after kernel or GRUB updates, sign them again with
# this computer's key (only when Secure Boot was set up)
/usr/sbin/lineos-lite-secureboot update
exit 0
