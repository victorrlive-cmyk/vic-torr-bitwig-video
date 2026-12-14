# Vic Torr Bitwig Video — export video from Bitwig (sort of)

> *Can you export videos from Bitwig? I can.* 🎬
> My boss wanted 15 video exports. From a music DAW. Bitwig said no. So I wrote this.

Bitwig can automate anything — your filters, your modular, your blood pressure. It still can't export video.
This little macOS tool does the boring part for you:

**Name your Bitwig export with `#VID` → a video with your music appears next to it.** Go have a cuppa. ☕

## How it works

1. You score to picture in Bitwig with **VidPlay VST** (as usual).
2. You export audio (WAV / MP3 / AIFF / FLAC / M4A) with **`#VID`** anywhere in the file name, e.g. `Promo_v3 #VID.wav`.
3. The background watcher notices the new file, waits until Bitwig finishes writing it, finds the video that was open in VidPlay (it reads the path from your `.bwproject`), and builds a new clip:
   - picture copied **without re-encoding** (no quality loss);
   - your audio from frame 0; shorter audio is padded with silence, longer is cut to the video length;
   - `.mov` / `.mxf` → lossless PCM audio, anything else → `.mp4` with AAC 320k.
4. The result lands next to your audio: `<video name>__<audio name>.mp4`. Source files are never touched.

If the project has several videos, you're asked which one. No project found? It offers the last used video or a file picker.

## Install (macOS)

```bash
brew install ffmpeg
git clone https://github.com/victorrlive-cmyk/vic-torr-bitwig-video.git
cd vic-torr-bitwig-video
zsh install.sh
```

That's it — the watcher starts now and on every login. Log: `~/Library/Logs/vic_torr_bitwig_video.log`.

**Manual mode:** double-click `Vic Torr Bitwig Video.command` and pick an exported audio file (`install.sh` makes it clickable; without installing, run `chmod +x *.command *.sh` once).
**VidPlay offset:** if you use an Offset in VidPlay, run with `VIC_AUDIO_OFFSET=<seconds>` (negative allowed).
**Uninstall:** `zsh uninstall.sh`

## Requirements

- macOS 11+, Spotlight indexing on the drive where you export (default for most drives)
- `ffmpeg` (Homebrew)
- Bitwig Studio + VidPlay VST (or any project that keeps the video path inside the `.bwproject`)

## Known limits

- The video path is found by scanning the `.bwproject` file — if Bitwig changes its format, use manual mode or select the audio and video together.
- Audio always starts at video frame 0 (use `VIC_AUDIO_OFFSET` otherwise).

---

Made at 3 a.m., somewhere between despair and spite, by **Vic Torr** — composer for TV, one-man band.
🎧 Music: [vic-torr.com](https://www.vic-torr.com/) · Instagram: [@vic_torr_music](https://www.instagram.com/vic_torr_music/)

If it saved your night — tell me. If it didn't — tell me louder.

License: MIT
