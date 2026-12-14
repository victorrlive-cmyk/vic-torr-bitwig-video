#!/bin/zsh
# Bitwig #VID — uninstaller
PLIST="$HOME/Library/LaunchAgents/com.victorr.videomux.watch.plist"
launchctl unload "$PLIST" 2>/dev/null
rm -f "$PLIST"
rm -rf "$HOME/Library/Application Support/BitwigVID"
echo "Removed."
