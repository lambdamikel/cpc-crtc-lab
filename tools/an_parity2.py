#!/usr/bin/env python3
"""an_parity2.py FILE.res -- frame lengths (half lines beyond 312 lines) from the moment R6 changes"""
import struct, sys
S = [(0,k,40,40) for k in range(4)] + [(0,k,39,39) for k in range(4)] + [(4,k,39,39) for k in (0,1)] + [(0,k,31,25) for k in (0,1)] + [(0,k,30,40) for k in (0,1)]
d = open(sys.argv[1], 'rb').read(); w = struct.unpack('<%dH' % (len(d) // 2), d)[::-1]
t = lambda n, k: k + 11 * n + 6 * (n >> 8)
for i, (r5, k, a, b) in enumerate(S):
    e = w[i * 24:i * 24 + 24]
    per = [t(e[j], 31 + (4 if j else 0)) + t(e[j + 1], 33) for j in range(0, 24, 2)]
    print(f'R5={r5} k={k} R6={a}/{b}:', ' '.join(f'{(p - 19968) / 32:5.1f}' for p in per))
