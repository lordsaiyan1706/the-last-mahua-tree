"""The reusable forest library: footsteps, landings, animals, water, wood, air. Made with ElevenLabs Sound Effects v3 on the paid plan.
Chosen by measurement and by looking at spectrograms, not by ear. Takes that fell into the rhythm of the brush (two quick, one after a breath) were left out.
Recordings: art/sfx. What was asked for: art/sfx/prompts.json.    python3 art/studio/sfx_forest.py [name ...]"""
import sys
from sfx import *


def mono(x): return np.repeat(x.mean(1, keepdims=True), 2, 1)              # what has a place in the world has no width of its own


def high(x, hz): return sg.sosfilt(sg.butter(2, hz, "high", fs=SR, output="sos"), x, 0)


def bright(x, hz, gain):                                                    # a phone cannot play a thud of 150 Hz: lift what lies above
    return x + sg.sosfilt(sg.butter(1, hz, "high", fs=SR, output="sos"), x, 0) * (gain - 1)


def slower(x, by): n = int(len(x) / by); i = np.linspace(0, len(x) - 1, n); return np.stack([np.interp(i, np.arange(len(x)), x[:, c]) for c in range(2)], 1).astype(np.float32)


def level(x, rms, peak): return limit(x * 10 ** (rms / 20) / np.sqrt((x ** 2).mean() + 1e-12), peak)


def ends(x, a=.004, b=.05): a, b = int(a * SR), int(b * SR); x = x.copy(); x[:a] *= np.linspace(0, 1, a)[:, None]; x[-b:] *= np.linspace(1, 0, b)[:, None]; return x


def many(src, name, count, before, after, apart, peak, treat=lambda q: q):
    """One recording of many: the takes nearest to the middle loudness, so that none sticks out."""
    x = high(load(src), 60); e = sg.sosfiltfilt(sg.butter(2, 18, fs=SR, output="sos"), abs(x).mean(1)); p, _ = sg.find_peaks(e, height=e.max() * .12, distance=int(apart * SR)); p = [i for i in p if i > before * SR and i < len(x) - after * SR]
    mid = np.median(e[p]); p = sorted(sorted(p, key=lambda i: abs(np.log(e[i] / mid)))[:count])
    for k, i in enumerate(p): s = treat(mono(ends(x[i - int(before * SR):i + int(after * SR)]))); save(f"{name}_{k}", s * peak / abs(s).max())
    if len(p) < count: print("   only", len(p), "of", name)


def part(src, name, a, b, rms, peak, treat=lambda q: q): x = load(src); save(name, level(treat(ends(x[int(a * SR):int(b * SR)], .01, min(.4, (b - a) * .3))), rms, peak))


