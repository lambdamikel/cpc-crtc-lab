#!/bin/bash
# go.sh JOB SECONDS -- build jobs/JOB.py as a picture job, check in MAME that it ends properly, then film it on the real CPC
cd "$(dirname "$(realpath "$0")")/.."; set -e
python3 tools/visjob.py $1; tools/buildlab.sh > build/build.log 2>&1 || true; grep -v "^-rw" build/build.log || true
[ build/job_$1.bin -nt jobs/$1.py ] || { echo "not built"; exit 1; }
python3 - $1 <<'PY'
import sys; sys.path.insert(0,'tools'); import labdisc as L
open('build/v.dsk','wb').write(L.make(1,open(f'build/job_{sys.argv[1]}.bin','rb').read()))
PY
F=$(( ($2 + 12) * 50 )); S_FROM=$F S_EVERY=50 tools/mamelab.sh build/sim_go build/v.dsk $((F + 40)) > build/mame.log 2>&1
P=$(ls build/sim_go/f*.png | tail -1)
python3 - $P <<'PY' || exit 1
import sys; from PIL import Image
im=Image.open(sys.argv[1]).convert('RGB'); w,h=im.size; c=im.getpixel((w//2,h*3//4)); print('MAME end colour',c); sys.exit(0 if c[2]>60 and c[0]<40 and c[1]<40 else 'MAME: job did not end in the blue runner screen')
PY
EXP=${EXP:-400} GAIN=${GAIN:-10} tools/film.sh $1 $2 2>&1 | tail -4
