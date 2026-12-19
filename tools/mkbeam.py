#!/usr/bin/env python3
"""mkbeam.py [FRAMES] -- makes src/job_beam.asm: see-through shapes that change on every line and every frame, over a 224 line picture.
Every band line is one 64 us routine, called by RET from a table: [routine][R12/R13 of the next line]. A routine switches R8 twice:
#10 (picture) -> #00 (every second byte is border) after a NOPs -> #10 after m more. There is one routine for each of the 253 pairs (a, m)
and one without a shape, so a new shape is nothing but a new table."""
import math, os, sys
import numpy as np
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H)
from evjob import wait
N, B0, D, ROWS, L0, LN = 224, 60, 9, 60, 40, 160; FR = int(sys.argv[1]) if len(sys.argv) > 1 else 2400
# ---------- picture: 200 x 60 in mode 0; rows 0-15 three lines high, 16-59 two lines, then the lake: the same rows backwards
INK = [0, 1, 4, 5, 3, 6, 15, 24, 26, 14, 13, 9, 2, 11, 20, 12]
bay = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16
img = np.zeros((ROWS, 200), int); ramp = [0, 0, 1, 1, 2, 4, 5, 6, 7]; rng = np.random.default_rng(8)
for y in range(ROWS):
    for x in range(200):
        g = (y / 50) ** 1.7 * 8 - 0.004 * abs(x - 46) - .25; g = min(max(g, 0), 7.99); i = int(g); img[y, x] = ramp[i + (g - i > bay[y % 4, x % 4])]
for _ in range(60):
    y, x = int(rng.integers(0, 24)), int(rng.integers(0, 200)); img[y, x] = rng.choice([8, 10, 13])
ridge = lambda x, a, f, p: a * abs(math.sin(x * f + p)) + a * .45 * abs(math.sin(x * f * 2.7 + p * 2)) + a * .12 * math.sin(x * f * 9)
for x in range(200):
    a, b = int(47 - ridge(x, 9, .024, .9)), int(58 - ridge(x, 7, .031, 2.4))
    for y in range(a, ROWS): img[y, x] = 12 if y == a else 1
    for y in range(b, ROWS): img[y, x] = 11 if y == b else 0
for x0, w, h in ((128, 9, 5), (141, 6, 8), (150, 12, 4), (38, 8, 5), (49, 5, 7)):   # houses with lit windows
    for y in range(57 - h, 60):
        for x in range(x0, x0 + w): img[y, x] = 0
    for y in range(58 - h, 58, 2):
        for x in range(x0 + 1, x0 + w - 1, 2): img[y, x] = 7 if rng.random() < .6 else 0
for y in range(3, 15):                                                    # the triangle, its three lamps and the red one
    w = (y - 2) * 1.7
    for x in range(200):
        if abs(x - 99.5) <= w: img[y, x] = 9 if y == 14 or abs(x - 99.5) > w - 1.8 else 0
for x, y, c in ((99, 4, 8), (100, 4, 8), (81, 14, 8), (82, 14, 8), (117, 14, 8), (118, 14, 8), (98, 10, 5), (99, 10, 5), (100, 10, 5), (101, 10, 5), (99, 9, 5), (100, 9, 5), (99, 11, 5), (100, 11, 5)): img[y, x] = c
def enc(a, b):
    v = 0
    for p, s in ((a, 1), (b, 0)): v |= ((p & 1) << 6 | (p >> 1 & 1) << 2 | (p >> 2 & 1) << 4 | (p >> 3 & 1)) << s
    return v
