#!/usr/bin/env python3
"""Normaliza pico a -1 dBFS in-place (WAV PCM16 mono 44.1k)."""
import re, subprocess, os
from pathlib import Path
for f in sorted(Path(__file__).parent.glob("*.wav")):
    r = subprocess.run(["ffmpeg","-i",str(f),"-af","volumedetect","-f","null","-"],capture_output=True,text=True).stderr
    m = float(re.search(r"max_volume: (-?[\d.]+) dB", r).group(1))
    g = -1.0 - m
    t = f.with_name("_t.wav")
    subprocess.run(["ffmpeg","-y","-loglevel","error","-i",str(f),"-af",f"volume={g:.2f}dB","-ac","1","-ar","44100","-c:a","pcm_s16le",str(t)],check=True)
    os.replace(t, f); print(f.name, f"{g:+.2f} dB")
