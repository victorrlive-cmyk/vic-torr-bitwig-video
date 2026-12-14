#!/bin/zsh
# Vic Torr Bitwig Video — installer. Copies the scripts and starts the background watcher (launchd).
set -e
SRC="${0:A:h}"
DEST="$HOME/Library/Application Support/VicTorrBitwigVideo"
PLIST="$HOME/Library/LaunchAgents/com.victorr.bitwigvideo.watch.plist"

if ! command -v ffmpeg >/dev/null && [[ ! -x /opt/homebrew/bin/ffmpeg && ! -x /usr/local/bin/ffmpeg ]]; then
  echo "ffmpeg not found. Install it first:  brew install ffmpeg"; exit 1
fi

mkdir -p "$DEST" "$HOME/Library/LaunchAgents"
cp "$SRC/vic_torr_bitwig_video.sh" "$SRC/vic_torr_bitwig_video_watch.sh" "$DEST/"
chmod +x "$DEST/"*.sh
chmod +x "$SRC/Vic Torr Bitwig Video.command" "$SRC/"*.sh 2>/dev/null || true

cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.victorr.bitwigvideo.watch</string>
  <key>ProgramArguments</key><array><string>/bin/zsh</string><string>$DEST/vic_torr_bitwig_video_watch.sh</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict></plist>
PL

launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"
echo "Done. Export any audio from Bitwig with #VID in the file name — the video appears next to it."
echo "Log: ~/Library/Logs/vic_torr_bitwig_video.log"
