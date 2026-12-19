#!/bin/bash
# try.sh OUTDIR DISC [machine] -- run the disc in headless MAME, one snapshot at the end (OUTDIR/*.png)
H=$(dirname "$(realpath "$0")"); . "$H/config.sh"
O=$(realpath -m "$1"); D=$(realpath "$2"); M=${3:-cpc464}; F=${S_FRAMES:-1400}
mkdir -p "$O"; rm -f "$O"/*.png; cp "$D" "$O/t.dsk"
E="-flop1"; [ "$M" = cpc464 ] && E="-exp ddi1 -flop"
S_RUN="${S_RUN:-RUN\"CRTCID}" S_SHOTS="$O" S_FRAMES=$F S_EVERY=$F S_FROM=$((F-20)) mame_headless $M $E "$O/t.dsk" \
  -snapshot_directory "$O" -autoboot_script "$H/run.lua" > "$O/mame.log" 2>&1
ls "$O"/*.png; "$IDSK" "$O/t.dsk" -l 2>&1 | grep -a -i result
