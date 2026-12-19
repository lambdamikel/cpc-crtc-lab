#!/usr/bin/env python3
"""cmpfilm.py FILM.mp4 DEF [GAINFACTOR] -- average the frames of every setup of jobs/DEF.py and subtract the average of setup 0.
Finds the setups by the job's own timing: the runner's blue screen ends when the job starts and returns when it ends.
Writes FILM-avg.png (averages) and FILM-diff.png (grey = no change)."""
import importlib, os, subprocess as sp, sys
import numpy as np
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [H, H + '/../jobs']
film, name = sys.argv[1:3]; gain = float(sys.argv[3]) if len(sys.argv) > 3 else 6
m = importlib.import_module(name); S = list(m.setups()); W, HH = 960, 760
raw = sp.run(['ffmpeg', '-nostdin', '-loglevel', 'fatal', '-i', film, '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], stdout=sp.PIPE).stdout
F = np.frombuffer(raw, 'uint8').reshape(-1, HH, W, 3)
fps = eval(sp.run(['ffprobe', '-v', 'error', '-select_streams', 'v', '-show_entries', 'stream=avg_frame_rate', '-of', 'csv=p=0', film], capture_output=True, text=True).stdout.strip())
a = F[:, 450:600, 150:400].reshape(len(F), -1, 3).mean(1); blue = a[:, 2] - a[:, 0] > 40
idx = np.where(~blue)[0]; runs = np.split(idx, np.where(np.diff(idx) > 8)[0] + 1); r = max(runs, key=len); s, e = r[0], r[-1]
per = (e - s) / len(S); print(f'{len(F)} frames, {fps:.1f} fps, job from {s} to {e}, {per / fps:.2f} s per setup')
A = []
for n in range(len(S)):
    f = F[int(s + per * (n + 0.35)):int(s + per * (n + 0.95))].astype('float32'); lum = f[:, 60:120, 200:700].mean((1, 2, 3)); A.append(np.median(f, 0) if len(f) < 200 else f.mean(0))
    print(n, S[n][0], 'frames', len(f), 'top brightness', lum.mean().round(1), '+-', lum.std().round(1), '| mean change', (A[n] - A[0]).mean().round(2), 'max', np.percentile(A[n] - A[0], 99.8).round(1))
c = 4; rows = (len(S) + c - 1) // c; av = np.zeros((rows * HH, c * W, 3), 'uint8'); df = av.copy()
for n, x in enumerate(A):
    y, z = (n // c) * HH, (n % c) * W; av[y:y + HH, z:z + W] = x.clip(0, 255); df[y:y + HH, z:z + W] = (128 + gain * (x - A[0])).clip(0, 255)
for t, d in (('avg', av), ('diff', df)): Image.fromarray(d).resize((c * W // 2, rows * HH // 2), Image.LANCZOS).save(film[:-4] + f'-{t}.png')
np.save(H + '/../build/avg.npy', np.array(A, 'float32'))
