"""The storyteller. Cuts the recordings (art/voice, made with ElevenLabs, voice "Moksh - Storyteller") into their lines and makes every word clear:
no rumble, the consonants forward, soft and loud syllables close together, and only a breath of room.    python3 voice.py"""
import os, re, subprocess, tempfile
import numpy as np
from scipy.io import wavfile

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = f"{HERE}/../../game/assets/sound"; SR = 44100
SLOWER = 0.95                            # slower, but no lower
LOUD = -14.5                             # LUFS; the music under it is at -21 and steps back while he speaks
# the line's name, and where it starts and ends in the recording, in seconds
CUTS = {
    "opening": [("0", .08, 4.20), ("10", 5.44, 7.94), ("1", 9.04, 12.34), ("2", 13.12, 17.12), ("3", 18.12, 21.46), ("11", 22.48, 28.03), ("4", 28.88, 31.30), ("5", 32.16, 33.86), ("6", 34.64, 37.54), ("7", 38.40, 40.34), ("8", 41.28, 42.74), ("9", 43.60, 46.16)],
    "chapter2": [("2_0", .08, 3.12), ("2_1", 4.24, 7.88), ("2_2", 8.88, 10.96), ("2_3", 11.84, 15.75), ("2_4", 16.24, 21.59), ("2_5", 22.40, 25.72), ("2_6", 26.13, 28.08)],
    "chapter3": [("3_0", .08, 4.52), ("3_1", 6.08, 12.0), ("3_2", 12.88, 14.56), ("3_3", 15.32, 22.40), ("3_4", 22.96, 28.16), ("3_5", 28.48, 33.04), ("3_6", 33.20, 36.0)],
    "chapter4": [("4_0", .16, 4.64), ("4_1", 5.92, 10.52), ("4_2", 12.20, 13.81), ("4_3", 15.12, 17.14), ("4_4", 18.56, 19.78), ("4_5", 21.20, 26.29), ("4_6", 27.44, 29.16), ("4_7", 30.24, 34.08)],
}
CLEAR = "highpass=f=95:p=2,bass=g=-4:f=190:w=0.7,equalizer=f=320:t=q:w=1:g=-2,equalizer=f=2600:t=q:w=0.9:g=4,equalizer=f=4600:t=q:w=1.2:g=2,acompressor=threshold=-24dB:ratio=3:attack=6:release=140:makeup=2"


def ff(*a):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-y", *a], capture_output=True, text=True); assert r.returncode == 0, r.stderr[-400:]; return r.stderr


def room(seconds=.7):
    r = np.random.default_rng(7); t = np.arange(int(SR * seconds)) / SR; return [(lambda n: n / np.sqrt((n ** 2).sum()))(r.standard_normal(len(t)) * np.exp(-t * 9) * np.clip((t - .012) / .02, 0, 1)) for _ in (0, 1)]


for name, lines in CUTS.items():
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        ff("-i", f"{HERE}/../voice/{name}.mp3", "-ac", "1", "-ar", str(SR), "-af", f"rubberband=tempo={SLOWER}:pitchq=quality,{CLEAR}", w.name); x = wavfile.read(w.name)[1].astype(float) / 32768
    sides = room()
    for i, (key, a, b) in enumerate(lines):
        end = min(b + .28, lines[i + 1][1] - .05) if i + 1 < len(lines) else b + .5
        s = x[int(max(0, a - .06) / SLOWER * SR):int(end / SLOWER * SR)].copy(); f = int(.02 * SR); s[:f] *= np.linspace(0, 1, f); s[-3 * f:] *= np.linspace(1, 0, 3 * f)
        dry = np.concatenate([s, np.zeros(int(.7 * SR))]); y = np.stack([dry + .11 * np.convolve(s, q)[:len(dry)] if len(s) < 100 else dry + .11 * np.fft.irfft(np.fft.rfft(s, 2 ** 20) * np.fft.rfft(q, 2 ** 20))[:len(dry)] for q in sides], 1)
        with tempfile.NamedTemporaryFile(suffix=".wav") as w:
            wavfile.write(w.name, SR, (y / abs(y).max() * .8 * 32767).astype(np.int16)); now = float(re.findall(r"I:\s+(-?[\d.]+) LUFS", ff("-i", w.name, "-af", "apad=pad_dur=1,ebur128", "-f", "null", "-"))[-1])
            ff("-i", w.name, "-af", f"volume={LOUD - now:.2f}dB,alimiter=limit=0.84:level=false", "-ar", str(SR), "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/voice_{key}.ogg")
        print("voice_%-4s %.2f s, was %.1f LUFS" % (key, len(s) / SR, now))
