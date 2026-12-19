"""controls -- the see-through layer against its nearest known relatives. Window = C0 10-30 in lines 90-129 of the band (R4=0)."""
from glass1 import lines, box
SECS = 5
def r6(base):
    """R8 fixed; R6 1 -> 0 -> 1 in the line: the way to cancel the alternation that the compendium describes"""
    e = [x if x[2] != 6 or x[3] != 0 else (x[0], x[1], 6, 1) for x in lines(lambda l: [], base)]
    return e + [(l, c, 6, v) for l in range(90, 130) for c, v in ((10, 0), (30, 1))]
def setups():
    yield 'R8 window', lines(box(10, 30, 0x00))
    yield 'R6 window R8=00', r6(0x00)
    yield 'R6 window R8=10', r6(0x10)
    yield 'R8 window R6=1', [x if x[2] != 6 or x[3] != 0 else (x[0], x[1], 6, 1) for x in lines(box(10, 30, 0x00))]
    yield 'R8 window R1=40', [x if x[2] != 1 else (x[0], x[1], 1, 40) for x in lines(box(10, 30, 0x00))]
    yield 'R8 window R9=1', [x if not (x[2] == 9 and x[3] == 0) else (x[0], x[1], 9, 1) for x in lines(box(10, 30, 0x00))]
