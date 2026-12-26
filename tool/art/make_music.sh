#!/usr/bin/env bash
# Makes app/assets/music/title.mp3 from the original in tool/art/music.
#   Quieter than the original, so it does not startle and leaves room for the
#   other sounds. The end fades into a short silence, because the piece begins
#   softly: this way it can start over without a jolt.
set -euo pipefail
cd "$(dirname "$0")/../.."
ffmpeg -v error -y -i tool/art/music/title.flac \
  -af "volume=-6dB,afade=t=out:st=56.5:d=3.5:curve=qsin,apad=pad_dur=1.5" \
  -map_metadata -1 -c:a libmp3lame -q:a 4 app/assets/music/title.mp3
