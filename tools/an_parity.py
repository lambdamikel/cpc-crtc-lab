#!/usr/bin/env python3
"""an_parity.py FILE.res -- frame periods and VSYNC widths (us, +-11) per register set"""
import struct, sys
from confs_parity import confs, FR
d = open(sys.argv[1], 'rb').read(); w = struct.unpack('<%dH' % (len(d) // 2), d)[::-1]      # pushed downwards
t = lambda n, k: k + 11 * n + 6 * (n >> 8)
i = 0
for c in confs():
    e = w[i:i + 2 * FR]; i += 2 * FR
    hi = [t(n, 15 + (4 if j else 0)) for j, n in enumerate(e[0::2])]; lo = [t(n, 15) for n in e[1::2]]
    per = [a + b for a, b in zip(hi, lo)][1:]
    ln = [round((p - 19968) / 32) for p in per]                                          # half lines beyond 312
    print(f"R8={c['r8']:02X} R5={c['r5']} R6={c['k']:7} R4={c['r4']} widths {min(hi[1:])}-{max(hi[1:])}  period-312 lines, in half lines: {ln}")
