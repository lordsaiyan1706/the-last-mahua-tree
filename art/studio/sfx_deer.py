"""The shy deer and the hidden house of Chapter 1 (0.41): hooves, calls, leaves, the music that is only there near the deer, and the air behind the leaves.
Made with ElevenLabs (Sound Effects v3, Music v2.5, paid plan), chosen by measurement and by looking at spectra, not by ear.
Recordings: art/sfx and art/music. What was asked for: art/sfx/prompts.json.    python3 art/studio/sfx_deer.py"""
from sfx_forest import *

D = 293.66                               # D4. The texture stands on D, with C, A and G: the notes the lead's songs use too


def tone(x, lo=90, hi=900):              # the strongest pitch in it
    m = x.mean(1); P = abs(np.fft.rfft(m * np.hanning(len(m)))); f = np.fft.rfftfreq(len(m), 1 / SR); g = (f > lo) & (f < hi); return float(f[g][P[g].argmax()])


def low(x, hz): return sg.sosfilt(sg.butter(2, hz, "low", fs=SR, output="sos"), x, 0)
def swell(x, a, b): n = len(x); t = np.arange(n) / SR; T = n / SR; e = np.sin(np.clip(t / a, 0, 1) * np.pi / 2) ** 2 * np.sin(np.clip((T - t) / b, 0, 1) * np.pi / 2) ** 2; return x * e[:, None]
def unit(x): return x / np.sqrt((x ** 2).mean() + 1e-12)
def put(y, x, at): i = int(at * SR); idx = (np.arange(len(x)) + i) % len(y); np.add.at(y, idx, x); return y          # round the end into the beginning: no seam


def calls():
    for k, n in enumerate("abcd"):
        x = high(load(f"deer_call_{n}"), 260); e = sg.sosfiltfilt(sg.butter(2, 14, fs=SR, output="sos"), abs(x).mean(1)); on = np.where(e > e.max() * .16)[0]; x = x[max(0, on[0] - int(.03 * SR)):on[-1] + int(.12 * SR)]
        x = low(mono(ends(x, .015, .10)), 5200); save(f"deer_call_{k}", x * .42 / abs(x).max())


def near():
    drone = load("../music/deer_near"); drone = drone[int(3 * SR):int(43 * SR)]; f = tone(drone, 60, 700); want = D / 2; drone = slower(drone, want / f); drone = low(high(drone[int(4 * SR):int(52 * SR)], 70), 1100); y = unit(loop(drone, 7.0)) * .040          # an octave under the flute: warm, not a line
    n = load("flute_note"); n = low(high(n[int(1.2 * SR):int(15.5 * SR)], 170), 3800); f = tone(n); print("   drone", round(want, 1), "flute", round(f, 1), "loop", round(len(y) / SR, 1))
    for at, semi, long, loud in ((2.0, -5, 5.2, 1.0), (11.5, -2, 4.4, .85), (19.0, 0, 6.0, .9), (31.0, -7, 5.4, .95)):                     # A, C, D, G: each alone, and long silences between
        q = slower(n, D * 2 ** (semi / 12) / f)[: int(long * SR)]; w = 1 + .0016 * 0; put(y, unit(swell(q, 1.5, 2.6)) * .052 * loud, at)
    save("deer_near", limit(y, .5))


def jars():
    """Three jars, three sizes, one breath after another. From one recorded jar."""
    x = load("jars"); y = np.zeros((int(37 * SR), 2)); seg = high(x[int(1.6 * SR):int(6.4 * SR)], 200); seg2 = high(x[int(9.3 * SR):int(14.0 * SR)], 200); seg3 = high(x[int(17.6 * SR):int(24.0 * SR)], 200)
    for q, hz, at, long, loud in ((seg, D * 2 ** (-5 / 12), 1.0, 8.0, .9), (seg2, D / 2, 13.0, 9.5, 1.0), (seg3, D * 2 ** (-7 / 12), 26.5, 8.5, .8)):
        p = slower(q, hz / tone(q, 300, 700))[: int(long * SR)]; p = low(p, hz * 5); put(y, unit(swell(mono(p), 2.4, 3.4)) * .10 * loud, at)
    save("jars", limit(y, .5))


def thrush():
    x = sg.sosfilt(sg.butter(3, [1300, 7500], "band", fs=SR, output="sos"), load("thrush"), 0); e = sg.sosfiltfilt(sg.butter(2, 6, fs=SR, output="sos"), abs(x).mean(1)); g = np.minimum(1, .10 / np.maximum(e, 1e-5)) ** .6; x = mono(x * g[:, None])
    gate = np.clip((e / e.max() - .012) / .03, .06, 1); gate = sg.sosfiltfilt(sg.butter(1, 5, fs=SR, output="sos"), gate); save("thrush", limit(unit(loop(x * gate[:, None], 1.2)) * .055, .5))          # the hiss between the phrases goes; the echo stays


if __name__ == "__main__":
    many("deer_steps", "deer_step", 5, .03, .24, .30, .34, lambda s: bright(high(s, 140), 500, 1.4)); calls()
    for k, n in enumerate("abc"): x = load(f"deer_leaves_{n}"); save(f"deer_leaves_{k}", level(high(ends(x[int(.35 * SR):int(2.3 * SR)], .25, .8), 420) * .5 + mono(high(ends(x[int(.35 * SR):int(2.3 * SR)], .25, .8), 420)) * .5, -27, .4))
    near(); jars(); thrush()
    save("air_hidden", level(loop(high(load("bees"), 130), 2.4), -30, .6))
