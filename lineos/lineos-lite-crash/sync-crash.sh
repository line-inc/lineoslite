#!/bin/sh
# LineOS Lite crash reports - Line Inc. (https://lineinc.ro)
# One code base for LineOS and LineOS Lite; it lives in the LineOS repository
# (lineiso: crash/files). This copies it here:
#   sh lineos/lineos-lite-crash/sync-crash.sh [path of the lineiso checkout]
set -eu
SRC=${1:-$HOME/lineiso}/crash/files
DST=$(dirname "$(readlink -f "$0")")/files
[ -d "$SRC" ] || { echo "no $SRC" >&2; exit 1; }
rm -rf "$DST"; mkdir -p "$DST"; cp -a "$SRC"/. "$DST"/
find "$DST" -name __pycache__ -prune -exec rm -rf {} +
echo "synced $SRC -> $DST"
