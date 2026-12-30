"""The sound of the other levels (0.47): five more pieces built on the wood's piece of Chapter 1, and what she touches there. ElevenLabs Music v2.5 and Sound Effects v3, paid plan.
River, bamboo and heart are in its key and fall the same way: A F D. Night and ruin came back with the same tune in major: a dream and a memory are lighter than what is there now. Kept on purpose.
Prompts, dates, recording ids: art/sfx/prompts.json. The animals: wildlife.py. Chosen by measuring and by spectrogram, not by ear.    python3 art/studio/chapters_audio.py [name]"""
from chapter1_audio import *


def even(x, strength=.5, slow=5.0):                         # a piece that swells too much would jump out of the forest: its slow loudness is drawn together, the phrases keep theirs
    e = np.sqrt(sg.sosfiltfilt(sg.butter(1, 1 / slow, fs=SR, output="sos"), (x ** 2).mean(1)).clip(1e-9)); m = np.median(e); return x * ((m / np.maximum(e, m * .22)) ** strength)[:, None]


def voices_light():                                         # the two women as they sang: 3 2 1 in D major. For the pieces in the light key
    v = load("../music/voices"); cut = lambda a, b, f, g: ends(high(v[int(a * SR):int(b * SR)], 150), f, g)
    return cut(32.35, 37.2, .35, 1.4), cut(28.15, 31.1, .30, 1.0)


def piece(n, lines, want):
    x = even(song(n, 1.5, 97.5, 3.0, 7.0))
    for v, at, g in lines: x = lay(x, far(v, 2400) / rms(v) * rms(x) * g, at, 1.0)
    out(n, x, want, .60)


if __name__ == "__main__":
    want = sys.argv[1:]; do = lambda n: not want or n in want
    agf, gf, f1 = voices() if do("music") else (None,) * 3
    if do("music"):
        fed, ed = voices_light()
        piece("score_river", ((gf, 34.0, .26), (agf, 78.0, .24)), -23); piece("score_bamboo", ((agf, 46.8, .30), (gf, 88.0, .28)), -24)
        piece("score_night", ((ed, 29.0, .24), (fed, 73.5, .26)), -25); piece("score_ruin", ((ed, 33.5, .34), (fed, 69.5, .34)), -24)
        piece("score_heart", ((gf, 34.5, .24), (agf, 52.0, .28), (agf, 88.0, .28)), -23)
    if do("touch"):
        swish = lambda q, hz: high(q, hz) * (np.sin(np.linspace(0, np.pi, len(q))) ** 1.4)[:, None]          # it comes and goes: the recording itself hisses on
        many("brush_grass", "hillgrass", 5, .20, .40, .5, .22, lambda q: swish(q, 500)); many("brush_canes", "canes", 5, .14, .46, .6, .24, lambda q: swish(q, 300)); many("crumbs", "crumbs", 5, .06, .85, 1.1, .30, lambda q: high(q, 250))
        for k, n in enumerate("abcd"):
            x = load(f"plop_{n}"); i = int(abs(high(x, 200)).max(1).argmax()); x = x[max(0, i - int(.12 * SR)):i + int(.9 * SR)]; save(f"plop_{k}", level(mono(high(ends(x, .03, .4), 180)), -27, .34))
            x = high(load(f"settle_{n}"), 60); save(f"settle_{k}", level(mono(bright(ends(x, .15, 1.0), 320, 1.8)), -26, .40))
        for n, a, k in (("cane_gust", "cane_gust", 200), ("grass_gust", "grass_gust", 180)): save(a, level(high(ends(load(n), .9, 1.8), k), -26, .5))
        save("night_insects", level(loop(sg.sosfilt(sg.butter(1, 5500, "low", fs=SR, output="sos"), high(load("crickets"), 1300), 0), 3.0), -40, .2))
