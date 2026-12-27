"""The trailer's music, 43.2 seconds: the title song's guitar at 100 beats a minute, a bar is 2.4 s. The forest's own sounds lie under it: wind while it is grey, birds once it wakes at bar 2.
    python3 art/studio/trailer_music.py out.wav"""
import subprocess, sys
import numpy as np
from scipy.io import wavfile
import theme
from theme import *

theme.E = .3; LEN = 43.2; BAR = 2.4
p = Page(18)
p.under("Dsus", 0, ((0, "b"), (4, 2)), .36); p.tune(0, ((A4, 6),), .46); p.under("Dm", 1, ((1, 2),), .32); p.tune(1, ((F4, 0), (E4, 3, 0, -.1)), .48)
[p.pluck(n, 2, i * .13, .62 + .05 * (i == 5), pan=-.3 + i * .12) for i, n in enumerate((D2, A2, D3, A3, F4, A4))]; p.tune(2, ((D5, 4, -2.0),), .56)
place(p.x, mandar(1, .50, 1), 2 * BAR, 0)
for i, (c, t) in enumerate(ONE): p.under(c, 3 + i, OPEN, .44); p.tune(3 + i, t)
CH = ("Dm", "Bb", "F", "C", "Dm", "Bb", "Gm", "Am")
for i, c in enumerate(CH):
    p.under(c, 7 + i, FLOW, .46 + .02 * (i > 3)); push = 1 + .28 * (i > 3)
    for e, low, v in ((0, 1, .46), (3, 0, .20), (4, 1, .30), (6, 0, .24), (7, 0, .14)): place(p.x, mandar(low, v * push, i * 9 + e), p.at(7 + i, e), -.1)
    for e in (2, 5, 7) if i > 3 else (2, 5): place(p.x, timki(.13 * push, i * 5 + e), p.at(7 + i, e), .35)
    if i < 4: p.tune(7 + i, (((A4, 0), (C5, 3, -2.0)), ((D5, 0, -2.0), (C5, 4)), ((A4, 0), (G4, 3), (A4, 4)), ((G4, 0), (E4, 4)))[i], .66)
for bar, ph in ((11, ((A5, 0, 3.4), (G5, 3.6, .8), (F5, 4.6, 3.0))), (12, ((F5, 0, 1.4), (G5, 1.5, .8), (D5, 2.5, 5.0))), (13, ((F5 - 3, 0, 1.6), (F5, 1.8, .9), (G5, 2.9, 4.6))), (14, ((A5, 0, 2.4), (G5, 2.6, .8), (E5, 3.6, 4.2)))): place(p.x, flute([(n, a * .3, s * .3) for n, a, s in ph], .62, bar), bar * BAR, .2)
[p.pluck(n, 15, i * .16, .60, pan=-.3 + i * .12) for i, n in enumerate((D2, A2, D3, A3, F4, A4))]; place(p.x, mandar(1, .5, 3), 15 * BAR, 0)
p.tune(15, ((D5, 4, -2.0, -.08),), .6); p.tune(16, ((A4, 0, 0, -.1), (F4, 3, 0, -.15), (D4, 5, 0, -.15)), .58)
x = room(p.x, 2.2, .20, 3)[:int(LEN * SR)]; x = np.tanh(x / np.sqrt((x ** 2).mean()) * .16); x = x / np.abs(x).max() * .80
def bed(name, a, b, fi, fo, k):
    """A sound of the game's forest, from a to b seconds."""
    r = subprocess.run(["ffmpeg", "-v", "error", "-stream_loop", "3", "-i", f"{OUT}/{name}.ogg", "-t", str(b - a), "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout; y = np.frombuffer(r, np.float32).reshape(-1, 2).astype(float); t = np.arange(len(y)) / SR
    y = y * (np.clip(t / fi, 0, 1) * np.clip((b - a - t) / fo, 0, 1) * k)[:, None]; i = int(a * SR); e = min(len(x), i + len(y)); x[i:e] += y[:e - i]
bed("lonely", 0, 6, .8, 1.6, .75); bed("sing", 4.55, 12.5, .05, 1, .55); bed("morning", 5.2, 12.4, 1.2, .8, .85); bed("leaves", 5, 12.4, 1, .8, .35)
bed("under", 12, 16.9, .15, .3, .8); bed("fade", 16.8, 21.7, .2, .3, .55); bed("falls", 21.6, 26.5, .3, .3, .35); bed("storm", 26.4, 31.3, .15, .3, .5); bed("morning", 31.2, 43.2, .5, 2.5, .8); bed("insects", 31.2, 43.2, 1, 2.5, .25)
x *= np.clip((LEN - np.arange(len(x)) / SR) / 2.2, 0, 1)[:, None]; x = x / max(1, np.abs(x).max() / .92)
wavfile.write(sys.argv[1], SR, (x * 32767).astype(np.int16)); print("music", len(x) / SR, "peak %.2f rms %.3f" % (np.abs(x).max(), np.sqrt((x ** 2).mean())))
