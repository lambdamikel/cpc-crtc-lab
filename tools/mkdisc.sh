#!/bin/bash
# mkdisc.sh -- build everything that goes on dsk/crtclab.dsk (RUN"DISC): demo, glass disc, short example, CRTC type test
set -e
cd "$(dirname "$(realpath "$0")")/.."; . tools/config.sh; mkdir -p build dsk
python3 tools/mkbeam.py 2400; python3 tools/mkintro.py; python3 tools/mkglass.py 1300
asm() { ( cd "$1" && "$RASM" "$2.asm" -o "../build/$2.tmp" $3 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -a -i error && exit 1 || true ); }
asm src job_beam; asm src job_intro; asm src job_glass2; asm example seethru; asm src crtcid "-ob ../build/crtcid.raw"
h() { python3 -I tools/amsdos.py "build/$1" "$2" "build/$2" "$3" "$3"; }
h job_beam.bin BEAM.BIN 4000; h job_intro.bin INTRO.BIN 4000; h job_glass2.bin GLASS.BIN 4000; h job_example.bin SEETHRU.BIN 4000; h crtcid.raw CRTCID.BIN 8000
sed 's/$/\r/' src/disc.bas > build/DISC.BAS; sed 's/$/\r/' src/crtcid.bas > build/CRTCID.BAS
D=dsk/crtclab.dsk; rm -f $D; "$IDSK" $D -n > /dev/null
for f in INTRO.BIN BEAM.BIN GLASS.BIN SEETHRU.BIN CRTCID.BIN; do "$IDSK" $D -i build/$f > /dev/null 2>&1; done
for f in DISC.BAS CRTCID.BAS; do "$IDSK" $D -i build/$f -t 0 > /dev/null 2>&1; done
"$IDSK" $D -l 2>&1 | grep -a -E "BAS|BIN"
