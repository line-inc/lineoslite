#!/bin/sh
# LineOS Lite app names - Line Inc. (https://lineinc.ro)
# The Line names and icons of the apps are the same in LineOS and LineOS Lite;
# they live in the LineOS repository (lineiso: airootfs). This copies them here:
#   sh lineos/lineos-lite-branding/sync-app-names.sh [path of the lineiso checkout]
set -eu
SRC=${1:-$HOME/lineiso}/airootfs
DST=$(dirname "$(readlink -f "$0")")/files
[ -x "$SRC/usr/bin/lineos-app-names" ] || { echo "no $SRC" >&2; exit 1; }
I=usr/share/icons/hicolor/scalable/apps
mkdir -p "$DST/usr/bin" "$DST/usr/share/lineos" "$DST/$I"
cp "$SRC/usr/bin/lineos-app-names" "$DST/usr/bin/"
cp "$SRC/usr/share/lineos/app-names.tsv" "$DST/usr/share/lineos/"
cp "$SRC/$I"/line-*.svg "$DST/$I/"
echo "synced the app names and icons from $SRC"
