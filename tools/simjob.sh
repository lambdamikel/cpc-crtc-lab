#!/bin/bash
# simjob.sh JOB FRAMES [LEN] -- run build/JOB.bin in MAME, dump LEN result bytes from OUTBUF to build/JOB.mame.res
H=$(dirname "$(realpath "$0")"); cd "$H/.."; . tools/config.sh
python3 - "$1" <<'PY'
import sys; sys.path.insert(0,'tools'); import labdisc as L
j=sys.argv[1]; open(f'build/{j}.dsk','wb').write(L.make(1,open(f'build/{j}.bin','rb').read()))
PY
( cd src && "$RASM" $1.asm -o ../build/$1.tmp -s -sz -os ../build/$1.sym >/dev/null 2>&1 )
A=$(awk 'toupper($2)=="OUTBUF"{split($1,x,":"); print x[2]}' build/$1.sym)
E=$(awk 'toupper($2)=="OUTEND"{split($1,x,":"); print x[2]}' build/$1.sym)
S_DUMP="$A,$((16#$E-16#$A)),$PWD/build/$1.mame.res,$(($2-50))" tools/mamelab.sh build/sim_$1 build/$1.dsk $2
