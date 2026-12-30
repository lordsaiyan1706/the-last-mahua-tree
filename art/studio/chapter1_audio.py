"""The audio of Chapter 1 (0.43): its three related pieces of music, the air of the wood, and what she touches. Made with ElevenLabs (Music v2.5, Sound Effects v3, paid plan).
Prompts, dates, recording ids: art/sfx/prompts.json. The animals are real and have their own file: wildlife.py. Chosen by measuring and by spectrogram, not by ear.
The call that holds it together falls to D: A F D in the wood, G D in the deep, and whole, A G F D, only under the Mahua and when the petal comes to her.
    python3 art/studio/chapter1_audio.py"""
import re
from sfx_forest import *


def lufs(x):
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        wavfile.write(w.name, SR, x.astype(np.float32)); t = subprocess.run(["ffmpeg", "-hide_banner", "-i", w.name, "-af", "ebur128", "-f", "null", "-"], capture_output=True, text=True).stderr
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", t)[-1])


def song(n, a, b, rise, fall):                              # its lowest octave stepped back: a phone cannot play it, and it would only take room
    x = load(f"../music/{n}"); x = x[int(a * SR):int(b * SR)]; x = high(x, 55); low_ = sg.sosfilt(sg.butter(2, 150, "low", fs=SR, output="sos"), x, 0); x = x - .45 * low_
    f, g = int(rise * SR), int(fall * SR); x = x.copy(); x[:f] *= np.sin(np.linspace(0, np.pi / 2, f))[:, None] ** 2; x[-g:] *= np.cos(np.linspace(0, np.pi / 2, g))[:, None] ** 2; return x


def far(x, hz=1900):                                        # the same call, a long way off
    y = sg.sosfilt(sg.butter(2, hz, "low", fs=SR, output="sos"), high(x, 260), 0); out = np.concatenate([y, np.zeros((int(2.5 * SR), 2))])
    for d, g in ((.11, .42), (.19, .34), (.31, .27), (.47, .20), (.70, .14), (1.05, .09)): i = int(d * SR); out[i:i + len(y)] += y[:, ::-1] * g
    return out


def out(n, x, want, peak=.62): save(n, limit(x * 10 ** ((want - lufs(x)) / 20), peak))
def voices():
    """Two women, wordless. They sang 3 2 1 in D major; three semitones higher (their own colour kept) that is A G F: the call without its last note. The flute brings it home."""
    with tempfile.NamedTemporaryFile(suffix=".wav") as w:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{HERE}/../music/voices.mp3", "-af", "rubberband=pitch=1.18921:formant=preserved", "-ac", "2", "-ar", str(SR), "-c:a", "pcm_f32le", w.name], check=True); v = wavfile.read(w.name)[1]
    cut = lambda a, b, f, g: ends(high(v[int(a * SR):int(b * SR)], 170), f, g)
    return cut(32.35, 37.2, .35, 1.4), cut(28.15, 31.1, .30, 1.0), cut(38.15, 42.6, .30, 1.6)          # A G F; G F; F


def lay(y, x, at, g): i = int(at * SR); x = x[:len(y) - i]; y[i:i + len(x)] += x * g; return y
def rms(x): return np.sqrt((x ** 2).mean() + 1e-12)


if __name__ == "__main__":
    want = sys.argv[1:]; do = lambda n: not want or n in want
    call = song("score_wood", 47.85, 54.6, .08, 2.6)        # A F D, the flute of the wood
    if do("music"):
        agf, gf, f1 = voices(); near = lambda x, y, g: x / rms(x) * rms(y) * g          # g: how loud beside the piece
        w = song("score_wood", 5.0, 93.0, 4.0, 7.0)
        for x, at, g in ((gf, 47.3, .30), (f1, 52.6, .26), (agf, 69.0, .28)): w = lay(w, near(far(x, 2600), w, g), at, 1.0)
        out("score_wood", w, -23)
        d = song("score_deep", 6.0, 96.5, 4.0, 7.0); k = far(call) / rms(call) * rms(d) * .42
        for at in (13.0, 47.5): d = lay(d, k, at, 1.0)      # in two of its silences the call from the wood is heard once more, far behind her
        for x, at, g in ((agf, 24.2, .46), (gf, 42.2, .40), (agf, 61.0, .46), (f1, 79.0, .40)): d = lay(d, near(far(x, 2200), d, g), at, 1.0)
        out("score_deep", d, -24)
        t = song("score_tree", 1.8, 97.5, .4, 7.0)
        for x, at, g in ((agf, 30.6, .34), (gf, 44.0, .34), (agf, 60.2, .42), (f1, 65.6, .38), (agf, 81.0, .36)): t = lay(t, near(far(x, 3200), t, g), at, 1.0)
        out("score_tree", t, -23)
        out("score_petal", song("score_tree", 53.55, 63.5, .10, 3.2), -22)
        out("found", far(call, 3800), -25)
    if do("air"):
        a, b = load("leafwind_a"), load("leafwind_b"); n = min(len(a), len(b)); w = high(np.concatenate([a[:n] / rms(a), b[:n] / rms(b)]), 140); c = int(3 * SR); u = np.linspace(0, np.pi / 2, c)[:, None]
        w = np.concatenate([high(a, 140)[:-c] / rms(a), (high(a, 140)[-c:] * np.cos(u)) / rms(a) + high(b, 140)[:c] * np.sin(u) / rms(b), high(b, 140)[c:] / rms(b)]); save("wood_air", level(loop(w, 3.0), -30, .5))          # nearly a minute before it comes round
        i = high(load("insects_day"), 1500); save("wood_insects", level(loop(sg.sosfilt(sg.butter(1, 7000, "low", fs=SR, output="sos"), i, 0), 3.0), -36, .3))
        t = sg.sosfilt(sg.butter(3, [105, 400], "band", fs=SR, output="sos"), load("tree_low"), 0); e = sg.sosfiltfilt(sg.butter(1, .8, fs=SR, output="sos"), abs(t).mean(1)); t = t / np.maximum(e, e.mean() * .4)[:, None] ** .8; save("tree_low", level(loop(t, 3.0), -27, .5))          # up to 400 Hz, so that a phone can say it too
        s = high(load("scarf_air"), 260)[int(.9 * SR):int(12.4 * SR)]; save("scarf_air", level(loop(s, 1.2), -28, .5))
    if do("touch"):
        many("jumps", "jump", 4, .035, .26, .8, .30, lambda q: high(q, 160)); many("flower_fall", "flower_fall", 5, .02, .34, .7, .30, lambda q: high(q, 120)); many("brush", "brush", 5, .16, .34, .45, .24, lambda q: high(q, 350))
        for k, (a, b) in enumerate(((.8, 2.5), (5.7, 7.3), (7.2, 8.9), (9.2, 11.2))): part("floor", f"floor_{k}", a, b, -30, .30, lambda q: mono(high(q, 400)))
        for k, n in enumerate(("leaf_gust_a", "leaf_gust_b")): save(f"leaf_gust_{k}", level(high(ends(load(n), .8, 1.6), 160), -26, .5))
        part("pecker_a", "pecker_0", 1.05, 2.5, -24, .42, lambda q: mono(high(q, 350))); part("pecker_b", "pecker_1", 4.95, 6.6, -24, .42, lambda q: mono(high(q, 350)))
