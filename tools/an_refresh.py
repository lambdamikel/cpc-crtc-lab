#!/usr/bin/env python3
"""an_refresh.py RESULT.res -- evaluate job_refresh"""
import sys
r = open(sys.argv[1], 'rb').read(); lo, hi = r[:256], r[256:304]; print('frames', r[304]*10, '| changed bytes:', sum(hi), '(counters stop at 255)')
for i in range(0, 256, 32): print('  low byte %02X:' % i, ' '.join('%3d' % v for v in lo[i:i+32]))
print('  by page #50..#7F:', *hi)
