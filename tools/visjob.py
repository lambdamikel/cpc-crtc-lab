#!/usr/bin/env python3
"""visjob.py DEF -- build a display job from jobs/DEF.py: setups() yields (label, events of one 312 line frame); SECS per setup.
Times as in evjob.py. The frame code repeats exactly every 19968 us, so nothing drifts."""
import importlib, os, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [H, H + '/../jobs']
from evjob import code, wait
name = sys.argv[1]; m = importlib.import_module(name); S = list(m.setups()); frames = int(m.SECS * 50)
out = [open(H + '/../src/vislib.asm').read()]
for i, (lab, ev) in enumerate(S):
    t = f'\x1f\x01\x05{i:02d} {lab}'.ljust(22)
    out += [f'        ld hl,lab{i} : call prtlab', f'        call sync', f'        ld hl,{frames} : ld (cnt),hl', '        ' + ' : '.join(wait(19968 - 8)), f'fr{i}:']
    last = max([64 * l + c + 2 for l, c, r, v in ev] or [0]); pl = last // 64 + 1
    body = code(ev, pl); rest = 19968 - 64 * pl - 17
    out += ['        ' + x for x in body + wait(rest)]
    out += ['        ld hl,(cnt) : dec hl : ld (cnt),hl : ld a,h : or l', f'        jp nz,fr{i}']
out += ['        call normal : ei : ld hl,marker : ld bc,4 : ret']
for i, (lab, ev) in enumerate(S):
    t = ([15, 1, 31, 1, 5] + list(f'{i:02d} {lab}'.ljust(20).encode()))
    out.append(f'lab{i}: defb {len(t)},' + ','.join(map(str, t)))
out += ['inks:   defb 0,6,18,2,24,8,20,15,0,3,9,1,12,4,10,13',
        '        align 256', 'bytes:  defb #C0,#0C,#CC,#30,#F0,#3C,#FC,#03']       # pens 1 to 8 (red green blue yellow magenta cyan orange black) -- both pixels
out += [f'        save "../build/job_{name}.bin",#4000,$-#4000']
open(H + f'/../src/job_{name}.asm', 'w').write('\n'.join(out) + '\n')
print(len(S), 'setups,', len(S) * (m.SECS + 0.5), 's')
