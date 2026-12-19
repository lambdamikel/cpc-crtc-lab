"""c9 -- R9 and R4 written around the end of a line: which counters move?"""
def trials():
    yield 'control', [], 130
    yield 'control2', [], 130
    for p in (0, 1, 2, 3, 4): yield f'cal R7=C4 at {p}', [(104, p, 7, 4)], 105          # blocked at C0 0,1
    for p in range(60, 69):   yield f'R9=3 on C9=3 at {p}', [(91, p, 9, 3), (93, 20, 9, 7)], 130
    for p in range(60, 69):   yield f'R9=9 on C9=7 at {p}', [(95, p, 9, 9), (99, 20, 9, 7)], 130
    for p in range(0, 5):     yield f'last line R9=0 at {p}', [(71, p, 9, 0), (73, 30, 9, 7)], 130
    for p in range(0, 5):     yield f'last line R4=39 at {p}', [(71, p, 4, 39), (150, 30, 4, 38)], 160
    yield 'R5=16', [(60, 20, 5, 16), (150, 20, 5, 0)], 160
    for l in (74, 78, 81, 85): yield f'R5=16, R4=39 in line {l}', [(60, 20, 5, 16), (l, 10, 4, 39), (150, 20, 5, 0), (151, 20, 4, 38)], 160
