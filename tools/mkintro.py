#!/usr/bin/env python3
"""mkintro.py -- src/job_intro.asm: opening of the demo video, all shown by the CPC itself: title screen, then text pages typed out
to the bass and arpeggio of the demo's tune (the melody is left for the demo). The player is taken from src/job_beam.asm."""
import os, re
H = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
B = open(H + '/src/job_beam.asm').read(); T = open(H + '/src/job_photo.asm').read()
player = B[B.index('music:  ld hl,mcnt'):B.index('; fill: A * 8 entries')]
player = re.sub(r'^lead:.*$', 'lead:   defs 128,0', player, flags=re.M)
TITLE, TYPE, HOLD = 300, 2, 225                 # frames, characters per frame, frames a full page stays
# (pen, line) ; 40 columns. pen 1 white, 2 yellow, 3 cyan
PAGES = [
 [(2, 4, 'THE QUESTION'),
  (1, 8, 'The CRTC is the video chip of the CPC.'), (1, 10, 'People have explored it for 40 years.'),
  (3, 14, 'Some say an AI could never find'), (3, 16, 'a new trick in it. Is that true?')],
 [(2, 3, 'THE EXPERIMENT'),
  (1, 6, 'Claude, an AI, works on this real CPC:'),
  (3, 9, '1'), (1, 9, 'it writes Z80 code for the CRTC'), (3, 11, '2'), (1, 11, 'a USB cable sends it to the CPC'),
  (3, 13, '3'), (1, 13, 'the CPC runs it on the real chip'), (3, 15, '4'), (1, 15, 'a live USB camera films the screen'),
  (3, 17, '5'), (1, 17, 'Claude looks, measures, retries'),
  (2, 21, 'This video was filmed by that camera.')],
 [(2, 4, 'WHAT IT FOUND'),
  (1, 8, 'A see-through layer from the CRTC,'), (1, 10, 'steered by register 8 in every line.'), (1, 12, 'We know of no earlier example.'),
  (3, 16, 'Nothing is drawn into the picture.'), (3, 18, 'Watch the light beam...')],
]
def page(p):
    o = []
    for pen, y, t in p:
        if len(t) == 1: o += [15, pen, 31, 3, y, ord(t)]; continue
        x = 6 if any(len(u[2]) == 1 and u[1] == y for u in p) else (41 - len(t)) // 2 + 1 if pen == 2 and y < 5 else 2
        assert x + len(t) <= 41, (t, x + len(t)); o += [15, pen, 31, x, y] + [ord(c) for c in t]
    return o + [255]
db = lambda v: '\n'.join('        defb ' + ','.join(map(str, v[i:i + 24])) for i in range(0, len(v), 24))
t = T.replace('; vislib.asm -- for jobs made by tools/visjob.py: shows each register setup for some seconds, with its number on screen',
              '; job_intro.asm -- made by tools/mkintro.py: opening of the demo video (title, three text pages)')
t = re.sub(r'cnt:    defw \d+.*', f'cnt:    defw {TITLE}', t)
old = '        call normal : ei : ld hl,done : ld bc,4 : ret\n'; assert old in t
t = t.replace(old, f"""        call normal : ei
        ld a,1 : call #BC0E
        ld hl,tinks : xor a
ti:     push af : push hl : ld b,(hl) : ld c,b : call #BC32 : pop hl : pop af
        inc hl : inc a : cp 4 : jr nz,ti
        ld hl,pages : ld b,{len(PAGES)}
pg:     push bc : push hl : call #BB6C : pop hl            ; clear the window
ty:     push hl : call beat : pop hl
        ld b,{TYPE}
ty1:    ld a,(hl) : inc hl : cp 255 : jr z,tyend
        push bc : push hl : call chr : pop hl : pop bc : djnz ty1
        jr ty
tyend:  push hl : ld b,{HOLD}
hold:   push bc : call beat : pop bc : djnz hold
        pop hl : pop bc : djnz pg
        di : call quiet : ei
        ld hl,done : ld bc,4 : ret
; chr: print A; control codes 15 and 31 take their parameters along at once
chr:    cp 15 : jr z,chr1 : cp 31 : jr z,chr2 : jp #BB5A
chr1:   ld b,2 : jr chrn
chr2:   ld b,3
chrn:   pop de : pop hl                  ; return address, text pointer (after the code)
        push bc : push hl : push de : call #BB5A : pop de : pop hl : pop bc : dec b
chrm:   ld a,(hl) : inc hl : push bc : push hl : push de : call #BB5A : pop de : pop hl : pop bc : djnz chrm
        push hl : push de : ret
; beat: wait for the next picture, play
beat:   call #BD19 : di : ld hl,tick : inc (hl) : call music : ei : halt : ret
tick:   defb 0
tinks:  defb 0,26,24,20
{player}pages:
{chr(10).join(db(page(p)) for p in PAGES)}
""")
t = t.replace('job_photo.bin', 'job_intro.bin')
open(H + '/src/job_intro.asm', 'w').write(t)
secs = TITLE / 50 + sum((sum(len(x[2]) + 2 for x in p) / TYPE + HOLD) / 50 for p in PAGES); print('intro about %.0f s' % secs)
