"""flyback -- end the Gate Array's VSYNC black as early as possible: does the beam draw during the vertical flyback?
Border white from line 1 to line 34, black for the rest. early(E): HSYNCs every 2 us from line E, C0=0; the 26th HSYNC ends on line E.
C-VSYNC starts at the end of line 1's HSYNC as usual, so the picture should not move."""
SECS = 5
W, K = 0x4B, 0x54
def early(E, n=53):
    return [(E - 2, 48, 2, 0), (E - 2, 62, 3, 0x81), (E, 0, 0, 0), (E, n, 0, 63 - n), (E + 1, 5, 0, 63), (E + 1, 20, 2, 46), (E + 1, 34, 3, 0x8E)]
def setups():
    b = [(1, 20, 'B', W), (34, 20, 'B', K)]
    yield 'normal', b
    for e in (3, 4, 5, 6, 8): yield f'black ends {e}', b + early(e)
    yield 'ends 3, no white', [(1, 20, 'B', K), (34, 20, 'B', K)] + early(3)
