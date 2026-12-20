"""type2 -- the control tests again, in a form that also keeps CRTC type 2 in step, so that one program can be compared on types 0, 1 and 2.
Compendium 12.4 and 15.6: on type 2 a line can only be recognized as a last line again if C9<>R9 on the last character of the HSYNC before. So
every band line sets R9=1 before the end of the HSYNC (C0 46-59) and R9=0 after it. R1 goes to 64 only after C0=40 of the line before
the band, because type 2 takes R12/R13 over at C0=R1 of the last line. Window = C0 12-32 in lines 90-129 of the band (lines 72-151)."""
SECS = 5
A, B, TOP, BOT = 12, 32, 90, 130
def band(r6, r8, r1=64, r9=0):
    e = [(60, 20, 'B', 0x57), (69, 20, 8, r8), (70, 20, 6, r6), (71, 14, 4, 0), (71, 28, 9, r9), (71, 54, 1, r1),
         (151, 14, 4, 28), (151, 28, 9, 7), (151, 42, 6, 25), (151, 56, 8, 0), (152, 8, 1, 40), (200, 20, 7, 20)]
    if r9 == 0: e += [(l, c, 9, v) for l in range(72, 151) for c, v in ((52, 1), (61, 0))]
    return e
def win(reg, *cv): return [(l, c, reg, v) for l in range(TOP, BOT) for c, v in cv]
def setups():
    yield 'R8 window', band(0, 0x10) + win(8, (A, 0), (B, 0x10))
    yield 'R6 window R8=00', band(1, 0x00) + win(6, (A, 0), (B, 1))
    yield 'R6 window R8=10', band(1, 0x10) + win(6, (A, 0), (B, 1))
    yield 'R8 window R6=1', band(1, 0x10) + win(8, (A, 0), (B, 0x10))
    yield 'R8 window R1=40', band(0, 0x10, 40) + win(8, (A, 0), (B, 0x10))
    yield 'R8 window R9=1', band(0, 0x10, 64, 1) + win(8, (A, 0), (B, 0x10))
    yield 'R8=10 00 30 00 10', band(0, 0x10) + win(8, (12, 0), (19, 0x30), (26, 0), (33, 0x10))
