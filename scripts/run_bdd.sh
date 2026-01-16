#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ARTIFACTS_DIR=${ARTIFACTS_DIR:-"$ROOT_DIR/artifacts"}
QUAKEPRISM_BIN=${QUAKEPRISM_BIN:-"$ROOT_DIR/build/QuakePrism"}
USE_XVFB=${USE_XVFB:-""}

mkdir -p "$ARTIFACTS_DIR"

XVFB_PID=""
FFMPEG_PID=""

cleanup() {
  if [[ -n "$FFMPEG_PID" ]]; then
    kill "$FFMPEG_PID" 2>/dev/null || true
    wait "$FFMPEG_PID" 2>/dev/null || true
  fi
  if [[ -n "$XVFB_PID" ]]; then
    kill "$XVFB_PID" 2>/dev/null || true
    wait "$XVFB_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT

if [[ -z "${DISPLAY:-}" || -n "$USE_XVFB" ]]; then
  export DISPLAY=:99
  Xvfb "$DISPLAY" -screen 0 1280x720x24 >"$ARTIFACTS_DIR/xvfb.log" 2>&1 &
  XVFB_PID=$!
  sleep 1
fi

ffmpeg -y \
  -video_size 1280x720 \
  -framerate 30 \
  -f x11grab \
  -i "$DISPLAY" \
  "$ARTIFACTS_DIR/gui_recording.mp4" \
  >"$ARTIFACTS_DIR/ffmpeg.log" 2>&1 &
FFMPEG_PID=$!

export QUAKEPRISM_BIN
export ARTIFACTS_DIR
behave "$ROOT_DIR/tests/bdd"
