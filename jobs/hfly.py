"""hfly -- does the beam draw during the HORIZONTAL flyback? HSYNC shortened to 6 us; in lines 130-229 the border is bright only from
C0=52 to 59, when the beam is on its way back to the left (first visible column is about C0=61). A haze over the band = yes."""
SECS = 5
K, W, R, B = 0x54, 0x4B, 0x4C, 0x55
def band(col, r3, a=52, b=59):
    return [(40, 20, 'B', K), (41, 20, 3, 0x80 | r3)] + [(l, c, 'B', v) for l in range(130, 230) for c, v in ((a, col), (b, K))]
def setups():
    yield 'R3=6 black', band(K, 6)
    yield 'R3=6 white', band(W, 6)
    yield 'R3=14 white', band(W, 14)
    yield 'R3=6 red', band(R, 6)
    yield 'R3=6 blue', band(B, 6)
