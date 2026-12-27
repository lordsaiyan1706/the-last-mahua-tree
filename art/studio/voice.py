"""The storyteller. Cuts a recording (art/voice, made with ElevenLabs) into its lines, slows and lowers it a little, and sets it
in a dark, quiet space. python3 voice.py [vedant|harish|chapter3]"""
import os, subprocess, sys, tempfile
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, fftconvolve, sosfilt

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = f"{HERE}/../../game/assets/sound"
SR = 44100
# where each line starts and ends in the recording, in seconds
CUTS = {
    "vedant": [(0, 5.4), (6.6, 10.75), (11.6, 16.25), (17.05, 21.2), (22.05, 24.95), (25.75, 27.65), (28.45, 31.75), (32.6, 35.25), (36.05, 38.25), (38.95, 42.1)],
    "harish": [(0, 5.4), (6.4, 10.75), (11.5, 16.25), (17.15, 21.15), (22.1, 25.1), (25.85, 27.65), (28.4, 31.75), (32.4, 35.15), (35.85, 38.05), (38.7, 41.8)],
}
CUTS["chapter3"] = [(0.1, 6.3), (7.08, 13.9), (14.7, 16.1), (16.9, 24.95), (25.2, 31.3), (31.5, 36.5), (36.62, 39.6)]
NAMES = {"chapter3": "voice_3_"}         # what the pieces are called; the opening's are voice_0 to voice_9
SLOWER, LOWER = 0.94, 2 ** (-1.0 / 12)
LOUD = 0.115                             # of the spoken parts


def room(seconds=2.6):
    """A wide dark echo with no hard walls: noise that dies away, its highs first."""
    r = np.random.default_rng(7)
    n = int(SR * seconds); t = np.arange(n) / SR
    out = []
    for _ in range(2):
        x = r.standard_normal(n)
        low = sosfilt(butter(2, 900, "low", fs=SR, output="sos"), x) * np.exp(-t * 2.4)
        high = sosfilt(butter(2, [900, 3200], "band", fs=SR, output="sos"), x) * np.exp(-t * 5.5) * 0.45
        y = (low + high) * np.clip((t - 0.028) / 0.05, 0, 1)
        out.append(y / np.sqrt((y ** 2).sum()))
    return out


def spoken(x):
    e = np.array([np.sqrt((x[i:i + 882] ** 2).mean()) for i in range(0, len(x) - 882, 882)])
    return np.sqrt((e[e > e.max() * 0.12] ** 2).mean())


def main(who):
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{HERE}/../voice/{who}.mp3", "-ac", "1", "-ar", str(SR), "-af", f"rubberband=tempo={SLOWER}:pitch={LOWER}:formant=shifted:pitchq=quality", w.name], check=True)
        x = wavfile.read(w.name)[1].astype(float) / 32768
    x = sosfilt(butter(2, 55, "high", fs=SR, output="sos"), x)
    x = x + 0.35 * sosfilt(butter(1, 190, "low", fs=SR, output="sos"), x)          # chest
    x = x - 0.30 * sosfilt(butter(2, 5200, "high", fs=SR, output="sos"), x)        # no hiss on the s
    space = room()
    for i, (a, b) in enumerate(CUTS[who]):
        s = x[int(a / SLOWER * SR):int(b / SLOWER * SR)].copy()
        f = int(0.03 * SR); s[:f] *= np.linspace(0, 1, f); s[-f:] *= np.linspace(1, 0, f)
        s *= LOUD / spoken(s)
        dry = np.concatenate([s, np.zeros(int(2.4 * SR))])
        y = np.stack([dry + 0.30 * fftconvolve(s, side)[:len(dry)] for side in space], 1)
        g = int(0.6 * SR); y[-g:] *= np.linspace(1, 0, g)[:, None]
        y = np.where(abs(y) > 0.6, np.sign(y) * (0.6 + 0.35 * np.tanh((abs(y) - 0.6) / 0.35)), y)      # the loudest syllables, rounded
        with tempfile.NamedTemporaryFile(suffix=".wav") as w:
            wavfile.write(w.name, SR, (y * 32767).astype(np.int16))
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/{NAMES.get(who, 'voice_')}{i}.ogg"], check=True)
        print(i, "spoken %.2f s" % (len(s) / SR), "peak %.2f" % abs(y).max())


main(sys.argv[1] if len(sys.argv) > 1 else "vedant")
