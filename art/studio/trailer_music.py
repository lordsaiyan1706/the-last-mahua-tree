"""The trailer's music, 43.2 seconds: the title song, a bar of six pulses is 2.4 s. The forest's own sounds lie under it: wind while it is grey, birds once it wakes at bar 2.
    python3 art/studio/trailer_music.py out.wav"""
import subprocess, sys
import numpy as np
from scipy.io import wavfile
import theme
from theme import *

theme.E = .4; LEN = 43.2; BAR = 2.4
p = Page(18)
p.note(D2, 0, 1, .38, 5); p.note(A3, 0, 4, .34, 2.4); p.note(D2, 1, 0, .36, 5); p.note(C4, 1, 3, .32, 1.0); p.note(A3, 1, 4, .30, 1.6, 3.0)
p.brush("Dm", 2, 0, .62); p.note(A4, 2, 2, .60, 2.0, -2.0); place(p.far, mandar(1, .5, 1), 2 * BAR + .05, 0)
def verse(at, how, vel=.68):
    for i, (line, ch) in enumerate(LINE): [p.under(c, at + i * 2 + j, how, .46) for j, c in enumerate(ch)]; p.tune(at + i * 2, line, vel)
verse(3, "slow"); verse(9, "flow", .74)
for i, (line, _) in enumerate(LINE):
    p.hum(3 + i * 2, line, True, .55 if i else .35, 0, 61 + i, -.4, 3) if i else None
    p.hum(9 + i * 2, line, True, 1.0, 0, 71 + i, -.4); p.hum(9 + i * 2, line, False, 1.0, -12, 81 + i, .4)
for bar in range(7, 15):
    k = 1.0 if bar < 11 else 1.45
    for q, low, v in ((0, 1, .50), (2, 0, .20), (3, 1, .32), (4, 0, .24), (5, 0, .14)) if bar % 2 == 0 else ((0, 1, .48), (2, 1, .28), (4, 1, .34), (3, 0, .16), (5, 0, .18)): place(p.far, mandar(low, v * k, bar * 9 + q), p.at(bar, q), .1)
    for q in (0, 3): place(p.far, jingle(.2 * k, bar * 5 + q), p.at(bar, q) + .02, -.3)
p.brush("Dm", 15, 0, .58); p.tune(15, ((D4, 2, 0), (F4, 3, 0)), .52); p.tune(16, B_, .56, thin=True)
near = room(p.x, 1.8, .16, 3); far = room(p.far, 3.0, .55, 5); n = int(LEN * SR); near, far = near[:n], far[:n]; k = np.sqrt((near[int(10 * BAR * SR):int(14 * BAR * SR)] ** 2).mean()) / np.sqrt((far[int(10 * BAR * SR):int(14 * BAR * SR)] ** 2).mean()); x = near + far * k * .95
x = np.tanh(x / np.sqrt((x ** 2).mean()) * .16); x = x / np.abs(x).max() * .80
def bed(name, a, b, fi, fo, k):
    """A sound of the game's forest, from a to b seconds."""
    r = subprocess.run(["ffmpeg", "-v", "error", "-stream_loop", "3", "-i", f"{OUT}/{name}.ogg", "-t", str(b - a), "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout; y = np.frombuffer(r, np.float32).reshape(-1, 2).astype(float); t = np.arange(len(y)) / SR
    y = y * (np.clip(t / fi, 0, 1) * np.clip((b - a - t) / fo, 0, 1) * k)[:, None]; i = int(a * SR); e = min(len(x), i + len(y)); x[i:e] += y[:e - i]
bed("lonely", 0, 6, .8, 1.6, .75); bed("sing", 4.55, 12.5, .05, 1, .55); bed("morning", 5.2, 12.4, 1.2, .8, .85); bed("leaves", 5, 12.4, 1, .8, .35)
bed("under", 12, 16.9, .15, .3, .8); bed("fade", 16.8, 21.7, .2, .3, .55); bed("falls", 21.6, 26.5, .3, .3, .30); bed("storm", 26.4, 28.9, .15, .3, .5); bed("morning", 33.5, 43.2, .5, 2.5, .8); bed("insects", 28.8, 43.2, .5, 2.5, .30)
x *= np.clip((LEN - np.arange(len(x)) / SR) / 2.2, 0, 1)[:, None]; x = x / max(1, np.abs(x).max() / .92)
wavfile.write(sys.argv[1], SR, (x * 32767).astype(np.int16)); print("music", len(x) / SR, "peak %.2f rms %.3f" % (np.abs(x).max(), np.sqrt((x ** 2).mean())))
