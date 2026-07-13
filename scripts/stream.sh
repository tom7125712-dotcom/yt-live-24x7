#!/usr/bin/env bash
set -euo pipefail

: "${YOUTUBE_STREAM_KEY:?Set YOUTUBE_STREAM_KEY in .env or environment}"

RTMP_URL="${RTMP_URL:-rtmp://a.rtmp.youtube.com/live2}"
AUDIO_FILE="${AUDIO_FILE:-/app/assets/lucky-energy-field.mp3}"
COVER_IMAGE="${COVER_IMAGE:-/app/assets/cover-1920x1080.jpg}"

VIDEO_WIDTH="${VIDEO_WIDTH:-1920}"
VIDEO_HEIGHT="${VIDEO_HEIGHT:-1080}"
VIDEO_FPS="${VIDEO_FPS:-30}"
VIDEO_BITRATE="${VIDEO_BITRATE:-4500k}"
VIDEO_MAXRATE="${VIDEO_MAXRATE:-4500k}"
VIDEO_BUFSIZE="${VIDEO_BUFSIZE:-9000k}"
AUDIO_BITRATE="${AUDIO_BITRATE:-192k}"
X264_PRESET="${X264_PRESET:-veryfast}"

if [[ ! -f "$AUDIO_FILE" ]]; then
  echo "Audio file not found: $AUDIO_FILE" >&2
  exit 1
fi

if [[ ! -f "$COVER_IMAGE" ]]; then
  echo "Cover image not found: $COVER_IMAGE" >&2
  exit 1
fi

echo "Starting YouTube 24/7 livestream..."
echo "Audio: $AUDIO_FILE"
echo "Cover: $COVER_IMAGE"
echo "RTMP:  $RTMP_URL/[hidden]"

exec ffmpeg \
  -hide_banner \
  -loglevel info \
  -loop 1 \
  -framerate "$VIDEO_FPS" \
  -i "$COVER_IMAGE" \
  -re \
  -stream_loop -1 \
  -i "$AUDIO_FILE" \
  -map 0:v:0 \
  -map 1:a:0 \
  -vf "scale=${VIDEO_WIDTH}:${VIDEO_HEIGHT}:force_original_aspect_ratio=decrease,pad=${VIDEO_WIDTH}:${VIDEO_HEIGHT}:(ow-iw)/2:(oh-ih)/2,format=yuv420p" \
  -c:v libx264 \
  -preset "$X264_PRESET" \
  -tune stillimage \
  -r "$VIDEO_FPS" \
  -g "$((VIDEO_FPS * 2))" \
  -b:v "$VIDEO_BITRATE" \
  -maxrate "$VIDEO_MAXRATE" \
  -bufsize "$VIDEO_BUFSIZE" \
  -c:a aac \
  -b:a "$AUDIO_BITRATE" \
  -ar 44100 \
  -ac 2 \
  -f flv \
  "${RTMP_URL}/${YOUTUBE_STREAM_KEY}"
