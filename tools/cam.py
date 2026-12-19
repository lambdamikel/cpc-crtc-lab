#!/usr/bin/env python3
"""cam.py [name=value ...] -- list or set the webcam's controls (V4L2 ioctls; v4l2-ctl is not installed here)"""
import fcntl, glob, struct, sys
QUERY, GET, SET = 0xC0445624, 0xC008561B, 0xC008561C
NEXT = 0x80000000
def find():
    for d in sorted(glob.glob('/dev/video*')):
        try:
            f = open(d, 'rb+', buffering=0)
            if controls(f): return d, f
        except OSError: pass
    sys.exit('no camera')
def controls(f):
    out, i = {}, NEXT
    while True:
        b = bytearray(struct.pack('<II32siiiiI8x', i, 0, b'', 0, 0, 0, 0, 0))
        try: fcntl.ioctl(f, QUERY, b)
        except OSError: return out
        cid, typ, name, lo, hi, step, dflt, flags = struct.unpack('<II32siiiiI8x', b)
        i = cid | NEXT
        if typ in (1, 2, 3):
            n = name.split(b'\0')[0].decode().lower().replace(',', '').replace(' ', '_').replace('(', '').replace(')', '')
            v = bytearray(struct.pack('<Ii', cid, 0))
            try: fcntl.ioctl(f, GET, v); cur = struct.unpack('<Ii', v)[1]
            except OSError: cur = None
            out[n] = (cid, lo, hi, dflt, cur, flags)
d, f = find()
for a in sys.argv[1:]:
    n, v = a.split('='); c = controls(f)
    if n not in c: print('no control', n); continue
    try: fcntl.ioctl(f, SET, bytearray(struct.pack('<Ii', c[n][0], int(v))))
    except OSError as e: print(n, e)
print(d)
for n, (cid, lo, hi, df, cur, fl) in controls(f).items():
    print(f'  {n:34} {cur}  ({lo}..{hi}, default {df}){"  inactive" if fl & 0x10 else ""}')
