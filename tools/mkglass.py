#!/usr/bin/env python3
"""mkglass.py -- makes src/job_glass2.asm: a 200x60 mode 0 picture (doubled) with a lake, and a see-through disc moving over it.
Every band line is a CRTC frame of one line (R4=R9=0) with its own address from a table (POP DE). The disc is nothing but the moments of
two R8 writes per line: moving it left/right = starting the whole line code earlier/later, up/down = entering it at another line."""
import math, os, sys
import numpy as np
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H)
from evjob import wait
N, B0, P, S, ROWS = 180, 76, 60, 120, 60; CB = 0xC800; FR = int(sys.argv[1]) if len(sys.argv) > 1 else 2000
GL = int(sys.argv[2], 16) if len(sys.argv) > 2 else 0x00                  # R8 inside the disc
# ---------- picture
INK = [0, 1, 2, 4, 5, 3, 6, 15, 24, 25, 26, 16, 14, 11, 9, 13]
bay = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16
img = np.zeros((ROWS, 200), int); ramp = [0, 1, 4, 3, 5, 6, 7, 8, 9]
rng = np.random.default_rng(3)
for y in range(ROWS):
    for x in range(200):
        g = (y / 47) ** 1.25 * 8.2 - 0.0016 * abs(x - 62); g = min(max(g, 0), 7.99); i = int(g); img[y, x] = ramp[i + (g - i > bay[y % 4, x % 4])]
for _ in range(45):
    y, x = int(rng.integers(0, 17)), int(rng.integers(0, 200)); img[y, x] = rng.choice([10, 15, 12])
for y in range(ROWS):
    for x in range(200):
        d = math.hypot(x - 62, y - 37)
        if d < 12: img[y, x] = 10 if d < 9 else 9
rd = lambda x, a, f, p: a * abs(math.sin(x * f + p)) + a * .4 * abs(math.sin(x * f * 2.7 + p * 2)) + a * .15 * math.sin(x * f * 9)
for x in range(200):
    a, b = int(53 - rd(x, 11, .021, .6)), int(60 - rd(x, 10, .033, 2.1))
    for y in range(max(a, 0), ROWS): img[y, x] = 2 if (y - a < 2) else 1
    for y in range(max(b, 0), ROWS): img[y, x] = 14 if y == b else 0
for y in range(7, 22):                                                    # the triangle
    w = (y - 7) * 1.25
    for x in range(200):
        if abs(x - 150) <= w: img[y, x] = 13 if y == 21 or abs(x - 150) > w - 1.3 else 0
for x, y, c in ((150, 16, 6), (149, 16, 6), (150, 17, 6), (149, 17, 6), (136, 20, 10), (163, 20, 10)): img[y, x] = c
def enc(a, b):
    v = 0
    for p, s in ((a, 1), (b, 0)): v |= ((p & 1) << 6 | (p >> 1 & 1) << 2 | (p >> 2 & 1) << 4 | (p >> 3 & 1)) << s
    return v
