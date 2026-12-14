#!/bin/zsh
# Vic Torr Bitwig Video — background watcher  v1.0  (by Vic Torr)
# Uses Spotlight to find new audio files with "#VID" in the name (WAV/MP3/AIFF/FLAC/M4A),
# waits until Bitwig has finished writing the file, then runs vic_torr_bitwig_video.sh on it.
# Started by the launchd agent com.victorr.bitwigvideo.watch (see install.sh); watches every
# drive that Spotlight indexes.

SCRIPT_DIR="${0:A:h}"
DONE="$HOME/.vic_torr_bitwig_video_done"
LOG="$HOME/Library/Logs/vic_torr_bitwig_video.log"
touch "$DONE"
print -r -- "$(date '+%F %T') watcher started" >> "$LOG"

while true; do
  # files with #VID in the name, changed during the last 15 minutes
  for f in ${(f)"$(mdfind 'kMDItemFSName == "*#VID*"c && kMDItemFSContentChangeDate >= $time.now(-900)' 2>/dev/null)"}; do
    case "${f:e:l}" in wav|mp3|aif|aiff|flac|m4a) ;; *) continue ;; esac
    [[ -f "$f" ]] || continue
    key="$f|$(stat -f %m "$f" 2>/dev/null)"
    grep -qxF -- "$key" "$DONE" && continue
    # wait until the file stops growing (export finished)
    s1=-1; s2=$(stat -f %z "$f" 2>/dev/null)
    while [[ "$s1" != "$s2" ]]; do sleep 2; s1=$s2; s2=$(stat -f %z "$f" 2>/dev/null); done
    key="$f|$(stat -f %m "$f" 2>/dev/null)"
    print -r -- "$key" >> "$DONE"
    print -r -- "$(date '+%F %T') → $f" >> "$LOG"
    /bin/zsh "$SCRIPT_DIR/vic_torr_bitwig_video.sh" "$f" >> "$LOG" 2>&1
  done
  sleep 3
done
