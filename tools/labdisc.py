"""labdisc.py -- the lab disc: build an image with a job, read the state and result back"""
import struct
SPT, SZ = 9, 512
TLEN = 0x100 + SPT * SZ
def blank(TR):
    h = b'MV - CPCEMU Disk-File\r\nDisk-Info\r\n'.ljust(0x22, b'\0') + b'CRTCLAB'.ljust(14, b'\0')
    img = bytearray((h + struct.pack('<BBH', TR, 1, TLEN)).ljust(256, b'\0'))
    for t in range(TR):
        th = b'Track-Info\r\n'.ljust(16, b'\0') + bytes([t, 0, 0, 0, 2, SPT, 0x52, 0xE5])
        for s in range(SPT): th += bytes([t, 0, 0xC1 + s, 2, 0, 0, 0, 0])
        img += th.ljust(256, b'\0') + bytes(SPT * SZ)
    return img
def off(n):                                  # linear sector n -> file offset (tracks stored in order)
    return 256 + (n // SPT) * TLEN + 256 + (n % SPT) * SZ
def put(img, n, data):
    data = bytes(data).ljust(-(-len(data) // SZ) * SZ, b'\0')
    for i in range(0, len(data), SZ): img[off(n + i // SZ):off(n + i // SZ) + SZ] = data[i:i + SZ]
def get(img, n, length):
    out = b''
    while len(out) < length: out += bytes(img[off(n):off(n) + SZ]); n += 1
    return out[:length]
def make(job, code, rtracks=4):                # as few tracks as possible: the upload has to be short
    n = -(-len(code) // SZ); rt = 1 + -(-n // SPT); img = blank(rt + rtracks)
    assert n <= 171 and len(code) <= 0x4C00, 'job too big'
    put(img, 0, b'CRTCLAB1' + bytes([job, n, rt])); put(img, 1, bytes([job, 0])); put(img, SPT, code)
    return img
STATE = {0: 'new', 1: 'started', 2: 'done', 3: 'hung', 4: 'disc error'}
def result(img):
    st = get(img, 1, 4); n = st[2] | st[3] << 8
    return st[0], STATE.get(st[1], st[1]), get(img, get(img, 0, 11)[10] * SPT, n) if st[1] == 2 else b''