pages = [bytearray(2048) for _ in range(3)]
for y in range(ROWS):
    for k in range(100): pages[y // 20][y % 20 * 100 + k] = enc(int(img[y, 2 * k]), int(img[y, 2 * k + 1]))
def addr(row): return (0x10, 0x20, 0x30)[row // 20] << 8 | (row % 20 * 50)  # R12, R13
def line(n, ph):
    if n < 120: return min(max(n, 0) // 2, 59)
    j = min(n, N - 1) - 120; return int(min(max(59 - j + (1 + j / 12) * math.sin(j * 0.55 - ph * math.pi / 8) * (j > 2), 0), 59))
A = lambda n, ph: addr(line(n, ph))
T0 = lambda a, b, ph: [A(k + 1, ph) for k in range(a, b)]
T1 = lambda a, b, ph: [A(k + 1, ph) & 255 | A(k + 2, ph) & 0xFF00 for k in range(a, b)]
# ---------- path
DA, DB = 8, 19                                                            # last position where both / one address write is before the line end
TEST = [(8, 'tab0'), (9, 'tab0'), (10, 'tab0'), (9, 'tab1'), (10, 'tab1'), (20, 'tab1'), (21, 'tab1'), (20, 'tab0+2'), (21, 'tab0+2'), (22, 'tab0+2')] if os.environ.get('TEST') else None
rec = []
for t in range(256):
    cx = round(24 + 17 * math.sin(2 * math.pi * t / 256 * 2)); y = round(29 + 29 * math.sin(2 * math.pi * t / 256 * 3 + .7))
    d = cx - 13; v = d + 7; assert 0 <= v <= 36
    case = 'tab0' if d <= DA else 'tab1' if d <= DB else 'tab0+2'
    if TEST: d, case = TEST[min(t // 25, 9)]; v, y = d + 7, 29
    rec.append((f'slide+{36 - v}', f'slide2+{v}', case, CB + 48 * (P - y), CB + 48 * (P - y + N - 2)))
# ---------- code
def seq(events, t):
    out, sel, bsel = [], None, False
    for l, c, reg, val in events:
        io = 64 * l + c; need = 5 if sel == reg or (reg == 'B' and bsel) else 12
        assert io - need - t >= 0, (l, c, reg); out += wait(io - need - t)
        if reg == 'B': out += ['ld bc,#7F10 : out (c),c', val, 'out (c),c']
        else:
            if sel != reg: out.append(f'ld bc,#{0xBC00 + reg:04X} : out (c),c'); sel = reg
            out.append(f'ld bc,#{0xBD00 + val:04X} : out (c),c')
        t = io + 2
    return out
r0 = addr(0)
top = seq([(73, 20, 'B', 'tint:  ld bc,#7F54'), (74, 10, 12, r0 >> 8), (74, 30, 13, r0 & 255), (75, 20, 4, 0), (75, 34, 9, 0), (75, 49, 8, 0x10)], 64 * 54 + 15)
end = seq([(B0 + N - 1, 20, 4, 32), (B0 + N - 1, 34, 9, 3), (B0 + N - 1, 50, 8, 0x30), (B0 + N + 1, 20, 'B', 'ld bc,#7F54')], 64 * (B0 + N - 2) + 35)
lib = open(H + '/../src/vislib.asm').read(); normal = lib[lib.index('normal:'):lib.index('sync:')]
db = lambda b: '\n'.join('        defb ' + ','.join(map(str, b[i:i + 32])) for i in range(0, len(b), 32))
dw = lambda w: '\n'.join('        defw ' + ','.join(map(str, w[i:i + 16])) for i in range(0, len(w), 16))
hs = [round(8.2 * math.sqrt(max(0, 1 - ((i - 59.5) / 60) ** 2))) for i in range(S)]
p0 = bytes(pages[0]); ind = lambda L: '\n'.join(x if x.startswith('tint') else '        ' + x for x in L)
src = f'''; made by tools/mkglass.py
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
        org #4000
        jp main                          ; these 3 bytes belong to the picture and are put back in main
{db(p0[3:])}
main:   ei
        xor a : call #BC0E
        ld hl,inks : xor a
mi:     push af : push hl : ld b,(hl) : ld c,b : call #BC32 : pop hl : pop af
        inc hl : inc a : cp 16 : jr nz,mi
        ld bc,0 : call #BC38
        ld b,10
mw:     push bc : call #BD19 : halt : pop bc : djnz mw
        di
        ld bc,#7F8C : out (c),c          ; ROMs off, mode 0
        ld hl,(#38) : ld (old38),hl
        ld hl,#C9FB : ld (#38),hl        ; EI : RET
        ld (savesp),sp
        ld hl,first : ld de,#4000 : ld bc,3 : ldir
        ld hl,page1 : ld de,#8000 : ld bc,2048 : ldir
        ld hl,page2 : ld de,#C000 : ld bc,2048 : ldir
        ld hl,plain : ld de,{CB} : ld bc,48 : ldir          ; all lines without the disc ...
        ld hl,{CB} : ld de,{CB + 48} : ld bc,48*{2 * P + S - 1} : ldir
        ld ix,{CB + 48 * P} : ld hl,half : ld b,{S}              ; ... then the disc's lines
ml:     push bc : ld a,(hl) : inc hl : push hl
        cp 2 : jr c,ml2
        ld c,a
        xor a : ld (ix+0),a : ld (ix+1),a : ld (ix+2),a : ld (ix+3),a
        push ix : pop hl
        ld a,11 : sub c : ld e,a : ld d,0 : add hl,de
        ld (hl),#ED : inc hl : ld (hl),#61 : inc hl         ; out (c),h
        ld a,c : add a,a : sub 4 : ld e,a : add hl,de
        ld (hl),#ED : inc hl : ld (hl),#69                  ; out (c),l
ml2:    ld de,48 : add ix,de
        pop hl : pop bc : djnz ml
        ld hl,crt : ld bc,#BC00
mc:     out (c),c : ld a,(hl) : inc hl : inc b : out (c),a : dec b
        inc c : ld a,c : cp 10 : jr nz,mc
frame:  ; ---- free time: next position, water, colour
        ld a,(tick) : inc a : ld (tick),a
        ld l,a : ld h,0 : ld d,h : ld e,l : add hl,hl : add hl,hl : add hl,de : add hl,hl   ; * 10
        ld de,path : add hl,de
        ld e,(hl) : inc hl : ld d,(hl) : inc hl : ld (j1+1),de
        ld e,(hl) : inc hl : ld d,(hl) : inc hl : ld (j2+1),de
        ld e,(hl) : inc hl : ld d,(hl) : inc hl : ld (spt+1),de
        ld e,(hl) : inc hl : ld d,(hl) : inc hl : ld (j3+1),de
        ld e,(hl) : inc hl : ld d,(hl) : ld (exitp),de
        ex de,hl : ld de,saved : push hl : ldi : ldi : ldi : pop hl
        ld (hl),#C3 : inc hl : ld de,bandend : ld (hl),e : inc hl : ld (hl),d
        ld a,(tick) : rrca : rrca : and 15 : add a,a : ld l,a : ld h,0 : ld de,wptr : add hl,de
        ld a,(hl) : inc hl : ld h,(hl) : ld l,a
        ld de,tab0+236 : ld bc,126 : ldir
        ld de,tab1+236 : ld bc,126 : ldir
        ld a,(tick) : rlca : rlca : rlca : and 7 : ld l,a : ld h,0 : ld de,tints : add hl,de : ld a,(hl) : ld (tint+1),a
        ld b,#F5
v0:     in a,(c) : rra : jr c,v0
v1:     in a,(c) : rra : jr nc,v1
        ld bc,#7F9C : out (c),c          ; clears R52 and a waiting interrupt; next one 52 lines after the 2nd HSYNC
        ei : halt
        di                               ; now exactly line 54, C0=8 after the start of VSYNC
spt:    ld sp,tab0
        ld hl,#{GL:02X}10
{ind(top)}
j1:     jp slide
slide:  defs 36
j3:     jp {CB}
bandend:
j2:     jp slide2
slide2: defs 36
{ind(end)}
        ld sp,(savesp)
        ld hl,saved : ld de,(exitp) : ldi : ldi : ldi
        ld hl,(left) : dec hl : ld (left),hl : ld a,h : or l : jp nz,frame
        ld hl,(old38) : ld (#38),hl
        exx : out (c),c : exx
        call normal
        ei : ld hl,done : ld bc,4 : ret
{normal}
plain:  out (c),l : out (c),l : defs 22
        pop de : ld bc,#BC0D : out (c),c : inc b : out (c),e : dec b : dec c : out (c),c : inc b : out (c),d
        ld bc,#BC08 : out (c),c : inc b
        assert $-plain==48
done:   defb "done"
first:  defb {p0[0]},{p0[1]},{p0[2]}
tick:   defb 0
left:   defw {FR}
savesp: defw 0
old38:  defw 0
exitp:  defw 0
saved:  defs 3
crt:    defb 63,64,49,#8E,32,0,0,14,#30,3
inks:   defb {','.join(map(str, INK))}
tints:  defb #57,#53,#5D,#4F,#4E,#52,#55,#4B
half:   defb {','.join(map(str, hs))}
path:
''' + '\n'.join(f'        defw {a},{b},{c},{d},{e}' for a, b, c, d, e in rec) + '\nwptr:   defw ' + ','.join(f'w{p}' for p in range(16)) + '\n'
for p in range(16): src += f'w{p}:\n' + dw(T0(118, 181, p)) + '\n' + dw(T1(118, 181, p)) + '\n'
src += 'tab0:\n' + dw(T0(0, 183, 0)) + '\ntab1:\n' + dw(T1(0, 183, 0)) + f'\npage1:\n{db(bytes(pages[1]))}\npage2:\n{db(bytes(pages[2]))}\n'
src += '        assert $<#8000\n        save "../build/job_glass2.bin",#4000,$-#4000\n'
open(H + '/../src/job_glass2.asm', 'w').write(src)
from PIL import Image
RGB = lambda i: tuple((0, 128, 255)[k] for k in (i // 3 % 3, i // 9, i % 3))
im = Image.new('RGB', (200, ROWS)); im.putdata([RGB(INK[v]) for v in img.flatten()]); im.resize((1000, 300), 0).save(H + '/../build/glass2-art.png')
