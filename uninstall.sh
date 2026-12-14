#!/bin/zsh
# Vic Torr Bitwig Video — uninstaller
PLIST="$HOME/Library/LaunchAgents/com.victorr.bitwigvideo.watch.plist"
launchctl unload "$PLIST" 2>/dev/null
rm -f "$PLIST"
rm -rf "$HOME/Library/Application Support/VicTorrBitwigVideo"
echo "Removed."
