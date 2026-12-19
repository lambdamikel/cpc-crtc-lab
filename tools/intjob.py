#!/usr/bin/env python3
"""intjob.py build DEF | show DEF FILE.res -- timed register writes, then the exact time of the first interrupt after EI.
Events as in evjob.py: (line, c0, reg, value); extra regs: 'RMR' (value #9D: clears R52 and a pending interrupt), 'EI'.
After EI only straight code runs, so the return address of the interrupt is its time (1 us steps). Each trial runs twice."""
import importlib, os, struct, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [H, H + '/../jobs']
from evjob import wait
SLED = 70 * 64
def code(events):
    """-> asm before EI, [(asm, bytes, us)] after EI, time of the EI's end"""
    t, sel, pre, post, t_ei = 0, None, [], [], None
    def emit(a, b, us): post.append((a, b, us)) if t_ei is not None else pre.append(a)
    def pause(n):
        assert n >= 0, (events, n)
        if t_ei is None: pre.extend(wait(n))
        elif n: post.append((f'defs {n}', n, n))
    for line, c0, reg, val in sorted(events, key=lambda e: 64 * e[0] + e[1]):
        io = 64 * line + c0
        if reg == 'EI': pause(io - 1 - t); pre.append('ei'); t = t_ei = io; continue
        need = 5 if reg == 'RMR' or sel == reg else 12
        pause(io - need - t)
        if reg == 'RMR': emit(f'ld bc,#{0x7F00 + val:04X}', 3, 3)
        else:
            if sel != reg: emit(f'ld bc,#{0xBC00 + reg:04X}', 3, 3); emit('out (c),c', 2, 4); sel = reg
            emit(f'ld bc,#{0xBD00 + val:04X}', 3, 3)
        emit('out (c),c', 2, 4); t = io + 2
    return pre, post + [('jp sled', 3, 3)], t_ei
def build(name):
    tr = list(importlib.import_module(name).trials())
    lib = open(H + '/../src/evlib.asm').read().split('; measure:')[0].replace('        jp trials\n', '        jp istart\n')
    s = [lib, '''
istart: ld bc,#7F8D : out (c),c          ; both ROMs off: #38 is RAM now
        ld hl,(#38) : ld (old38),hl : ld a,(#3A) : ld (old38+2),a
        ld a,#C3 : ld (#38),a : ld hl,isr : ld (#39),hl
        ld hl,sled : ld de,sled+1 : ld bc,SLEDLEN : ld (hl),0 : ldir
        ld a,#C3 : ld (sled+SLEDLEN),a : ld hl,noint : ld (sled+SLEDLEN+1),hl
        ld ix,OUTBUF
        ld hl,sled : call store
        jp trials
store:  ld (ix+0),l : ld (ix+1),h : inc ix : inc ix : ret
isr:    pop hl                           ; return address
got:    di
        call store
        call normal
        ld bc,#7F9D : out (c),c
        ld hl,(next) : jp (hl)
noint:  di : ld hl,0 : jr got
ifin:   ld hl,(old38) : ld (#38),hl : ld a,(old38+2) : ld (#3A),a
        exx : out (c),c : exx
        jp finish
old38:  defs 3
next:   defw 0
oldsp:  defw 0
rp:     defw 0
trials:''']
    k = 0
    for n, ev in tr:
        pre, post, _ = code(ev)
        for rep in (0, 1):
            s += [f'; {n}', f'        ld hl,nx{k} : ld (next),hl', f'        ld hl,ei{k} : call store', '        call sync'] + ['        ' + x for x in pre]
            s += [f'ei{k}:'] + ['        ' + a for a, _, _ in post] + [f'nx{k}:']; k += 1
    s += ['        jp ifin', f'SLEDLEN equ {SLED}', f'OUTBUF: defs {2 + 4 * k}', 'OUTEND:', f'sled    equ OUTEND',
          f'        save "../build/job_{name}.bin",#4000,OUTBUF-#4000']
    open(H + f'/../src/job_{name}.asm', 'w').write('\n'.join(s) + '\n'); print(len(tr), 'trials, twice each')
def decode(name, path):
    w = struct.unpack('<%dH' % (os.path.getsize(path) // 2), open(path, 'rb').read()); k = 1
    for n, ev in importlib.import_module(name).trials():
        _, post, t_ei = code(ev); r = []
        for rep in (0, 1):
            base, at = w[k], w[k + 1]; k += 2
            if at == 0: r.append(None); continue
            off, t = at - base, t_ei
            for a, b, us in post:
                if a == 'jp sled' and off >= b or a != 'jp sled' and off >= b: off -= b; t += us
                else: break
            else: off = None
            if w[0] <= at < w[0] + SLED + 3: t = t_ei + sum(x[2] for x in post) + at - w[0]
            elif off is not None and a.startswith('defs'): t += off
            r.append(t)
        yield n, ev, r
def show(name, path):
    f = lambda t: '  none ' if t is None else f'{t // 64:4d}.{t % 64:02d}'
    for n, ev, r in decode(name, path): print(f'{n:34} first interrupt at {f(r[0])}' + ('' if r[0] == r[1] else f'  / second run {f(r[1])}'))
if __name__ == '__main__': build(sys.argv[2]) if sys.argv[1] == 'build' else show(sys.argv[2], sys.argv[3])