ONE = lambda x: mono(high(x, 80))
WORK = {
    "moss": lambda: many("steps_moss", "moss", 6, .05, .26, .3, .34, lambda s: bright(s, 500, 3.2)),
    "leaf": lambda: many("steps_leaf", "leaf", 6, .07, .30, .32, .30),
    "stone": lambda: many("steps_stone", "stone", 6, .05, .24, .3, .32),
    "land_moss": lambda: [part(f"land_moss_{k}", f"land_moss_{k}", a, a + .75, -27, .75, lambda s: bright(ONE(s), 500, 1.7)) for k, a in enumerate((.60, .98, .46))],
    "land_wood": lambda: [part(f"land_wood_{k}", f"land_wood_{k}", a, a + .8, -28, .75, ONE) for k, a in enumerate((1.46, 1.30, .80))],
    "land_stone": lambda: [part(f"land_stone_{k}", f"land_stone_{k}", a, a + .6, -27, .75, lambda s: bright(ONE(s), 500, 1.5)) for k, a in enumerate((.41, .10, .34))],
    "drip": lambda: (many("drips", "drip", 5, .02, .8, 1., .4, lambda s: high(s, 250))),
    "flock": lambda: [part(f"flock_{k}", f"flock_{k}", a, b, -21, .7, ONE) for k, a, b in ((0, 2.6, 6.2), (1, 1.4, 4.4), (2, 1.2, 3.9))],
    "langur": lambda: [part(f"langur_{k}", f"langur_{k}", a, b, -21, .6, lambda s: mono(high(s, 160))) for k, a, b in ((0, 1.1, 5.), (1, 1.2, 4.6), (2, 3.4, 7.2))],
    "peafowl": lambda: [part(f"peafowl_{k}", f"peafowl_{k}", a, b, -21, .6, lambda s: mono(high(s, 300))) for k, a, b in ((0, .25, 3.4), (1, .4, 4.))],
    "snort": lambda: [part(f"snort_{k}", f"snort_{k}", a, b, -21, .6, ONE) for k, a, b in ((0, .3, .8), (1, .42, 1.15), (2, .45, 1.1))],
    "song": lambda: [part(s, f"song_{k}", a, b, -23, .5, lambda q: mono(high(q, 900))) for k, (s, a, b) in enumerate((("robin", 1.2, 3.6), ("barbet", .1, 2.6), ("bulbul", .1, 1.5)))],
    "scarf_open": lambda: part("scarf_open", "scarf_open", 2.2, 3.9, -19, .75, lambda s: bright(high(s, 70), 500, 1.6)),
    "roots_grow": lambda: save("roots_grow", level(high(slower(load("roots_grow"), .85), 70), -20, .7)),
    "gate_sink": lambda: save("gate_sink", level(high(slower(ends(load("gate_sink")[int(.28 * SR):], .01, .5), .62), 45), -21, .7)),
    "dust": lambda: save("dust", level(high(ends(load("dust"), .25, .6), 200), -29, .3)),
    "twig": lambda: many("twigs", "twig", 3, .02, .35, .6, .35, lambda s: high(s, 250)),
    "basket": lambda: many("basket", "basket", 5, .05, .3, .35, .22, lambda s: high(s, 250)),
    "wade": lambda: many("steps_water", "wade", 6, .05, .34, .3, .30, lambda s: high(s, 150)),
    "clack": lambda: many("clacks", "clack", 4, .02, .4, .8, .32, lambda s: high(s, 200)),
    "owl": lambda: [part(f"owl_{k}", f"owl_{k}", a, b, -23, .45, lambda s: mono(high(s, 150))) for k, a, b in ((0, .5, 3.2), (1, 1., 3.6))],
    "call": lambda: [part(f"fish_{k}", f"call_{k}", a, b, -21, .55, lambda s: high(s, 60)) for k, a, b in ((0, .6, 4.9), (1, .4, 4.9))],
    "lotus": lambda: part("lotus", "lotus", .3, 1.62, -27, .4, lambda s: mono(high(s, 150))),
    "stone_drag": lambda: part("stone_drag", "stone_drag", .5, 3.4, -20, .75, lambda s: bright(high(s, 45), 400, 1.6)),
    "far_thunder": lambda: [part(f"far_thunder_{k}", f"far_thunder_{k}", a, 7., -21, .7, lambda s: bright(s, 250, 1.5)) for k, a in ((0, .7), (1, .4))],
    "near_thunder": lambda: [part(f"near_thunder_{k}", f"near_thunder_{k}", a, 5., -20, .68, lambda s: bright(s, 250, 1.4)) for k, a in ((0, .4), (1, .5))],
    "joint": lambda: [part(src, f"joint_{k}", a, b, -21, .6, lambda s: mono(bright(high(s, 60), 300, 1.8))) for k, (src, a, b) in enumerate((("trunk_a", 2.75, 5.6), ("trunk_a", 17.1, 20.0), ("trunk_b", 2.0, 4.6), ("trunk_b", 8.8, 11.3)))],
    "heart_open": lambda: heart(),
    "remember": lambda: (part("remember", "remember_in", .7, 2.1, -25, .5), save("remember_out", level(ends(load("remember")[int(.7 * SR):int(2.1 * SR)][::-1], .02, .5), -27, .45))),
}


def heart():
    """Deep wood that gives way, and then the air it held."""
    a = slower(load("trunk_a")[int(2.75 * SR):int(7.4 * SR)], .7); b = load("heart_open"); n = max(len(a), int(1.6 * SR) + len(b)); x = np.zeros((n, 2), np.float32); a = ends(a, .4, 1.2); x[:len(a)] += a / abs(a).max() * .8; b = ends(b, .8, 1.5); x[int(1.6 * SR):int(1.6 * SR) + len(b)] += b / abs(b).max() * .7; save("heart_open", level(high(x, 45), -20, .75))


AIR = {"air_dawn": ("air_dawn", -31, 90), "air_pale": ("air_pale", -29, 90), "air_cave": ("air_cave", -29, 45), "air_chasm": ("air_chasm", -25, 60), "air_fade": ("air_fade", -25, 120), "air_bank": ("air_bank", -29, 90), "air_rapids": ("air_rapids", -23, 70), "air_falls": ("air_falls", -21, 60), "air_bamboo": ("air_bamboo", -30, 110), "air_rain": ("air_rain", -25, 120), "air_night": ("air_night", -31, 120), "air_high": ("air_high", -28, 90), "air_ruin": ("air_ruin", -28, 90), "air_village": ("air_village", -26, 110)}
if __name__ == "__main__":
    want = sys.argv[1:]
    for n, f in WORK.items():
        if not want or n in want: f()
    for n, (src, rms, hz) in AIR.items():
        if not want or n in want: save(n, level(loop(high(load(src), hz)), rms, .6))
