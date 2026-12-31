"""A checkpoint wakes (0.63, shortened in 0.64). The lead: "Deep wooden resonance, a distant bamboo flute and a warm sustained note. Ancient, spiritual, rooted."
One stroke on a great hollow trunk, and one breath of a flute far off on the same note. Everything is D: no melody (four rising notes, 0.62, were a jingle),
and it fits every piece of music in the game, in major and in minor. ElevenLabs Sound Effects v3, paid plan; prompts: art/sfx/prompts.json. Tuned and balanced by measuring, not by ear.
    python3 art/studio/checkpoint_sound.py"""
from hands import *

LONG = 1.3


def semis(x, n): return slower(x, 2 ** (n / 12))
def shape(x, *points): t = np.arange(len(x)) / SR; a, b = zip(*points); return x * np.interp(t, a, b)[:, None] ** 1.5          # (second, height) ...
def hall(x, s, dark, seed=4):                               # the hollow of the trunk, and the valley: a long dark tail
    r = np.random.default_rng(seed); n = int(s * SR); h = r.normal(size=(n, 2)) * np.exp(-np.arange(n) / SR * 6.9 / s)[:, None]; h[:int(.012 * SR)] = 0; h = low(h, dark); h /= np.sqrt((h ** 2).sum(0)); y = np.stack([sg.fftconvolve(x[:, c], h[:, c]) for c in (0, 1)], 1); return y
def norm(x): return x / abs(x).max()


def build():
    """A glimpse (0.64): 1.3 seconds. The lead: "just a glimpse ... crop it to the most distinctive part, very very short, could be far away"."""
    y = np.zeros((int(LONG * SR), 2))
    # the trunk: its blow without the click, and the note that stays in it (D2 and D3: a telephone plays only the upper one). As much hall as wood: it is some way off
    w = high(load("checkpoint_wood"), 45); i = int(abs(w).max(1).argmax()); w = norm(low(semis(ends(w[max(0, i - int(.02 * SR)):], .01, .5), 2 - .1), 600)); body = np.zeros((int(.9 * SR), 2)); body = put(body, w, 0, .60); body = put(body, note("a", 146.8), .004, .60); body = put(body, note("b", 73.4), 0, .45); body = ends(body, .004, .4)
    y = put(y, norm(body), 0, .46); y = put(y, norm(hall(body, 1.3, 900)), 0, .34)
    # one breath of the flute, from the middle of its note
    f = semis(high(load("checkpoint_flute"), 180), .2)[int(2.0 * SR):int(3.1 * SR)]; f = shape(norm(low(f, 2600, 1)), (0, 0), (.32, 1), (.55, .8), (1.05, 0))
    y = put(y, f, .10, .07); y = put(y, norm(hall(f, 1.2, 2200, 9)), .12, .15)
    return ends(y, .002, .55)


if __name__ == "__main__": save("checkpoint", level(build(), -23, .46))
