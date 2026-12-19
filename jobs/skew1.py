"""skew1 -- static R8 skew combined with R6=0 (conflict on C4=C9=0) and R1>R0, in an 80 line band where every line is C4=C9=0"""
SECS = 4
def band(r6, r8, r1):
    return [(68, 20, 1, r1), (69, 20, 8, r8), (70, 20, 6, r6), (71, 20, 4, 0), (71, 40, 9, 0),
            (151, 14, 4, 28), (151, 28, 9, 7), (151, 42, 6, 25), (151, 56, 8, 0), (152, 8, 1, 40), (200, 20, 7, 20)]
def setups():
    for r6, r1 in ((25, 40), (0, 40), (25, 64), (0, 64)):
        for r8 in (0x00, 0x10, 0x20, 0x30): yield f'R6={r6} R1={r1} R8={r8:02X}', band(r6, r8, r1)
