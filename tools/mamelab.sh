#!/bin/bash
# mamelab.sh OUTDIR DISC [frames] -- boot a 6128 with LAB.ROM in a ROM box and DISC in drive A
H=$(dirname "$(realpath "$0")"); . "$H/config.sh"
O=$(realpath -m "$1"); D=$(realpath "$2"); F=${3:-900}; mkdir -p "$O"; rm -f "$O"/*.png; cp "$D" "$O/t.dsk"
S_RUN="${S_RUN:- }" S_SHOTS="$O" S_FRAMES=$F S_EVERY=${S_EVERY:-$F} S_FROM=${S_FROM:-$((F-20))} mame_headless cpc6128 -exp rom -rom1 "$H/../build/LAB.ROM" \
  $X -flop1 "$O/t.dsk" -snapshot_directory "$O" -autoboot_script "$H/run.lua" > "$O/mame.log" 2>&1
ls "$O"/*.png; tail -2 "$O/mame.log"
