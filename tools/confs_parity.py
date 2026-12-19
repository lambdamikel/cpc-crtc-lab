"""confs_parity.py -- the register sets of job_parity, shared by the assembler table and the analysis"""
R8 = [0x00, 0x01, 0x03, 0x10, 0x11, 0x13, 0x20, 0x21, 0x23, 0x30, 0x31, 0x33]
FR = 12                                             # frames recorded per set
def confs():
    for r8 in R8:
        ivm = r8 & 3 == 3
        for r5 in (0, 4):
            for k in ('0', 'normal', 'R4+1', '>R4'):
                if ivm: r4, r7, r9, r6 = 77, 60, 6, {'0': 0, 'normal': 50, 'R4+1': 78, '>R4': 79}[k]
                else:   r4, r7, r9, r6 = 38, 30, 7, {'0': 0, 'normal': 25, 'R4+1': 39, '>R4': 40}[k]
                yield dict(r4=r4, r5=r5, r6=r6, r7=r7, r8=r8, r9=r9, k=k)
if __name__ == '__main__':
    c = list(confs())
    print(f'NCONF equ {len(c)}\nFRAMES equ {FR}\nconfs:')
    for x in c: print('        defb %d,%d,%d,%d,%d,%d' % tuple(x[r] for r in ('r4', 'r5', 'r6', 'r7', 'r8', 'r9')))
