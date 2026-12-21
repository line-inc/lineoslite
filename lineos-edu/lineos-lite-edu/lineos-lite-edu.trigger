#!/bin/sh
# package updates replace programs and their permissions: put the students'
# rules (banned programs) back on
[ -e /etc/lineos-edu/enabled ] && /usr/sbin/lineos-edu-apply --quiet
exit 0
