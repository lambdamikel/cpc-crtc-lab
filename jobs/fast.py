"""fast -- HSYNCs every few us (R0=0..3, R2=0): how fast does R52 count, and can the Gate Array's VSYNC be squeezed into one line?
Line 72+n is C4=n/8, C9=n%8; lines 120-127 are C4=6. The burst starts on line 122, C0=0 (C9=2, so C4/C9 have no reason to move)."""
def burst(r0, r3l, n, r7=None):
    e = [(120, 62, 3, 0x80 | r3l), (121, 20, 2, 0), (122, 0, 0, r0)]
    if r7 is not None: e += [(121, 40, 7, r7)]
    return e + [(122, n, 0, 63), (122, n + 15, 2, 46), (122, n + 30, 3, 0x8E)]
def trials():
    yield 'control, R52=0 at line 80', [(80, 10, 'RMR', 0x9D), (128, 0, 'EI', 0)]
    yield 'control, R52=0 at line 100', [(100, 10, 'RMR', 0x9D), (140, 0, 'EI', 0)]
    start = [(120, 10, 'RMR', 0x9D), (121, 2, 'EI', 0)]
    for r0 in (0, 1, 2, 3):
        for r3l in (1, 2):
            yield f'burst R0={r0} R3l={r3l}', start + burst(r0, r3l, 300)
    yield 'burst R0=0 R3l=3', start + burst(0, 3, 300)
    old = [(80, 10, 'RMR', 0x9D), (121, 2, 'EI', 0)]                                   # R52 about 41 when the burst starts
    yield 'R52 high, burst, no VSYNC', old + burst(0, 1, 300)
    yield 'R52 high, VSYNC, normal lines', old + [(121, 40, 7, 6), (123, 40, 7, 30)]
    yield 'R52 high, VSYNC, burst R0=0', old + burst(0, 1, 300, 6)
    yield 'R52 high, VSYNC, burst R0=1', old + burst(1, 1, 300, 6)
    yield 'R52 low, VSYNC, burst R0=0', start + burst(0, 1, 300, 6)
    yield 'R52 low, VSYNC, burst R0=1', start + burst(1, 1, 300, 6)
