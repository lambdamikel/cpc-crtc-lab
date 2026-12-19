#!/usr/bin/env python3
"""sound.py FILM -- level of a film's sound per half second, clipping, and the notes heard while the demo runs"""
import sys, subprocess as sp, numpy as np
f = sys.argv[1]; sr = 48000
x = np.frombuffer(sp.run(['ffmpeg','-nostdin','-loglevel','fatal','-i',f,'-vn','-ac','1','-ar',str(sr),'-f','s16le','-'], stdout=sp.PIPE).stdout, '<i2').astype(float)
h = sr // 2; r = np.array([np.sqrt((x[i:i+h]**2).mean()) for i in range(0, len(x) - h, h)])
print('length %.1f s, peak %d, clipped samples %d' % (len(x)/sr, np.abs(x).max(), (np.abs(x) > 32700).sum())); print('rms per 0.5 s:', *r.round().astype(int))
N = 'C C# D D# E F F# G G# A A# B'.split(); nm = lambda v: (lambda k: N[k % 12] + str(2 + k // 12))(round(12*np.log2(v/65.406)))
t0 = float(sys.argv[2]) if len(sys.argv) > 2 else len(x)/sr/2
for t in np.arange(t0, t0 + 1.7, .14):
    k = x[int(t*sr):int((t+.12)*sr)]
    if len(k) < 100: break
    k = (k - k.mean())*np.hanning(len(k)); F = np.abs(np.fft.rfft(k, 1 << 17)); fr = np.fft.rfftfreq(1 << 17, 1/sr); F = np.where((fr > 100) & (fr < 1000), F, 0); o = []
    for _ in range(5): i = F.argmax(); o.append(nm(fr[i])); F[np.abs(fr - fr[i]) < 15] = 0
    print(round(t, 2), *o)
