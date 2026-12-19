#!/usr/bin/env python3
"""mkrefresh.py FRAMES [same|two|four] -- (how many quarters of 512 bytes the video fetches) src/job_refresh.asm: does RAM fade while example/seethru.asm shows the same bytes on every line?
Fills #5000-#67FF with #FF and #6800-#7FFF with #00, runs the example for FRAMES, counts changed bytes.
Result: 256 counters by low address byte, 48 by high byte (#50..#7F), 1 byte frames/10."""
import os, sys
H = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); N = int(sys.argv[1]); V = sys.argv[2] if len(sys.argv) > 2 else 'same'
s = open(H + '/example/seethru.asm').read()
def rep(a, b):
    global s
    assert s.count(a) == 1, (s.count(a), a); s = s.replace(a, b)
rep('        ei\n        ld b,25 : call wait\n        di\n', '''        ei
        ld b,25 : call wait
        di
        ld hl,#5000 : ld de,#5001 : ld bc,#17FF : ld (hl),#FF : ldir
        inc hl : inc de : ld bc,#17FF : ld (hl),0 : ldir
''')
rep('left:   defw 600', f'left:   defw {N}')
rep('rrca : and #C0', 'rrca : and ' + {'same': '0', 'two': '#40', 'four': '#C0'}[V])
rep('        ld hl,(old38) : ld (#38),hl\n', '''        ld hl,rsl : ld de,rsl+1 : ld bc,303 : ld (hl),0 : ldir
        ld hl,#5000
ck:     ld a,h : cp #68 : ld a,#FF : jr c,ck1 : xor a
ck1:    cp (hl) : jr z,ck2
        ex de,hl : ld h,rsl/256 : ld l,e : call bump : ld a,d : sub #50 : ld l,a : ld h,rsl/256+1 : call bump : ex de,hl
ck2:    inc hl : ld a,h : cp #80 : jr nz,ck
        ld hl,(old38) : ld (#38),hl
''')
rep('        ld hl,left : ld bc,2 : ret\n', '        ld hl,rsl : ld bc,305 : ret\nbump:   inc (hl) : ret nz : dec (hl) : ret\n')
rep('        save "../build/job_example.bin",#4000,$-#4000', f'        align 256\noutbuf:\nrsl:    defs 304,0\n        defb {min(255, N // 10)}\noutend:\n        save "../build/job_refresh.bin",#4000,$-#4000')
open(H + '/src/job_refresh.asm', 'w').write(s)
