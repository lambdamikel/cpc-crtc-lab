"""r6under30 -- the open question in compendium 19.2.2: R8=#30 forces the border while C4 reaches R6; does R8=#00 afterwards cancel that BORDER R6?
Normal 312 line frame, C4=0 starts at line 72, so C4=10 at line 152."""
SECS = 4
R8 = [(132, 20, 8, 0x30), (172, 20, 8, 0x00)]           # border forced from the middle of C4=7 to the middle of C4=12
def setups():
    yield 'R6=10', [(60, 20, 6, 10)]
    yield 'R8=30 R6=25', [(60, 20, 6, 25)] + R8
    yield 'R8=30 R6=10', [(60, 20, 6, 10)] + R8
    yield 'R8=30 R6=10 25', [(60, 20, 6, 10)] + R8 + [(180, 20, 6, 25)]
