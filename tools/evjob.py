#!/usr/bin/env python3
"""evjob.py build DEF | show DEF FILE.res -- timed register writes, then the time of the next VSYNCs.
DEF is a module in jobs/ with trials() yielding (name, events, poll_line); events = [(line, c0, reg, value)].
Time 0 = start of the first VSYNC line (C4=30, C9=0) of a standard 312 line frame; line 72 = first displayed line.
c0 is the position at which the write lands (3rd us of OUT (C),r) and may run past 63."""
import importlib, os, struct, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H + '/../jobs')
def wait(n):
    out = []
    while n > 12:
        k = min(256, (n - 1) // 4)
        if n - (4 * k + 1) == 0 or n - (4 * k + 1) >= 0: out.append(f'ld b,{k & 255} : djnz $'); n -= 4 * k + 1
    assert n >= 0, n
    return out + ['nop'] * n
def code(events, poll):
    t, sel, bsel, out = 0, None, False, []
    for line, c0, reg, val in sorted(events):
        io = 64 * line + c0; need = 5 if sel == reg or (reg == 'B' and bsel) else 12
        try: out += wait(io - need - t)
        except AssertionError: raise SystemExit(f'event {line}.{c0} R{reg}={val}: {need + t - io} us too early')
        if reg == 'B':                                                   # border colour (Gate Array colour code)
            if not bsel: out.append('ld bc,#7F10 : out (c),c'); bsel = True
            out.append(f'ld bc,#7F00+{val} : out (c),c'); t = io + 2; continue
        if sel != reg: out.append(f'ld bc,#{0xBC00 + reg:04X} : out (c),c')
        out.append(f'ld bc,#{0xBD00 + val:04X} : out (c),c'); t = io + 2; sel = reg
    return out + wait(64 * poll - t)
def build(name):
    tr = list(importlib.import_module(name).trials())
    s = [open(H + '/../src/evlib.asm').read().replace('NTRIALS', str(len(tr)))]
    for i, (n, ev, poll) in enumerate(tr): s += [f'; {n}', 'call sync'] + ['        ' + x for x in code(ev, poll)] + ['call measure']
    s += ['jp finish', 'align 256', 'defs 16', f'OUTBUF: defs {len(tr) * 6}', 'OUTEND:', f'save "../build/job_{name}.bin",#4000,OUTBUF-#4000']
    open(H + f'/../src/job_{name}.asm', 'w').write('\n'.join(x if x.endswith(':') or x.startswith(';') or x.startswith('OUT') else '        ' + x if not x.startswith('; evlib') else x for x in s) + '\n')
    print(len(tr), 'trials')
T = lambda n, k: k + 11 * n + 6 * (n >> 8)
def decode(name, path):
    tr = list(importlib.import_module(name).trials()); d = open(path, 'rb').read(); w = struct.unpack('<%dH' % (len(d) // 2), d)[::-1]
    for i, (n, ev, poll) in enumerate(tr):
        a, b, c = w[3 * i:3 * i + 3]
        yield n, ev, poll, 64 * poll + T(a, 0), T(b, 15), T(c, 15)       # time of next VSYNC, its width, gap to the one after
def show(name, path):
    rows = list(decode(name, path)); ref = next(r for r in rows if r[0] == 'control'); base = ref[3]
    for n, ev, poll, t1, wd, gap in rows:
        e = ' '.join(f'R{r}={v}@{l}.{c}' for l, c, r, v in ev)
        print(f'{n:26} next VSYNC {(t1 - base) / 64:+7.1f} lines, width {wd / 64:5.1f}, then {(wd + gap) / 64:6.1f}   {e}')
if __name__ == '__main__':
    build(sys.argv[2]) if sys.argv[1] == 'build' else show(sys.argv[2], sys.argv[3])
