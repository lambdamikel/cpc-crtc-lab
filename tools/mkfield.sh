#!/bin/bash
# mkfield.sh -- build/TEST.ROM: CRTC type, short example, controls and demo from a ROM, no disc needed. Run tools/buildlab.sh and tools/mkdisc.sh before.
set -e
cd "$(dirname "$(realpath "$0")")/.."; . tools/config.sh
for j in id example controls intro beam type2; do python3 tools/pack.py build/job_$j.bin build/$j.pk & done; wait
python3 - > build/fieldsums.inc <<'P'
pk = 0
for n, f in (('ID', 'id'), ('EX', 'example'), ('CO', 'controls'), ('IN', 'intro'), ('BE', 'beam'), ('T2', 'type2')):
    d = open(f'build/job_{f}.bin', 'rb').read(); pk += sum(open(f'build/{f}.pk', 'rb').read())
    print(f'L{n} equ {len(d)}\nS{n}{"_" if n == "IN" else ""} equ {sum(d) & 0xFFFF}')
print(f'SPK equ {pk & 0xFFFF}')
P
cd src; "$RASM" fieldrom.asm -o ../build/field.tmp 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -a -v -E "^(Pre-processing|Assembling|Write|$)" || true
mkdir -p ../rom; cp ../build/TEST.ROM ../rom/; ls -la ../rom/TEST.ROM
