#!/bin/sh
# LineOS Lite Education Edition - Line Inc. (https://lineinc.ro)
# The Education Edition is one code base for LineOS and LineOS Lite; it lives
# in the LineOS repository (lineiso: edu/files). This copies it here:
#   sh lineos-edu/sync-edu.sh [path of the lineiso checkout]
set -eu
SRC=${1:-$HOME/lineiso}/edu/files
DST=$(dirname "$(readlink -f "$0")")/lineos-lite-edu/files
[ -d "$SRC" ] || { echo "no $SRC" >&2; exit 1; }
rm -rf "$DST"; mkdir -p "$DST"; cp -a "$SRC"/. "$DST"/
echo "synced $SRC -> $DST"
