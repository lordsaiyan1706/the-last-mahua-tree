"""A checkpoint wakes (0.63). The lead: "Deep wooden resonance, a distant bamboo flute and a warm sustained note. Ancient, spiritual, rooted."
One stroke on a great hollow trunk; out of it a low bowed note grows; far off a flute bends up into the same note, and all of it fades. Everything is D: no melody (four rising notes, 0.62, were a jingle),
and it fits every piece of music in the game, in major and in minor. ElevenLabs Sound Effects v3, paid plan; prompts: art/sfx/prompts.json. Tuned and balanced by measuring, not by ear.
    python3 art/studio/checkpoint_sound.py"""
from hands import *

LONG = 5.2


def semis(x, n): return slower(x, 2 ** (n / 12))
def shape(x, *points): t = np.arange(len(x)) / SR; a, b = zip(*points); return x * np.interp(t, a, b)[:, None] ** 1.5          # (second, height) ...
def hall(x, s, dark, seed=4):                               # the hollow of the trunk, and the valley: a long dark tail
    r = np.random.default_rng(seed); n = int(s * SR); h = r.normal(size=(n, 2)) * np.exp(-np.arange(n) / SR * 6.9 / s)[:, None]; h[:int(.012 * SR)] = 0; h = low(h, dark); h /= np.sqrt((h ** 2).sum(0)); y = np.stack([sg.fftconvolve(x[:, c], h[:, c]) for c in (0, 1)], 1); return y
def norm(x): return x / abs(x).max()


def build():
    y = np.zeros((int(LONG * SR), 2))
    # the trunk: its blow without the click, and the note that stays in it (D2 and D3: a telephone plays only the upper one)
    w = high(load("checkpoint_wood"), 45); i = int(abs(w).max(1).argmax()); w = norm(low(semis(ends(w[max(0, i - int(.02 * SR)):], .01, .5), 2 - .1), 700)); body = np.zeros((int(1.6 * SR), 2)); body = put(body, w, 0, .75); body = put(body, note("a", 146.8), .004, .55); body = put(body, note("b", 73.4), 0, .5)
    y = put(y, norm(body), 0, .62); y = put(y, norm(hall(body, 2.6, 900)), 0, .26)
    # the held note, G sharp in the recording: evened out, so that it swells and does not only die away
    s = semis(high(load("checkpoint_string"), 70), -5.94); e = sg.sosfiltfilt(sg.butter(1, 1.2, fs=SR, output="sos"), abs(s).mean(1)); s = norm(low(s / np.maximum(e, e.max() * .02)[:, None] ** .8, 1100))
    y = put(y, shape(s, (0, 0), (.15, .08), (1.3, 1), (2.4, .85), (4.9, 0), (9, 0)), .05, .25)
    # far away: more valley than flute
    f = semis(high(load("checkpoint_flute"), 180), .2); f = norm(low(f, 2600, 1)); f = shape(f, (0, 0), (.3, .2), (1.6, 1), (2.6, .9), (3.9, 0), (9, 0)); f = f[int(.1 * SR):int(4.2 * SR)]
    y = put(y, f, .55, .055); y = put(y, norm(hall(f, 3.0, 2200, 9)), .60, .115)
    return ends(y, .002, .9)


if __name__ == "__main__": save("checkpoint", level(build(), -23, .50))
