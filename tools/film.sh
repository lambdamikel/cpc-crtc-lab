#!/bin/bash
# film.sh JOB SECONDS -- (env EXP GAIN BRI: camera; SND=1: also record the webcam's microphone) run build/job_JOB.bin on the real CPC and film the monitor; log/NNNN-job_JOB.mkv
H=$(dirname "$(realpath "$0")"); cd "$H/.."
python3 tools/cam.py auto_exposure=1 exposure_time_absolute=${EXP:-400} gain=${GAIN:-0} power_line_frequency=1 brightness=${BRI:-136} > build/cam.txt; D=$(head -1 build/cam.txt)
[ -n "$SND" ] && { A="-thread_queue_size 4096 -f alsa -channels ${SNDCH:-2} -sample_rate 48000 -i plughw:CARD=Webcam"; AC="-c:a aac -b:a 192k"; }
ffmpeg -nostdin -hide_banner -loglevel fatal -y -thread_queue_size 1024 -f v4l2 -input_format mjpeg -video_size 1920x1080 -i $D $A -t $(($2 + 25)) -c copy build/film.mkv < /dev/null &
F=$!
python3 tools/lab.py run build/job_$1.bin $(($2 + 15))
kill -INT $F; wait $F
N=$(ls log/*-job_$1.job | tail -1); O=${N%.job}.mp4
ffmpeg -nostdin -hide_banner -loglevel fatal -y -i build/film.mkv -vf "crop=960:760:560:100" -c:v libx264 -crf ${CRF:-20} -preset veryfast -pix_fmt yuv420p $AC $O && { [ -n "$SND" ] && mv build/film.mkv build/film-raw.mkv || rm build/film.mkv; }
ls -la $O; ffprobe -v error -show_entries format=duration -of csv=p=0 $O
