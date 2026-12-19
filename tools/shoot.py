#!/usr/bin/env python3
"""shoot.py JOB SECONDS -- run build/job_JOB.bin on the real CPC and photograph the monitor in short bursts (log/NNNN-job_JOB/*.jpg).
Bursts, because the webcam sometimes drops off the USB hub while streaming; it is found again and set up again each time."""
import glob, os, subprocess as sp, sys, time
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
job, secs = sys.argv[1], float(sys.argv[2]); EXP, GAIN = os.environ.get('EXP', '400'), os.environ.get('GAIN', '0')
tmp = 'build/shots'; sp.run(['rm', '-rf', tmp]); os.makedirs(tmp)
def cam():
    r = sp.run(['python3', 'tools/cam.py', 'auto_exposure=1', f'exposure_time_absolute={EXP}', f'gain={GAIN}', 'power_line_frequency=1'], capture_output=True, text=True)
    return r.stdout.split('\n')[0] if r.returncode == 0 else None
if not cam(): sys.exit('no camera -- job not started')
run = sp.Popen(['python3', 'tools/lab.py', 'run', f'build/job_{job}.bin', str(int(secs + 20))], stdout=sp.PIPE, text=True)
dev, t0, lost = cam(), time.time(), 0
while run.poll() is None:
    if not dev: time.sleep(0.5); dev = cam(); continue
    out = f'{tmp}/{time.time() - t0:06.2f}-%d.jpg'
    r = sp.run(['ffmpeg', '-nostdin', '-hide_banner', '-loglevel', 'fatal', '-f', 'v4l2', '-input_format', 'mjpeg', '-video_size', '1920x1080', '-i', dev,
                '-vf', r'select=between(n\,8\,10)', '-fps_mode', 'passthrough', '-frames:v', '3', '-q:v', '2', out], stdin=sp.DEVNULL, stderr=sp.DEVNULL, timeout=20)
    if r.returncode or not glob.glob(out.replace('%d', '*')): lost += 1; dev = None
print(run.stdout.read()); base = sorted(glob.glob(f'log/*-job_{job}.job'))[-1][:-4]
sp.run(['rm', '-rf', base]); os.rename(tmp, base); print(base, len(os.listdir(base)), 'photos, camera lost', lost, 'times')
