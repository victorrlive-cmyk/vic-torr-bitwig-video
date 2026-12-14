#!/bin/zsh
# Double-click: pick an exported audio file -> the video is found (or asked for) -> new clip next to the audio
exec /bin/zsh "${0:A:h}/vic_torr_bitwig_video.sh" "$@"
