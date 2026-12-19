#!/bin/bash
# buildlab.sh -- LAB.ROM and all jobs (src/job_*.asm -> build/job_*.bin)
set -e
cd "$(dirname "$0")/../src"; . ../tools/config.sh; mkdir -p ../build
for f in runner labrom job_*; do f=${f%.asm}; rm -f ../build/$f.bin
  "$RASM" $f.asm -o ../build/$f.tmp 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -a -v -E '^(Pre-processing|Assembling|Write|$)' || true; done
ls -la ../build/LAB.ROM ../build/job_*.bin
