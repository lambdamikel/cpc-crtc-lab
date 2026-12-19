#!/usr/bin/env python3
"""cutvideo.py OUT.mp4 -- the demo video from the two master films: title, text pages, demo, with the sound of the same takes.
The webcam exposes for less than two CRT pictures, so brightness beats with a period of three camera frames. Title (a still picture): each
frame = lightest of three. Everything else: every row is scaled to its mean brightness over three frames (no blending, no blur)."""
import subprocess as sp, sys
import numpy as np
W, H, CROP = 900, 700, 'crop=900:700:539:173'; I, B = 'log/master/raw-intro2.mkv', 'log/master/raw-beam2.mkv'
SEG = [(I, 8.07, 13.67, 'max', 0.6, 0.4), (I, 14.02, 33.82, 'row', 0.3, 0.5), (B, 12.2, 59.55, 'row', 0.4, 1.2)]   # film, from, to, way, fade in, out
k = np.exp(-0.5 * (np.arange(-30, 31) / 10) ** 2); k /= k.sum()
smooth = lambda v: np.convolve(np.pad(v, 30, 'edge'), k, 'valid')
enc = sp.Popen(['ffmpeg', '-nostdin', '-loglevel', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', '30', '-i', '-', '-vf',
  'scale=1388:1080:flags=lanczos,pad=1920:1080:(ow-iw)/2:0:black,setsar=1,format=yuv420p', '-c:v', 'libx264', '-preset', 'slow', '-crf', '20', 'build/v.mp4'], stdin=sp.PIPE)
flick = []
for f, a, b, way, fi, fo in SEG:
    n = round((b - a) * 30)
    d = sp.Popen(['ffmpeg', '-nostdin', '-loglevel', 'quiet', '-ss', str(a - 0.5), '-i', f, '-an', '-vf', f'fps=30,trim=start_frame=14,{CROP}', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], stdout=sp.PIPE)
    get = lambda: np.frombuffer(d.stdout.read(W * H * 3), 'uint8').reshape(H, W, 3)
    q = [get(), get(), get()]; m = [x[:, 60:840].mean((1, 2)) for x in q]; o0 = []; o1 = []
    for i in range(n):
        if way == 'max': x = np.maximum(np.maximum(q[0], q[1]), q[2]).astype('float32')
        else:
            g = smooth((m[0] + m[1] + m[2]) / 3 + 2) / smooth(m[1] + 2); x = q[1] * np.clip(g, 0.6, 1.6)[:, None, None].astype('float32')
        o0.append(m[1][100:250].mean()); o1.append(x[100:250, 60:840].mean())
        x = x * min(1, (i + 1) / (fi * 30), (n - i) / (fo * 30)); enc.stdin.write(np.clip(x + 0.5, 0, 255).astype('uint8').tobytes())
        z = d.stdout.read(W * H * 3)
        if len(z) == W * H * 3: z = np.frombuffer(z, 'uint8').reshape(H, W, 3); q = q[1:] + [z]; m = m[1:] + [z[:, 60:840].mean((1, 2))]
    d.kill(); s = lambda v: np.abs(np.diff(v, 2) / 2).mean(); print(f'{f} {a}-{b}: {n} frames, flicker {s(np.array(o0)):.2f} -> {s(np.array(o1)):.2f}', flush=True)
enc.stdin.close(); enc.wait()
A = 'aresample=48000,aformat=channel_layouts=stereo,bass=g=7:f=300:w=0.7'
fc = ''.join(f'[{0 if f == I else 1}:a]atrim={a}:{b},asetpts=PTS-STARTPTS,{A},afade=in:d={fi/2},afade=out:st={b-a-fo-.2:.2f}:d={fo+.2:.2f}[a{i}];' for i, (f, a, b, w, fi, fo) in enumerate(SEG))
sp.run(['ffmpeg', '-nostdin', '-loglevel', 'error', '-y', '-i', I, '-i', B, '-i', 'build/v.mp4', '-filter_complex',
  fc + '[a0][a1][a2]concat=n=3:v=0:a=1,volume=1.05,alimiter=limit=0.9[s]', '-map', '2:v', '-map', '[s]', '-map_metadata', '-1', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k',
  '-movflags', '+faststart', sys.argv[1]], stderr=sp.DEVNULL)