pages = [bytearray(2048) for _ in range(3)]
for y in range(ROWS):
    for k in range(100): pages[y // 20][y % 20 * 100 + k] = enc(int(img[y, 2 * k]), int(img[y, 2 * k + 1]))
def addr(row): return (0x10, 0x20, 0x30)[row // 20] << 8 | (row % 20 * 50)
def row(n, ph=0):
    if n < 48: return n // 3
    if n < 136: return 16 + (n - 48) // 2
    j = n - 136; return int(min(max(59 - j * 60 / 88 + (.6 + j / 26) * math.sin(j * 0.5 - ph * math.pi / 4) * (j > 2), 0), 59))
lrow = lambda r: 3 * r if r < 16 else 48 + 2 * (r - 16)
# ---------- shapes: per line (centre, half width) in characters, or None
idx, k = {}, 1
for a in range(22):
    for m in range(22 - a): idx[a, m] = k; k += 1
def code_of(c, h):
    if h is None or h < 2: return 0
    on, off = round(c - h), round(c + h); on = max(on, D + 2); off = min(off, D + 27); m = max(off - on - 4, 0); a = min(on - D - 2, 21 - m); return idx[a, m]
def beam(s, l):
    if not 47 <= l <= 124: return 24, None
    u = (l - 47) / 77; h = 2 + 3.3 * u
    if l > 112: h *= math.sqrt(max(0, 1 - ((l - 112) / 12.5) ** 2))
    return 24.2 + 7.2 * s * u, h
NB, NR = 35, 27; movie = []
for f in range(NB):
    s = -1 + 2 * f / (NB - 1); fr = []
    for l in range(L0, L0 + LN):
        if l < 136: fr.append(code_of(*beam(s, l)))
        else:
            j = l - 136; c, h = beam(s, lrow(59 - j * 60 / 88)); fr.append(code_of(c + .6 * math.sin(j * .9), h))
    movie.append(fr)
for f in range(NR):
    t = 2 * math.pi * f / NR; fr = []
    for i in range(LN):
        e = min(1, (i + 1) / 14, (LN - i) / 14); c = 24.2 + 6.3 * math.sin(i * .045 + t) * math.sin(math.pi * i / LN * .9 + .3); h = (3.9 + 1.9 * math.sin(i * .09 - 2 * t)) * math.sqrt(e)
        fr.append(code_of(c, h))
    movie.append(fr)
steps = [(round((NB - 1) * (.5 - .5 * math.cos(2 * math.pi * i / 72))), 0x43 if i % 72 < 36 else 0x4B) for i in range(144)]
steps += [(NB + i % NR, (0x53, 0x57, 0x5F, 0x5D, 0x4F)[i // NR]) for i in range(5 * NR)]
# ---------- music: note 0 = C2
NN = {n: i for i, n in enumerate('C C# D D# E F F# G G# A A# B'.split())}
note = lambda t: 0 if t == '-' else NN[t[:-1]] + 12 * (int(t[-1]) - 2)
LEAD = """A4 - - C5 - B4 A4 -   F4 - - A4 - - C5 -    G4 - - E4 - - G4 -    D5 - - B4 - - G4 -
          A4 - - C5 - E5 D5 C5  A4 - - F4 - - A4 -    D5 - - F5 - E5 D5 -   E5 - - - B4 - G#4 -
          C5 - A4 - F5 - - E5   D5 - B4 - G5 - - F5   E5 - - C5 - A4 - C5   E5 - - - - - D5 C5
          A4 - C5 - F5 - E5 C5  B4 - D5 - G5 - D5 B4  C5 - - G4 - E4 - G4   B4 - - G#4 - E4 - -""".split()
CH = 'Am F C G Am F Dm E F G Am Am F G C E'.split(); assert len(LEAD) == 128
MUS = 'lead:   defb ' + ','.join(str(note(t)) for t in LEAD) + '\nchords: defb ' + ','.join(str(NN[c.rstrip('m')] | (0 if c[-1] == 'm' else 128)) for c in CH)
MUS += '\nnotes:  defw ' + ','.join(str(round(62500 / (65.406 * 2 ** (i / 12)))) for i in range(62))
# ---------- timed code
def seq(events, t, sel=None, bsel=False):
    out = []
    for l, c, reg, val in events:
        io = 64 * l + c; need = 5 if sel == reg or (reg == 'B' and bsel) else 12
        assert io - need - t >= 0, (l, c, reg, io - need - t); out += wait(io - need - t)
        if reg == 'B': out += ['ld bc,#7F10 : out (c),c', val, 'out (c),c']
        else:
            if sel != reg: out.append(f'ld bc,#{0xBC00 + reg:04X} : out (c),c'); sel = reg
            out.append(f'ld bc,#{0xBD00 + val:04X} : out (c),c')
        t = io + 2
    return out, t
R2 = 51; T_DI = 64 * 53 + 11 if R2 > 50 else 64 * 54 + 9                  # time after HALT, RST, DI
r0 = addr(row(0)); E = B0 + N - 1
top, t = seq([(B0 - 2, 10, 12, r0 >> 8), (B0 - 2, 30, 13, r0 & 255), (B0 - 1, 6, 4, 0), (B0 - 1, 20, 9, 0), (B0 - 1, 34, 8, 0x30), (B0 - 1, 48, 'B', 'tint:  ld bc,#7F54'), (B0 - 1, 55, 8, 0x10)], T_DI + 8)
top += ['ld c,13'] + wait(64 * B0 + D - 3 - 2 - t) + ['ret']
end, _ = seq([(E, 20, 4, 21), (E, 34, 9, 3), (E, 50, 8, 0x30), (E + 1, 0, 'B', 'ld bc,#7F54')], 64 * (E - 1) + D)
lib = open(H + '/../src/vislib.asm').read(); normal = lib[lib.index('normal:'):lib.index('sync:')]
db = lambda b: '\n'.join('        defb ' + ','.join(map(str, b[i:i + 32])) for i in range(0, len(b), 32))
ind = lambda L: '\n'.join(x if x.startswith('tint') else '        ' + x for x in L)
p0 = bytes(pages[0]); p2 = bytes(pages[2])
src = f'''; made by tools/mkbeam.py
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
TAB     equ #8800                        ; [routine][address] for each line, below the runner at #9000
CLO     equ #8C00                        ; routine addresses, low and high bytes
CHI     equ #8D00
RLO     equ #8E00                        ; picture row addresses
RHI     equ #8F00
ROUT    equ #C800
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
        ld hl,page2a : ld de,#C000 : ld bc,1024 : ldir
        ld hl,page2b : ld bc,976 : ldir
        ld ix,done : call sums           ; checksums of all displayed memory, before ...
        ; the routines
        ld de,ROUT : ld hl,CLO : xor a : call copy          ; number 0: no shape
        ld a,#ED : ld (ROUT),a : ld (ROUT+2),a : ld a,#69 : ld (ROUT+1),a : ld (ROUT+3),a
        ld b,0                           ; a
ga:     ld c,0                           ; m
gm:     push de : call copy
        ex (sp),hl                       ; HL = this routine, CLO pointer on the stack
        push de
        ld d,0 : ld e,b : add hl,de : ld (hl),#ED : inc hl : ld (hl),#61 : inc hl     ; OUT (C),H
        ld e,c : add hl,de : ld (hl),#ED : inc hl : ld (hl),#69                      ; OUT (C),L
        pop de : pop hl
        inc c : ld a,b : add a,c : cp 22 : jr nz,gm
        inc b : ld a,b : cp 22 : jr nz,ga
        ; row addresses
        ld hl,rows : ld de,RLO : ld bc,60 : ldir
        ld de,RHI : ld bc,60 : ldir
        ; the line table
        ld hl,lrows : ld ix,TAB : ld b,{N - 2}
gt:     ld a,(ROUT_LO) : ld (ix+0),a : ld a,(ROUT_HI) : ld (ix+1),a
        ld e,(hl) : inc hl : ld d,RLO/256 : ld a,(de) : ld (ix+2),a : inc d : ld a,(de) : ld (ix+3),a
        ld de,4 : add ix,de : djnz gt
        ld hl,bandend : ld (ix+0),l : ld (ix+1),h
        ld bc,#F782 : out (c),c          ; PPI: port A to the sound chip
        ld e,4 : ld a,6 : call ay
        ld hl,crt : ld bc,#BC00
mc:     out (c),c : ld a,(hl) : inc hl : inc b : out (c),a : dec b
        inc c : ld a,c : cp 10 : jr nz,mc
        ld b,#F5                         ; first time: wait for VSYNC
v0:     in a,(c) : rra : jr c,v0
v1:     in a,(c) : rra : jr nc,v1
v2:     in a,(c) : rra : jr c,v2
v3:     in a,(c) : rra : jr nc,v3
        ld bc,#7F9C : out (c),c
        jp wok
frame:  ; ---- free time, at most 80 lines: shape, half of the lake, colour
        ld hl,(step) : ld a,(tick) : inc a : ld (tick),a : rra : jr c,fr1
        inc hl : inc hl : ld a,(hl) : inc a : jr nz,fr0 : ld hl,steps
fr0:    ld (step),hl
fr1:    ld a,(hl) : inc hl : ld e,(hl) : ld hl,tint+1 : ld (hl),e
        ld l,a : ld h,0 : add hl,hl : add hl,hl : add hl,hl : add hl,hl : add hl,hl : ld d,h : ld e,l
        add hl,hl : add hl,hl : add hl,de : ld de,movie : add hl,de                 ; * 160
        ld de,TAB+{4 * L0} : ld b,CLO/256 : ld a,{LN // 8} : call fill
        ld a,(tick) : and 3 : jr nz,wnext
        ld a,(tick) : rrca : rrca : and 7 : ld l,a : ld h,0 : ld e,l : ld d,h  ; phase * 88
        add hl,hl : add hl,hl : add hl,de : add hl,hl : add hl,de : add hl,hl : add hl,hl : add hl,hl
        ld de,water : add hl,de
        ld de,TAB+{4 * 135 + 2} : jr wfill
wnext:  ld hl,(wsrc) : ld de,(wdst)
wfill:  ld b,RLO/256 : ld a,(tick) : and 3 : cp 3 : ld a,3 : jr nz,wf1 : dec a         ; 24+24+24+16 lines
wf1:    call fill : ld (wsrc),hl : ld (wdst),de
        call music
wok:    ei : halt
        di
        ld sp,TAB                        ; exact from here on
        ld hl,#0010 : ld a,8
{ind(top)}
bandend:
{ind(end)}
        ld bc,#7F9C : out (c),c          ; R52=0; VSYNC comes before it reaches 32, so the next interrupt is 52 lines after VSYNC
        ld sp,(savesp)
        ld hl,(left) : dec hl : ld (left),hl : ld a,h : or l : jp nz,frame
        call quiet
        ld ix,done+6 : call sums         ; ... and after the show
        ld hl,(old38) : ld (#38),hl
        exx : out (c),c : exx
        call normal
        ei : ld hl,done : ld bc,12 : ret
; music: 50 times a second; channel A arpeggio, B bass with a noise tick, C melody
music:  ld hl,mcnt : inc (hl) : ld a,(hl) : cp 7 : jr nz,mu3
        ld (hl),0 : ld hl,mstep : ld a,(hl) : inc a : and 127 : ld (hl),a
        ld e,a : ld d,0 : ld hl,lead : add hl,de : ld a,(hl) : or a : jr z,mu1
        ld (lnote),a : ld a,14 : ld (lvol),a
mu1:    ld a,e : and 7 : ld c,a : ld b,0 : ld hl,bpat : add hl,bc : ld a,(hl) : or a : jp m,mu2
        ld (boff),a : ld a,14 : ld (bvol),a
mu2:    ld a,e : rrca : rrca : rrca : and 15 : ld e,a : ld hl,chords : add hl,de
        ld a,(hl) : and 127 : ld (croot),a
        ld a,(hl) : rlca : and 1 : add a,3 : ld (third),a
mu3:    ld a,(tick) : and 3 : jr nz,mu5
        ld hl,lvol : ld a,(hl) : cp 8 : jr c,mu4 : dec (hl)
mu4:    inc hl : ld a,(hl) : or a : jr z,mu5 : dec (hl)
mu5:    ld a,(tick) : rrca : and 3 : ld e,a : ld d,0 : ld hl,arp : add hl,de
        ld a,(croot) : add a,(hl) : add a,24 : call period
        xor a : call ay : inc a : ld e,d : call ay
        ld hl,boff : ld a,(croot) : add a,(hl) : call period
        ld a,2 : call ay : inc a : ld e,d : call ay
        ld a,(lnote) : call period
        ld a,(tick) : rrca : rrca : and 1 : add a,e : ld e,a                         ; a little vibrato
        ld a,4 : call ay : inc a : ld e,d : call ay
        ld a,(mcnt) : cp 2 : ld e,#38 : jr nc,mu6 : ld a,(mstep) : and 3 : cp 2 : jr nz,mu6 : ld e,#28
mu6:    ld a,7 : call ay
        ld a,(mcnt) : srl a : neg : add a,10 : ld e,a : ld a,8 : call ay
        ld a,(bvol) : ld e,a : ld a,9 : call ay
        ld a,(lvol) : ld e,a : ld a,10
; ay: E to sound register A; A stays
ay:     ld b,#F4 : out (c),a : ld bc,#F6C0 : out (c),c : ld c,0 : out (c),c
        ld b,#F4 : out (c),e : ld bc,#F680 : out (c),c : ld c,0 : out (c),c
        ret
period: add a,a : ld e,a : ld d,0 : ld hl,notes : add hl,de : ld e,(hl) : inc hl : ld d,(hl) : ret
quiet:  ld e,0 : ld a,8 : call ay : inc a : call ay : inc a : call ay : ld e,#3F : ld a,7 : jr ay
mcnt:   defb 6
mstep:  defb 127
lnote:  defb 33
lvol:   defb 0
bvol:   defb 0                           ; must follow lvol
boff:   defb 0
croot:  defb 9
arp:    defb 0
third:  defb 3,7,12
bpat:   defb 0,255,12,0,255,0,7,12
{MUS}
; fill: A * 8 entries. C=(HL+); (DE)=word from the tables at page B and B+1; DE+4
fill:   ld (fillc),a
fl:     repeat 8
        ld c,(hl) : inc hl : ld a,(bc) : ld (de),a : inc b : inc e : ld a,(bc) : ld (de),a : dec b : inc de : inc e : inc de
        rend
        ld a,(fillc) : dec a : ld (fillc),a : jp nz,fl
        ret
; copy: template to DE, its address into the table at HL (CLO/CHI); DE and HL go on
copy:   ld (hl),e : inc h : ld (hl),d : dec h : inc l
        push hl : push bc : ld hl,plain : ld bc,46 : ldir : pop bc : pop hl : ret
plain:  defs 26
        pop de : dec b : out (c),c : inc b : out (c),e : dec b : dec c : out (c),c : inc b : out (c),d
        dec b : inc c : out (c),a : inc b : ret
        assert $-plain==46
; sums: for the three displayed blocks of 2000 bytes a 16 bit checksum that also depends on the order, to (IX)
sums:   ld hl,#4000 : call sum : ld hl,#8000 : call sum : ld hl,#C000
sum:    ld de,0 : ld bc,2000
su1:    ld a,(hl) : inc hl : ex de,hl : add hl,hl : jr nc,su2 : inc hl
su2:    add a,l : ld l,a : jr nc,su3 : inc h
su3:    ex de,hl : dec bc : ld a,b : or c : jr nz,su1
        ld (ix+0),e : ld (ix+1),d : inc ix : inc ix : ret
{normal}
done:   defs 12
first:  defb {p0[0]},{p0[1]},{p0[2]}
tick:   defb 1
fillc:  defb 0
step:   defw steps
wsrc:   defw water+48
wdst:   defw TAB+{4 * 183 + 2}
left:   defw {FR}
savesp: defw 0
old38:  defw 0
ROUT_LO: defb ROUT&255
ROUT_HI: defb ROUT/256
crt:    defb 63,64,{R2},#8E,21,0,0,7,#30,3
inks:   defb {','.join(map(str, INK))}
rows:   defb {','.join(str(addr(r) & 255) for r in range(60))}
        defb {','.join(str(addr(r) >> 8) for r in range(60))}
lrows:
{db([row(n + 1) for n in range(N - 2)])}
steps:
{db([v for s in steps for v in s] + [255])}
water:
{db([row(136 + j, p) for p in range(8) for j in range(88)])}
movie:
''' + '\n'.join(db(f) for f in movie) + f'''
page2b:
{db(p2[1024:2000])}
        print 'free bytes below #8000:',#8000-$
        assert $<=#8000
        defs #8000-$
{db(bytes(pages[1]))}
page2a:
{db(p2[:1024])}
        save "../build/job_beam.bin",#4000,$-#4000
'''
open(H + '/../src/job_beam.asm', 'w').write(src)
# ---------- preview as it should look on the CPC
RGB = np.array([[(0, 128, 255)[k] for k in (i // 3 % 3, i // 9, i % 3)] for i in INK])
def preview(f, tint):
    out = np.zeros((N, 800, 3), 'uint8'); inv = {v: k for k, v in idx.items()}
    for l in range(N):
        out[l] = np.repeat(RGB[img[row(l)]], 4, 0)
        if L0 <= l < L0 + LN and movie[f][l - L0]:
            a, m = inv[movie[f][l - L0]]
            for c in range(D + 2 + a, D + 6 + a + m): out[l, c * 16 + 8:c * 16 + 16] = tint
    return Image.fromarray(out).resize((800, 448), 0)
o = Image.new('RGB', (1610, 906)); [o.paste(preview(f, t), (x, y)) for f, t, x, y in ((4, (255, 255, 128), 0, 0), (24, (255, 255, 255), 810, 0), (NB + 3, (0, 255, 255), 0, 458), (NB + 16, (128, 128, 255), 810, 458))]
o.save(H + '/../build/beam-preview.png'); print(len(movie), 'shape frames,', len(steps), 'steps')
