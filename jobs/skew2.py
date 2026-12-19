"""skew2 -- the R6=0 conflict (every line C4=C9=0) with each skew; second half of skew1"""
from skew1 import band
SECS = 4
def setups():
    for r6, r1 in ((0, 40), (0, 64), (25, 64)):
        for r8 in (0x00, 0x10, 0x20, 0x30): yield f'R6={r6} R1={r1} R8={r8:02X}', band(r6, r8, r1)
