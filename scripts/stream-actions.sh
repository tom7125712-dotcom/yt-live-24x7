#!/usr/bin/env bash
set -euo pipefail

: "${YOUTUBE_STREAM_KEY:?Set YOUTUBE_STREAM_KEY as a GitHub Actions secret}"

RTMP_URL="${RTMP_URL:-rtmp://a.rtmp.youtube.com/live2}"
AUDIO_FILE="${AUDIO_FILE:-assets/lucky-energy-field.mp3}"
COVER_IMAGE="${COVER_IMAGE:-assets/cover-1920x1080.jpg}"

VIDEO_WIDTH="${VIDEO_WIDTH:-1920}"
VIDEO_HEIGHT="${VIDEO_HEIGHT:-1080}"
VIDEO_FPS="${VIDEO_FPS:-30}"
VIDEO_BITRATE="${VIDEO_BITRATE:-3500k}"
VIDEO_MAXRATE="${VIDEO_MAXRATE:-3500k}"
VIDEO_BUFSIZE="${VIDEO_BUFSIZE:-7000k}"
AUDIO_BITRATE="${AUDIO_BITRATE:-160k}"
X264_PRESET="${X264_PRESET:-veryfast}"

# GitHub-hosted runners have a hard job limit. Keep this below 6 hours.
STREAM_SECONDS="${STREAM_SECONDS:-19800}"            # 5h30m
HANDOFF_SECONDS_LEFT="${HANDOFF_SECONDS_LEFT:-900}"  # Dispatch next run 15m before stopping.

if [[ ! -f "$AUDIO_FILE" ]]; then
  echo "Audio file not found: $AUDIO_FILE" >&2
  exit 1
fi

if [[ ! -f "$COVER_IMAGE" ]]; then
  echo "Cover image not found: $COVER_IMAGE" >&2
  exit 1
fi

dispatch_next_run() {
  if [[ -z "${GH_PAT:-}" ]]; then
    echo "GH_PAT is not set. Skipping automatic handoff dispatch."
    echo "The schedule trigger will still act as a fallback."
    return 0
  fi

  local repo="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is required}"
  local ref="${GITHUB_REF_NAME:-main}"
  local workflow="${RELAY_WORKFLOW_FILE:-youtube-live-relay.yml}"
  local url="https://api.github.com/repos/${repo}/actions/workflows/${workflow}/dispatches"

  echo "Dispatching next relay run on ${repo}@${ref}..."
  curl -fsSL \
    -X POST \
    -H "Accept: application/vnd.github+json" \
    -H "Authorization: Bearer ${GH_PAT}" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "$url" \
    -d "{\"ref\":\"${ref}\",\"inputs\":{\"reason\":\"handoff\"}}"

  echo "Next relay run dispatched."
}

echo "Starting relay stream for ${STREAM_SECONDS}s..."
echo "Audio: $AUDIO_FILE"
echo "Cover: $COVER_IMAGE"
echo "RTMP:  $RTMP_URL/[hidden]"

timeout --signal=TERM --kill-after=30s "${STREAM_SECONDS}s" \
  ffmpeg \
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
    "${RTMP_URL}/${YOUTUBE_STREAM_KEY}" &

FFMPEG_PID=$!

handoff_wait=$((STREAM_SECONDS - HANDOFF_SECONDS_LEFT))
if (( handoff_wait > 0 )); then
  sleep "$handoff_wait"
  dispatch_next_run || echo "Automatic handoff dispatch failed; continuing current stream."
fi

set +e
wait "$FFMPEG_PID"
status=$?
set -e

case "$status" in
  0|124|143)
    echo "Relay stream finished normally with status ${status}."
    exit 0
    ;;
  *)
    echo "FFmpeg exited unexpectedly with status ${status}." >&2
    exit "$status"
    ;;
esac
