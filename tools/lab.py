#!/usr/bin/env python3
"""lab.py -- talk to the CRTC lab on the real CPC through the LambdaSpeak card
  lab.py slots                     ROM slots as the card reports them
  lab.py number SLOT N             give a ROM slot a number (255 = silent)
  lab.py rom SLOT N FILE           upload a 16 KB ROM
  lab.py run JOB.bin [seconds]     upload a job, wait for the result, save it under log/
  lab.py state                     state of the job on the disc in the drive
Needs dskloader.py from https://github.com/lambdamikel/lambdaspeak4 (folder tools; path in LAMBDASPEAK_TOOLS)
"""
import glob, os, sys, time
sys.path.insert(0, os.environ.get('LAMBDASPEAK_TOOLS') or os.path.expanduser('~/git/lambdaspeak4/tools')); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dskloader as D, labdisc as L
LOG = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'log')
def card(): return D.open_card(sorted(glob.glob('/dev/ttyACM*'))[0])
def say(p, data, secs=1.5, until=None):
    p.reset_input_buffer(); p.write(data); p.flush()
    t, out = time.time(), b''
    while time.time() - t < secs and not (until and until in out): out += p.read(4096)
    return out.decode('latin1')
def quiet(p):
    for _ in range(20):
        t = say(p, b'a', 0.6)
        if 'dectalk ring: 0 queued' in t and 'dectalk peak     0' in t: return True
        time.sleep(0.3)
    return False
def drive(p):
    r = D.download(p, 0)
    return next(bytes(x) for x in (r if isinstance(r, tuple) else (r,)) if isinstance(x, (bytes, bytearray)))
def commands(p):
    t = say(p, b'F', 1.5, b'commands, oldest')
    return int(t.split('of which commands:')[1].split()[0])
def gap(p, limit=16):
    """wait until the runner has just looked at the disc; False = nobody is looking (CPC off, hung, or in BASIC)"""
    t, c = time.time(), commands(p); seen = last = None
    while time.time() - t < limit:
        time.sleep(0.15); n = commands(p)
        if n != c: c, last = n, time.time()
        elif last and time.time() - last > 0.8: return True
    return False
def main():
    a = sys.argv[1:]; p = card()
    if a[0] == 'slots': print(say(p, b'n', 2, b'numbers asked for'))
    elif a[0] == 'number': print(say(p, b'N' + bytes([int(a[1]), int(a[2])]), 1.5).strip())
    elif a[0] == 'rom':
        d = open(a[3], 'rb').read(); assert len(d) == 16384
        if not quiet(p): sys.exit('the card is speaking, try again')
        p.reset_input_buffer(); p.write(b'ROM' + bytes([int(a[1]), int(a[2])])); time.sleep(0.3)
        for i in range(0, len(d), 256): p.write(d[i:i + 256]); p.flush(); time.sleep(0.012)
        t, out = time.time(), b''
        while time.time() - t < 15 and not any(k in out for k in (b'stored', b'timed out', b'spell it')): out += p.read(4096)
        print(out.decode('latin1').strip())
    elif a[0] == 'state': print(L.result(drive(p))[:2])
    elif a[0] == 'run':
        n = 1 + max([int(os.path.basename(f)[:4]) for f in glob.glob(LOG + '/[0-9][0-9][0-9][0-9]-*')] or [0])
        code = open(a[1], 'rb').read(); job = n % 255 + 1; name = os.path.splitext(os.path.basename(a[1]))[0]
        print('runner:', 'alive' if gap(p) else 'not polling -- needs a power cycle'); t0 = time.time()
        print(f'job {n} ({name}):', str(D.upload_drive(p, bytes(L.make(job, code)))).strip().splitlines()[-1], f'({time.time() - t0:.1f} s)')
        base = f'{LOG}/{n:04d}-{name}'; open(base + '.job', 'wb').write(code)
        end = time.time() + float(a[2] if len(a) > 2 else 30)
        while True:
            time.sleep(1.5); j, st, res = L.result(drive(p))
            if st not in ('new', 'started') or time.time() > end: break
        print('state:', st, '-', len(res), 'bytes')
        open(base + '.txt', 'w').write(f'{time.strftime("%Y-%m-%d %H:%M:%S")} job {n} {name} state {st}\n{res.hex(" ", 1)}\n')
        if res: open(base + '.res', 'wb').write(res)
        print(base)
if __name__ == '__main__': main()
