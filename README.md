# Local Clipper

A Windows desktop app for turning long videos into short clips locally. It suggests moments from transcripts, lets you edit subtitles and clip boundaries, and exports with NVIDIA GPU acceleration when available.

## Features

- Local video input and supported YouTube downloads
- English and Hinglish transcription with editable subtitles
- Suggested clips with timestamps and scoring reasons
- MP4/MKV export, vertical cropping, and optional burned-in subtitles
- NVIDIA CUDA transcription and NVENC export with CPU fallback
Paste a YouTube link (or open a video file), transcribe it locally in English or Hinglish, get suggested
hook clips with timestamps and reasons, edit the subtitles, then trim, rename and export clips. Everything
runs on your PC. Video, audio and transcripts are never uploaded.

## Status: what is verified and what is not

| Area | Status |
|---|---|
| Clip scoring, SRT/VTT/ASS, settings, file naming | Tested (automated) |
| ffmpeg cutting, burned-in subtitles, vertical crop, MP4/MKV, cancel-without-corruption | Tested with real ffmpeg on generated videos (CPU encoder) |
| Download rules (errors, no cookies, preview), backend choice, GPU-to-CPU fallback, model-download guard | Tested against **stand-in** yt-dlp / faster-whisper modules, so our logic is tested, not the real libraries |
| Setup script asks before every step | Tested (dry-run and approval logic) |
| Real YouTube download | **Not yet tested** |
| Real Whisper transcription (English or Hinglish) and its accuracy | **Not yet tested** |
| RTX 5050 GPU transcription (CUDA, Blackwell) and NVENC | **Not yet tested.** `scripts/selfcheck.py` tests it on your PC |
| Desktop window (PySide6) | **Syntax-checked only. Never launched.** Expect small UI bugs on first run |
| `.bat` launchers, winget ffmpeg step | **Not tested** |

Run `scripts/selfcheck.py` after setup and treat its output as the source of truth for your machine.

## Setup (Windows 11 assumed)

1. Install Python 3.10-3.12 from python.org (tick "Add to PATH") if `py --version` fails.
2. Double-click `setup_windows.bat`, or run `python scripts/setup_env.py`.
   It prints every download with size and source, then asks `y/N` for each step. Nothing runs without a typed `y`.
   Use `--dry-run` to see the plan only.
   Rough total: 5-6 GB (packages ~1 GB, NVIDIA libraries ~1.5-2 GB, ffmpeg ~0.15 GB, model 0.5-1.6 GB).
3. Verify: `.venv\Scripts\python scripts\selfcheck.py`
4. Start: double-click `run_windows.bat` (or `.venv\Scripts\python -m clipper`).

## Using it

1. Paste a YouTube link and press **Check link**. You see title, length, quality, estimated size, license
   (if YouTube states one) and the save folder. Tick the permission box, press **Download and find clips**,
   and confirm in the dialog. Or use **Open local file** for a video you already have.
2. **Clips** tab: select a row to preview it. Edit the name, start and end (HH:MM:SS), or use
   "Set start/end here" while the video plays. Untick clips you don't want. **Export checked clips**.
3. **Subtitles** tab: edit the text (SRT), then **Save edited SRT + VTT**. Exports use your edits.
4. **Settings**: language, GPU use, model, clip length, subtitle style, MP4/MKV, quality, vertical crop.
5. **Cancel** stops the current job. Finished clips are kept; the clip being written is deleted.

Output folder layout:

```
<save folder>/<video title>/
  source/      downloaded video
  subtitles/   <title>.srt, <title>.vtt
  clips/       <title> - 01 - <clip name> - 00-01-23.mp4 (+ matching .srt)
  transcript.json
```
Existing files are never overwritten; a numbered name is used instead.

## Limits you should know about

**Hinglish transcription.** Whisper has no Hinglish mode. "Hinglish" here means Hindi language mode plus a
romanized-Hinglish prompt so output tends to be in Latin letters. Expect errors on code-mixed phrases, English
words rendered phonetically or in Devanagari, and weaker accuracy with noise, music or fast speech. A larger model
helps; the `small` CPU model is noticeably worse. This is why subtitles are editable. I have not measured accuracy.
If the Roman-script prompt gives poor results, try Devanagari or Auto in Settings.
Burned-in subtitles were verified with Latin text only. For Devanagari, set the subtitle font in Settings to one that
has Devanagari glyphs (for example "Nirmala UI" on Windows); I have not tested this rendering.

**Hook detection.** Rule-based scoring: question openings, bold or emotional words, pauses before the start,
clean sentence boundaries, speaking pace, and a penalty for starting mid-thought. It cannot judge visuals, humour,
context or what will perform. The cue word lists are English plus common romanized Hindi, not exhaustive.
Treat results as a shortlist.

**GPU.** Transcription uses NVIDIA CUDA through CTranslate2. AMD/Intel GPUs use the CPU for transcription.
The RTX 5050 is a new architecture; reports say it needs CUDA 12.8+ and CTranslate2 4.5+. If the GPU fails to
start, "Auto" falls back to the CPU and shows why; "GPU only" stops with an error instead. Export uses the NVENC
hardware encoder if it actually works, otherwise the CPU encoder. Burned-in subtitles are rendered on the CPU.

**YouTube.** The app uses no cookies, accounts, proxies or workarounds. If YouTube requires sign-in, or the video
is private, members-only, age-restricted, region-blocked or DRM-protected, the app says so and asks you to open a
file you are allowed to use. Only download content you own or have permission to reuse. Live streams are refused.
YouTube changes often, so keep yt-dlp updated: `.venv\Scripts\python -m pip install -U yt-dlp`.

## Layout

```
clipper/            app code (config, hardware, downloader, transcriber, subtitles, hooks, exporter, pipeline)
clipper/ui/         PySide6 window and background worker
scripts/            setup_env.py (guided setup), selfcheck.py (verifies your PC)
tests/              pytest suite: .venv\Scripts\python -m pytest
```

