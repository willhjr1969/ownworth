#!/bin/bash
# Checks and installs Ownworth lesson narration recorded on a Mac or iPhone.
# Usage: bash tools/check_narration.sh /path/to/folder/with/recordings
set -euo pipefail
SRC="${1:?Give the folder that holds your recordings}"
cd "$(dirname "$0")/.."
DEST="Rise/Audio"
mkdir -p "$DEST"
KEYS="foundations-1 foundations-2 foundations-3 foundations-4 foundations-5 critic-1 critic-2 critic-3 critic-4 critic-5 critic-6 critic-7 boundaries-1 boundaries-2 boundaries-3 boundaries-4 boundaries-5 comparison-1 comparison-2 comparison-3 comparison-4 comparison-5 confidence-1 confidence-2 confidence-3 confidence-4 confidence-5 perfectionism-1 perfectionism-2 perfectionism-3 perfectionism-4 perfectionism-5 perfectionism-6 imposter-1 imposter-2 imposter-3 imposter-4 imposter-5 pleasing-1 pleasing-2 pleasing-3 pleasing-4 pleasing-5 pleasing-6 body-1 body-2 body-3 body-4 body-5 setbacks-1 setbacks-2 setbacks-3 setbacks-4 setbacks-5 rest-1 rest-2 rest-3 rest-4 rest-5 love-1 love-2 love-3 love-4 love-5"
found=0; missing=()
for key in $KEYS; do
  for lang in "" "-es"; do
    name="$key$lang"
    src=""
    for ext in m4a M4A wav WAV aif aiff mp3 caf; do
      [ -f "$SRC/$name.$ext" ] && { src="$SRC/$name.$ext"; break; }
    done
    if [ -n "$src" ]; then
      # Convert to mono AAC 128 kbps .m4a, the format the app expects.
      afconvert -f m4af -d aac -b 128000 -c 1 "$src" "$DEST/$name.m4a"
      echo "✓ $name"
      found=$((found+1))
    elif [ -z "$lang" ] && [ ! -f "$DEST/$name.m4a" ]; then
      missing+=("$name")
    fi
  done
done
echo
echo "Installed $found recording(s) into $DEST."
if [ ${#missing[@]} -gt 0 ]; then
  echo "Still to record (${#missing[@]} of 64): ${missing[*]}"
else
  echo "All 64 English lessons are narrated. 🎉"
fi
