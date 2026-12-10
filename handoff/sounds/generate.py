#!/usr/bin/env python3
"""Genera los 12 SFX de la panadería con ElevenLabs Sound Generation.
Uso: python3 generate.py [nombre ...]   (sin args = todos)
Requiere ELEVENLABS_API_KEY en ../../.env. Salida: WAV PCM16 44.1kHz mono, pico -1 dBFS."""
import json, os, subprocess, sys, urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ENV = HERE.parents[1] / ".env"
for line in ENV.read_text().splitlines():
    if line.startswith("ELEVENLABS_API_KEY="):
        KEY = line.split("=", 1)[1].strip().strip('"\'')

BASE = ("Artisan bakery app UI sound, warm organic acoustic foley, clean studio, no noise, gentle transients. ")

S = {
 "oven_bell": ("Warm vintage mechanical kitchen oven timer double ding bell, crisp bright brass chime ring-ring separated by 0.3 seconds, cozy artisan bakery feel, pleasant harmonic decay, clean studio recording, no background noise", 1.5),
 "bakery_chime": ("Gentle cozy bakery shop entrance door chime, two warm ascending acoustic bell-marimba notes (C6 to E6), friendly and calm mobile notification alert, clean studio sound, no ambient noise", 0.9),
 "pantry_jar": ("Soft hollow ceramic or glass pantry jar gentle double tap with a light wooden spoon chime, subtle cozy kitchen reminder notification sound, warm and non-intrusive, clean dry recording", 0.8),
 "oven_start": ("Tactile mechanical oven dial click followed by a soft warm latch closing and subtle gentle ignition puff, cozy home baking start sound effect, clean close-mic foley", 0.7),
 "timer_plus": ("Single crisp mechanical kitchen timer dial ratchet click turning forward one notch, tactile brass and bakelite feel, clean short UI foley", 0.5),
 "cash_register": ("Soft warm vintage bakery counter cash drawer chime, single light pleasant coin clink blended with a tiny gentle brass bell ding, satisfying and not loud or harsh, clean studio UI sound", 0.55),
 "basket_bought": ("Quick cozy kraft paper grocery bag soft rustle paired with a gentle light wooden counter thump, warm tactile shopping confirmation UI sound, clean dry foley", 0.5),
 "batch_saved": ("Warm cheerful three-note ascending wooden marimba and soft brass glockenspiel completion chime, cozy artisan bakery achievement jingle, light and uplifting, clean studio sound", 0.85),
 "paper_stamp": ("Crisp tactile rubber stamp pressing softly onto thick kraft bakery paper, warm satisfying confirmation thump, clean close-mic foley", 0.5),
 "loss_soft_thud": ("Gentle muted two-note descending soft wooden marimba tap, empathetic subtle low confirmation tone, warm and calm, never harsh or buzzer-like, clean UI sound", 0.5),
 "dough_pop": ("Tiny soft organic airy pop like a gentle bubble or dough dimple paired with a subtle paper tick, playful light tactile UI micro-interaction sound, clean studio recording", 0.5),
 "undo_whoosh": ("Soft quick kraft paper page flip backward swoosh, light organic rewind UI sound, clean close-mic recording", 0.5),
}
# duración objetivo final (s): se recorta tras generar (API mínimo 0.5 s)
TARGET = {"oven_bell":1.5,"bakery_chime":0.9,"pantry_jar":0.8,"oven_start":0.7,"timer_plus":0.25,
          "cash_register":0.55,"basket_bought":0.45,"batch_saved":0.85,"paper_stamp":0.28,
          "loss_soft_thud":0.4,"dough_pop":0.2,"undo_whoosh":0.3}

def gen(name):
    prompt, dur = S[name]
    body = json.dumps({"text": BASE + prompt, "duration_seconds": dur, "prompt_influence": 0.6}).encode()
    req = urllib.request.Request("https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128",
        data=body, headers={"xi-api-key": KEY, "Content-Type": "application/json"})
    raw = HERE / f"_{name}.mp3"
    try:
        raw.write_bytes(urllib.request.urlopen(req, timeout=120).read())
    except urllib.error.HTTPError as e:
        sys.exit(f"{name}: {e.code} {e.read()[:400]}")
    t = TARGET[name]; fade = min(0.12, t * 0.3)
    af = ("silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.002,"
          f"atrim=0:{t},afade=t=out:st={t-fade:.3f}:d={fade:.3f},"
          "loudnorm=I=-18:TP=-1.5:LRA=7,alimiter=limit=0.89")
    out = HERE / f"{name}.wav"
    subprocess.run(["ffmpeg","-y","-loglevel","error","-i",str(raw),"-af",af,"-ac","1","-ar","44100","-c:a","pcm_s16le",str(out)],check=True)
    raw.unlink()
    print("ok", out.name)

for n in (sys.argv[1:] or S):
    gen(n)
