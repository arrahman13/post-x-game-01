#!/bin/bash
# Assemble star-hopper-video.mp4 (1920x1080, 30fps, ~45s) from real slides,
# real gameplay footage and the official make.fun referral end card.
set -e
cd ~/workspace/makefun/entries/post-x-game-01/video
FPS=30
mk_seg() { # $1=png $2=seconds $3=out
  ffmpeg -y -v error -loop 1 -framerate $FPS -i "$1" -t "$2" \
    -vf "scale=1920:1080,format=yuv420p" -r $FPS -c:v libx264 -pix_fmt yuv420p "$3"
}
# 1 prompt slide 5s, 2 build slide 6s, 3 code slide 6s
mk_seg slide-prompt.png 5 seg1.mp4
mk_seg slide-build.png 6 seg2.mp4
mk_seg slide-code.png 6 seg3.mp4
# 4 real gameplay, 20s window, upscaled to 1920x1080
ffmpeg -y -v error -ss 6 -i 1d26daac8e097eed1f4bf614a05a4747.webm -t 20 \
  -vf "scale=1920:1080:flags=lanczos,format=yuv420p,fps=$FPS" -r $FPS -c:v libx264 -pix_fmt yuv420p seg4.mp4
# 5 end slide 5s
mk_seg slide-end.png 5 seg5.mp4
# 6 official end card (3s, 60fps) with bos's referral code typed into its field
#    field per press manifest 16:9: code box x432 y694 w909 h77, JetBrains Mono Bold 62px, ink #191419
ffmpeg -y -v error -i card-16x9.mp4 \
  -vf "fps=$FPS,format=yuv420p,drawtext=fontfile=JetBrainsMono-Bold.ttf:text='pb4k2c9b':fontcolor=#191419:fontsize=62:x=432:y=702" \
  -r $FPS -c:v libx264 -pix_fmt yuv420p seg6.mp4
# concat: hard cuts, all segments 1920x1080 30fps yuv420p
printf "file 'seg1.mp4'\nfile 'seg2.mp4'\nfile 'seg3.mp4'\nfile 'seg4.mp4'\nfile 'seg5.mp4'\nfile 'seg6.mp4'\n" > concat.txt
ffmpeg -y -v error -f concat -safe 0 -i concat.txt -c copy star-hopper-video.mp4
ffprobe -v error -show_entries format=duration,size -show_entries stream=width,height,r_frame_rate,codec_name -of default=noprint_wrappers=1 star-hopper-video.mp4
ls -la star-hopper-video.mp4
