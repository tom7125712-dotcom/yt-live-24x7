#!/usr/bin/env bash
set -euo pipefail

AUDIO_FILE="${AUDIO_FILE:-assets/lucky-energy-field.mp3}"
COVER_IMAGE="${COVER_IMAGE:-assets/cover-1920x1080.jpg}"

command -v ffmpeg >/dev/null 2>&1 || {
  echo "ffmpeg is not installed. Use Docker, or install ffmpeg locally." >&2
  exit 1
}

[[ -f "$AUDIO_FILE" ]] || {
  echo "Missing audio file: $AUDIO_FILE" >&2
  exit 1
}

[[ -f "$COVER_IMAGE" ]] || {
  echo "Missing cover image: $COVER_IMAGE" >&2
  exit 1
}

echo "Checking media files..."
ffmpeg -hide_banner -i "$AUDIO_FILE" -i "$COVER_IMAGE" -t 3 -f null -

echo "Preflight OK."
