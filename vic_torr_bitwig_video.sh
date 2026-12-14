#!/bin/zsh
# Vic Torr Bitwig Video — audio-to-video muxer  v1.0  (by Vic Torr)
#
# Takes audio exported from Bitwig (WAV / MP3 / AIFF / FLAC / M4A) and the video that was
# open in VidPlay VST, and builds a NEW video file: the picture is copied WITHOUT re-encoding
# (no quality loss), the audio is yours (the clip's original audio is dropped).
# Source files are never modified.
#
# How the video is found (in this order):
#   1) if a video file is passed together with the audio — that one is used;
#   2) a Bitwig project (.bwproject) is searched next to the audio (its folder and up to
#      4 folders above); the path of the video opened in VidPlay is read from it;
#   3) otherwise you are offered the last used video or a file picker.
#
# Audio starts at the first frame of the video (as if your arrangement starts at 0).
# Result length = video length: shorter audio is padded with silence, longer audio is cut.
# If you use an Offset in VidPlay, set VIC_AUDIO_OFFSET (seconds, negative allowed).

setopt NULL_GLOB
SCRIPT_DIR="${0:A:h}"
STATE="$HOME/.vic_torr_bitwig_video_last"
OFFSET="${VIC_AUDIO_OFFSET:-0}"

say_dialog() { osascript -e activate -e "display dialog \"$1\" buttons {\"OK\"} default button 1 with title \"Vic Torr Bitwig Video\"" >/dev/null 2>&1; }
notify()     { osascript -e "display notification \"$1\" with title \"Vic Torr Bitwig Video\"" >/dev/null 2>&1; }
lower()      { print -r -- "${1:l}"; }

# ---------- ffmpeg ----------
FFMPEG=""
for c in /opt/homebrew/bin/ffmpeg /usr/local/bin/ffmpeg "$SCRIPT_DIR/ffmpeg"; do
  [[ -x "$c" ]] && { FFMPEG="$c"; break; }
done
if [[ -z "$FFMPEG" ]]; then
  say_dialog "ffmpeg not found. Install it with: brew install ffmpeg"
  exit 1
fi

# ---------- parse input files ----------
AUDIO=""; VIDEO=""
for f in "$@"; do
  case "$(lower "${f:e}")" in
    wav|mp3|aif|aiff|flac|m4a) AUDIO="$f" ;;
    mp4|mov|m4v|mxf|mkv|avi)   VIDEO="$f" ;;
  esac
done

if [[ -z "$AUDIO" ]]; then
  AUDIO=$(osascript -e activate -e 'POSIX path of (choose file with prompt "Choose the exported audio (WAV or MP3)" of type {"wav","mp3","aif","aiff","flac","m4a","public.audio"})' 2>/dev/null) || exit 0
fi
[[ -f "$AUDIO" ]] || { say_dialog "Audio file not found: $AUDIO"; exit 1; }

# ---------- find the video inside the Bitwig project ----------
find_video_in_project() {
  local dir="${AUDIO:h}" i proj cands c
  for i in 1 2 3 4 5; do
    proj=( "$dir"/*.bwproject(Nom) )
    if (( ${#proj} )); then
      cands=( ${(f)"$(LC_ALL=C grep -aoE '/(Volumes|Users)/[^[:cntrl:]"<>|]{1,400}\.([Mm][Pp]4|[Mm][Oo][Vv]|[Mm]4[Vv]|[Mm][Xx][Ff]|[Mm][Kk][Vv]|[Aa][Vv][Ii])' "${proj[1]}" | sort -u)"} )
      local ok=()
      for c in $cands; do [[ -f "$c" ]] && ok+=("$c"); done
      if (( ${#ok} == 1 )); then print -r -- "${ok[1]}"; return 0; fi
      if (( ${#ok} > 1 )); then
        local list="" x
        for x in $ok; do list+="\"${x//\"/\\\"}\","; done
        osascript -e activate -e "choose from list {${list%,}} with prompt \"The project has several videos. Which one?\" with title \"Vic Torr Bitwig Video\"" 2>/dev/null | grep -v '^false$'
        return 0
      fi
      return 1
    fi
    [[ "$dir" == "/" ]] && break
    dir="${dir:h}"
  done
  return 1
}

if [[ -z "$VIDEO" ]]; then VIDEO="$(find_video_in_project)"; fi

if [[ -z "$VIDEO" && -f "$STATE" ]]; then
  LAST="$(<"$STATE")"
  if [[ -f "$LAST" ]]; then
    ans=$(osascript -e activate -e "button returned of (display dialog \"Use the last video?\n\n${LAST:t}\" buttons {\"Choose another\", \"Yes\"} default button 2 with title \"Vic Torr Bitwig Video\")" 2>/dev/null)
    [[ "$ans" == "Yes" ]] && VIDEO="$LAST"
  fi
fi

if [[ -z "$VIDEO" ]]; then
  VIDEO=$(osascript -e activate -e 'POSIX path of (choose file with prompt "Choose the video that was open in VidPlay")' 2>/dev/null) || exit 0
fi
[[ -f "$VIDEO" ]] || { say_dialog "Video not found: $VIDEO"; exit 1; }
print -r -- "$VIDEO" > "$STATE"

# ---------- build ----------
ext="$(lower "${VIDEO:e}")"
case "$ext" in
  mov|mxf) OUTEXT="mov"; ACODEC=(-c:a pcm_s24le) ;;          # lossless
  *)       OUTEXT="mp4"; ACODEC=(-c:a aac -b:a 320k) ;;       # plays everywhere
esac

OUT="${AUDIO:h}/${VIDEO:t:r}__${AUDIO:t:r}.${OUTEXT}"
n=2; while [[ -e "$OUT" ]]; do OUT="${AUDIO:h}/${VIDEO:t:r}__${AUDIO:t:r}_$n.${OUTEXT}"; ((n++)); done

AIN=(-i "$AUDIO")
[[ "$OFFSET" != "0" ]] && AIN=(-itsoffset "$OFFSET" -i "$AUDIO")

LOG="${OUT:r}.log"
if "$FFMPEG" -hide_banner -y -i "$VIDEO" $AIN \
     -map 0:v:0 -map 1:a:0 -c:v copy $ACODEC -af apad -shortest \
     -movflags +faststart "$OUT" >"$LOG" 2>&1; then
  rm -f "$LOG"
  notify "Done: ${OUT:t}"
  open -R "$OUT"
else
  say_dialog "Could not build the video. Details in: ${LOG:t}"
  exit 1
fi
