"""onevs -- the Gate Array's 26-HSYNC VSYNC made short with HSYNCs every 2 us (R0=0, R2=0, R3l=1).
top(n):  at the normal VSYNC, after 8 ordinary lines: n us burst on line 8. Does the black end early (border at the very top)?
mid(n):  an extra VSYNC on line 121 in the picture, squeezed into line 122. Does the picture stay locked?
The burst line is kept 64 us long in all: n us at C0=0, then R0=63-n."""
SECS = 3
def top(n, L=8):
    return [(L - 1, 50, 2, 0), (L, 0, 0, 0), (L, 14, 3, 0x81), (L, n, 0, 63 - n), (L + 1, 5, 0, 63), (L + 1, 20, 2, 46), (L + 1, 34, 3, 0x8E)]
def mid(n, L=122):
    return [(L - 1, 20, 2, 0), (L - 1, 34, 3, 0x81), (L - 1, 48, 7, 6), (L, 0, 0, 0), (L, n, 0, 63 - n),
            (L + 1, 5, 0, 63), (L + 1, 20, 2, 46), (L + 1, 34, 3, 0x8E), (L + 1, 48, 7, 30)]
def setups():
    yield 'normal', []
    for n in (29, 41, 53): yield f'top burst {n}', top(n)
    yield 'mid, no VSYNC', [e for e in mid(53) if e[2] != 7]
    yield 'midVSYNC fast 53', mid(53)
    yield 'midVSYNC fast 27', mid(27)
    yield 'midVSYNC slow', [(121, 48, 7, 6), (123, 48, 7, 30)]
