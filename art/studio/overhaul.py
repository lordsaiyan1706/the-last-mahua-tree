"""The last sounds that our own code had made, made anew with ElevenLabs Sound Effects v3 (0.72, asked for by the lead). Same names, so that nothing in the game had to change:
each begins when the old one began and is as loud as it was; the old ones went over the top (up to +1.8 dB), these do not. Of four takes each the best was chosen by a listening model
(earshot) and by measuring: no ringing above 1 kHz, no second beat where there should be one.
Recordings: art/sfx/el_*.mp3. Prompts and ids: art/sfx/prompts.json.    python3 art/studio/overhaul.py [name ...]"""
import json, re
from sfx_forest import *
# name: how long, when it begins, how loud (LUFS over the part that sounds). Measured from the sounds they replace
SHAPE = json.load(open(f"{HERE}/../sfx/overhaul.json"))


def loud(x):                                              # K weighting, over what is not silence: works for a step as well as for a storm
    y = sg.sosfilt(sg.butter(2, 60, "high", fs=SR, output="sos"), x, 0); y = y + .58 * sg.sosfilt(sg.butter(1, 1700, "high", fs=SR, output="sos"), x, 0); n = int(.05 * SR); p = np.array([(y[i:i + n] ** 2).mean() for i in range(0, max(1, len(y) - n), n // 2)]) + 1e-12
    return -0.7 + 10 * np.log10(p[p > p.max() * .01].mean() * 2)


def onset(x, at=.22): e = sg.sosfiltfilt(sg.butter(2, 60, fs=SR, output="sos"), abs(x).mean(1)); return int(np.argmax(e > at * e.max()))
def warm(x, d): y = x / abs(x).max() * d; y = np.tanh(y + .25 * y * y); return high(y / abs(y).max(), 40)          # a phone cannot play 90 Hz: it hears the overtones instead
def quiet_end(x): e = abs(x).max(1); k = np.where(e > .004 * e.max())[0]; return x[:k[-1] + int(.04 * SR)] if len(k) else x
def to(x, n, peak=.68): x = x * 10 ** ((SHAPE[n][2] - loud(x)) / 20); return limit(x, peak)


SLOW = ("bloom", "wake", "lamp", "memory", "sing", "grow", "free", "flood", "thunder", "stone_wakes", "tree_remembers", "roar", "held", "caught")          # these swell: they begin where they can first be heard


def one(n, src=None, treat=lambda q: q, longer=1.35, wide=False):
    s, at, _ = SHAPE[n]; x = high(load(f"el_{src or n}"), 45); i = onset(x, .04 if n in SLOW else .22); at = min(at, .1) if n in SLOW else at
    if n == "fall": i = int(abs(high(x, 200)).max(1).argmax()); at = 1.4                                    # it hits the ground when the picture does
    a = max(0, i - int(at * SR)); x = x[a:a + int(max(s * longer, s + .08) * SR)]; pad = int(at * SR) - (i - a)
    if pad > 0: x = np.concatenate([np.zeros((pad, 2), np.float32), x])
    x = treat(quiet_end(x)); x = x if wide else mono(x); d = len(x) / SR; save(n, to(ends(x, .004, min(d * .35, 1.4)), n))


def several(n, count, before, after, treat=lambda q: q):
    x = high(load(f"el_{n}"), 60); e = sg.sosfiltfilt(sg.butter(2, 18, fs=SR, output="sos"), abs(x).mean(1)); p, _ = sg.find_peaks(e, height=e.max() * .14, distance=int(.3 * SR)); mid = np.median(e[p]); p = [i for i in p if i > before * SR and i < len(x) - after * SR]
    p = sorted(sorted(p, key=lambda i: abs(np.log(e[i] / mid)))[:count]); assert len(p) == count, (n, len(p))
    for k, i in enumerate(p): save(f"{n}_{k}", to(treat(mono(ends(x[i - int(before * SR):i + int(after * SR)], .004, .06))), f"{n}_{k}"))


def bed(n, lo=45, hz=None, over=2.0):
    x = high(load(f"el_{n}"), lo); x = sg.sosfilt(sg.butter(1, hz, "low", fs=SR, output="sos"), x, 0) if hz else x
    e = sg.sosfiltfilt(sg.butter(1, .4, fs=SR, output="sos"), abs(x).mean(1)).clip(1e-6); x = x * ((np.median(e) / e) ** .45)[:, None]          # what repeats must not be recognised by a swell
    save(n, to(loop(x, min(over, len(x) / SR * .22)), n, .6))


soft = lambda hz: (lambda x: sg.sosfilt(sg.butter(1, hz, "low", fs=SR, output="sos"), x, 0))
WORK = {
    "step": lambda: several("step", 5, .03, .20, lambda s: bright(s, 500, 1.6)), "rustle": lambda: several("rustle", 3, .12, .22),
    **{n: (lambda n=n: one(n)) for n in ("land", "openair", "swing", "knock", "hurt", "splash", "surface", "stroke", "bubble", "creak", "wings", "twang", "tap")},
    "hop": lambda: one("hop", treat=soft(3000)), "rush": lambda: one("rush", treat=soft(3500)), "hit": lambda: one("hit", treat=lambda x: bright(x, 400, 1.8)), "boing": lambda: one("boing", treat=lambda x: bright(warm(x, 1.4), 250, 1.6)),
    "crack": lambda: one("crack", treat=soft(6000)), "hooves": lambda: one("hooves", wide=True), "caught": lambda: one("caught", treat=soft(5000)),
    **{n: (lambda n=n: one(n, wide=True)) for n in ("bloom", "memory", "sing", "grow", "free", "fall", "flood", "thunder")},
    "wake": lambda: one("wake", treat=soft(3800), wide=True), "lamp": lambda: one("lamp", wide=True),
    "stone_wakes": lambda: one("stone_wakes", treat=lambda x: warm(x, 1.5), wide=True), "tree_remembers": lambda: one("tree_remembers", treat=lambda x: bright(x, 250, 1.8), wide=True),
    "roar": lambda: one("roar", treat=lambda x: warm(x, 1.5), wide=True), "held": lambda: one("held", treat=soft(3500), wide=True),
    "far": lambda: [one(f"far_{k}", s, soft(3200), 1.0, True) for k, s in enumerate(("far_a_0", "far_a_1", "far_b_0", "far_b_1", "far_b_2"))],
    "ting": lambda: [one(f"ting_{k}", f"ting_{'ab'[k // 4]}_{k % 4}", soft(1800), 1.0, True) for k in range(8)],
    "beds": lambda: [bed("breath", 60), bed("cloth", 90), bed("rolling", 60), bed("gallop", 60), bed("river", 70), bed("rapids", 60), bed("falls", 60), bed("under", 60), bed("storm", 60), bed("forest", 90), bed("lonely", 90, 4000), bed("deep", 50), bed("leaves", 200, 7000), bed("insects", 600, 6000), bed("mist", 60, 2500), bed("morning", 200), bed("dark", 120), bed("fade", 60, 5000)],
}

if __name__ == "__main__":
    for n in sys.argv[1:] or WORK: WORK[n]()
