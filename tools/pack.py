#!/usr/bin/env python3
"""pack.py IN OUT -- small byte-oriented LZ packer (shortest result by dynamic programming); unpacker: src/fieldrom.asm
 0 = end | 1..127: that many literal bytes follow | 128+n, offset-1 (1 byte): copy n+2 bytes | 192+n, offset-1 (2 bytes): copy n+3 bytes"""
import sys
def matches(d):
    """for each position the longest match within 256 bytes and anywhere before"""
    N = len(d); near = [(0, 0)] * N; far = [(0, 0)] * N; seen = {}
    for i in range(N - 1):
        k = d[i:i + 2]; bn = bf = (0, 0)
        for j in reversed(seen.get(k, [])[-3000:]):
            n = 2
            while n < 66 and i + n < N and d[j + n] == d[i + n]: n += 1
            if i - j <= 256 and n > bn[0]: bn = (n, i - j)
            if n > bf[0]: bf = (n, i - j)
            if bf[0] == 66: break
        near[i], far[i] = bn, bf; seen.setdefault(k, []).append(i)
    return near, far
def pack(d):
    N = len(d); near, far = matches(d); cost = [0] * (N + 1); how = [None] * N
    for i in range(N - 1, -1, -1):
        best = (1 << 30, None)
        for n in range(1, min(127, N - i) + 1):
            c = 1 + n + cost[i + n]
            if c < best[0]: best = (c, ('L', n, 0))
        for n in range(2, min(65, near[i][0]) + 1):
            if 2 + cost[i + n] < best[0]: best = (2 + cost[i + n], ('N', n, near[i][1]))
        for n in range(3, far[i][0] + 1):
            if 3 + cost[i + n] < best[0]: best = (3 + cost[i + n], ('F', n, far[i][1]))
        cost[i], how[i] = best
    o = bytearray(); i = 0
    while i < N:
        k, n, off = how[i]
        if k == 'L': o += bytes([n]) + d[i:i + n]
        elif k == 'N': o += bytes([128 + n - 2, off - 1])
        else: o += bytes([192 + n - 3, (off - 1) & 255, (off - 1) >> 8])
        i += n
    return bytes(o) + b'\0'
def unpack(p):
    o = bytearray(); i = 0
    while p[i]:
        c = p[i]; i += 1
        if c < 128: o += p[i:i + c]; i += c; continue
        if c < 192: n, off = (c & 63) + 2, p[i] + 1; i += 1
        else: n, off = (c & 63) + 3, p[i] + 256 * p[i + 1] + 1; i += 2
        for _ in range(n): o.append(o[-off])
    return bytes(o)
if __name__ == '__main__':
    d = open(sys.argv[1], 'rb').read(); p = pack(d); assert unpack(p) == d; open(sys.argv[2], 'wb').write(p); print(f'{sys.argv[1]}: {len(d)} -> {len(p)}')
