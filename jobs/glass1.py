"""glass1 -- R6=0 on C4=C9=0 gives every second byte as border (50 %). Job 0016: skew (R8=10/20) cancels that. Does R8 switch it INSIDE
the line? Then each stretch of a line is picture (R8=10), half picture / half border (00) or border (30), without touching the RAM."""
from math import sqrt
from skew1 import band
SECS = 5
def lines(f, base=0x10):
    """f(line) -> [(c0, r8), ...] for lines 76-146; base outside"""
    e = band(0, base, 64) + [(60, 20, 'B', 0x57)]
    for l in range(76, 147): e += [(l, c, 8, v) for c, v in f(l)]
    return e
box = lambda c, d, v, b=0x10: (lambda l: [(c, v), (d, b)] if 90 <= l < 130 else [])
def circle(l):
    w = 14.5 ** 2 - ((l - 111) / 2.4) ** 2
    if w < 14: return []
    w = sqrt(w); return [(round(21 - w), 0x00), (round(21 + w), 0x10)]
def setups():
    yield 'all R8=10', lines(lambda l: [])
    yield 'window 00', lines(box(10, 30, 0x00))
    yield 'window 00 in 20', lines(box(10, 30, 0x00, 0x20), 0x20)
    yield 'window 30', lines(box(10, 30, 0x30))
    yield '10 00 30 00 10', lines(lambda l: [(6, 0), (16, 0x30), (26, 0), (36, 0x10)] if 90 <= l < 130 else [])
    yield 'diagonal', lines(lambda l: [(4 + (l - 76) // 3, 0), (18 + (l - 76) // 3, 0x10)])
    yield 'circle', lines(circle)
