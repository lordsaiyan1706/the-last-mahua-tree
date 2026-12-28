"""The songs. Four recordings made with ElevenLabs (art/music, chosen by the lead) become what the game plays: loops without a seam, and
one track for each scene that plays by itself. All are quiet on purpose, with their rumble held back, so that a voice stands clear of them.
    python3 songs.py"""
import os, re, subprocess, tempfile
import numpy as np
from scipy.io import wavfile

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = f"{HERE}/../../game/assets/sound"; SR = 44100
QUIET = -20.0                            # LUFS


def ff(*a): return subprocess.run(["ffmpeg", "-hide_banner", *a], capture_output=True, text=True)


def load(name):
    """Without the silence at its ends; the lowest octaves stepped back, or phones and voices drown in them."""
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        ff("-y", "-i", f"{HERE}/../music/{name}.mp3", "-ac", "2", "-ar", str(SR), "-af", "highpass=f=42,bass=g=-5:f=130:w=0.8", w.name); x = wavfile.read(w.name)[1].astype(float) / 32768
    loud = np.where(abs(x).max(1) > 0.006)[0]; return x[loud[0]:loud[-1]]


def loop(x, seconds):
    """The end melts into the beginning."""
    n = int(seconds * SR); u = np.linspace(0, np.pi / 2, n)[:, None]
    return np.concatenate([x[-n:] * np.cos(u) + x[:n] * np.sin(u), x[n:-n]])


def lay(length, *parts):
    """parts: (song, from second, at second, seconds, gain, fade in, fade out)."""
    y = np.zeros((int(length * SR), 2))
    for x, start, at, seconds, gain, rise, fall in parts:
        s = x[int(start * SR):int((start + seconds) * SR)].copy() * gain; a, b = int(rise * SR), int(fall * SR)
        s[:a] *= np.sin(np.linspace(0, np.pi / 2, a))[:, None]; s[-b:] *= np.cos(np.linspace(0, np.pi / 2, b))[:, None]
        i = int(at * SR); s = s[:len(y) - i]; y[i:i + len(s)] += s
    return y


def save(name, y, level=QUIET):
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        def write(z): wavfile.write(w.name, SR, (np.clip(z, -1, 1) * 32767).astype(np.int16))
        y = y / abs(y).max() * .7; write(y); told = ff("-i", w.name, "-af", "ebur128", "-f", "null", "-").stderr; now = float(re.findall(r"I:\s+(-?[\d.]+) LUFS", told)[-1])
        y = y * 10 ** ((level - now) / 20); y = np.where(abs(y) > .5, np.sign(y) * (.5 + .3 * np.tanh((abs(y) - .5) / .3)), y); write(y)
        ff("-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/{name}.ogg"); print(name, "%.1f s" % (len(y) / SR), "was %.1f, now %.1f LUFS" % (now, level), "peak %.2f" % abs(y).max())


theme, dance, flood, spirits = (load(n) for n in ("theme", "dance", "flood", "spirits")); even = lambda x: x / np.sqrt((x ** 2).mean()) * .1
theme, dance, flood, spirits = map(even, (theme, dance, flood, spirits)); T, D, N = (len(x) / SR for x in (theme, dance, spirits)); print("lengths", T, D, len(flood) / SR, N)
save("theme", loop(theme, 4.0)); save("spirit", loop(spirits, 5.0)); save("dance", loop(dance, 3.0)); save("ride", loop(flood, 2.5))
# the opening: a wall is painted; the village dances through its good days; at 49 s everything stops; then one voice, and the way to her
save("prologue", lay(115.0, (spirits, 0, 0, 15, .8, 1.5, 5), (dance, 0, 10.5, 38.4, .8, 4, .7), (theme, 0, 52.0, 63, 1.0, 1.0, 4)), -21)
save("story_2", lay(63.5, (spirits, 0, 0, N, 1.0, 1.0, 6), (theme, 0, N - 6, 63.5 - N + 6, .75, 3, 4)), -22)
save("story_3", lay(69.0, (theme, 0, 0, 40, .8, 1.0, 8), (spirits, 0, 33, 36, .9, 6, 4)), -22)
save("story_4", lay(74.0, (spirits, 0, 0, 26, .8, 1.0, 8), (theme, 0, 18.5, 55.5, .9, 4, 5)), -22)
