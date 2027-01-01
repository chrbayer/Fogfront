#!/usr/bin/env bash
# Makes the files in app/assets/music from the original in tool/art/music,
# a loop whose end leads straight into its beginning.
#   Only quieter, so it does not startle and leaves room for the other sounds.
#   The length must stay exactly the same.
#   Ogg loops without a gap. MP3 is only for Windows and old versions of
#   Safari, which cannot play Ogg.
set -euo pipefail
cd "$(dirname "$0")/../.."
make() {
  ffmpeg -v error -y -i tool/art/music/title.flac -af volume=-6dB \
    -map_metadata -1 -fflags +bitexact -flags:a +bitexact "$@"
}
make -c:a libvorbis -q:a 4 app/assets/music/ogg/title.ogg
make -c:a libmp3lame -q:a 4 app/assets/music/mp3/title.mp3
