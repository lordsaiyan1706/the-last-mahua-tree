"""Her hand (0.48): what is heard when she touches something. In place of the bells of sound.py, which the lead found too sharp ("ting, cling") for this forest.
The sleeve, the hand on moss, stone, bark, leaves or water, and where something answers her one hollow wooden note in the key of the music. No metal, nothing that rings.
ElevenLabs Sound Effects v3, paid plan; prompts: art/sfx/prompts.json. Chosen by measuring and by spectrogram, not by ear.    python3 art/studio/hands.py"""
from sfx_forest import *


def low(x, hz, n=2): return sg.sosfilt(sg.butter(n, hz, "low", fs=SR, output="sos"), x, 0)
def about(x, before, after, hz=250):                        # from a little before its loudest moment
    e = sg.sosfiltfilt(sg.butter(1, 30, fs=SR, output="sos"), abs(high(x, hz)).max(1)); i = int(e.argmax()); return x[max(0, i - int(before * SR)):i + int(after * SR)]


def note(n, hz):                                            # the log drum speaks at 69 Hz: up to where a phone can play it, its knock softened
    x = high(load(f"wood_note_{n}"), 45); P = abs(np.fft.rfft(x.mean(1))) ** 2; F = np.fft.rfftfreq(len(x), 1 / SR); b = (F > 50) & (F < 110); f = F[b][P[b].argmax()]
    y = slower(x, hz / f); y = low(y, 1500, 1); y = y[:int(1.0 * SR)]; return ends(y / abs(y).max(), .006, .25)


def put(y, x, at, g): i = int(at * SR); n = min(len(x), len(y) - i); y[i:i + n] += x[:n] * g; return y
def round_(x, s=.5):                                        # a little air of the wood round it, dark
    y = np.concatenate([x, np.zeros((int(s * SR), 2))])
    for d, g in ((.023, .22), (.041, .17), (.067, .12), (.103, .08), (.151, .05)): y = put(y, low(x, 1300)[:, ::-1], d, g)
    return ends(y, .002, .2)


def answer(name, n, hz, leaf, rms=-23):                     # one note, and leaves that stir a moment after it
    y = np.zeros((int(1.25 * SR), 2)); y = put(y, note(n, hz), 0, .8); l = high(load(f"hand_leaf_{leaf}"), 500); y = put(y, ends(low(l, 4500, 1) / abs(l).max(), .1, .4), .10, .10); save(name, level(round_(y), rms, .40))


if __name__ == "__main__":
    for k, n in enumerate("abcd"):
        save(f"sleeve_{k}", level(mono(high(ends(about(load(f"sleeve_{n}"), .22, .28), .06, .12), 300)), -31, .20))
        save(f"hand_leaf_{k}", level(mono(low(high(ends(about(load(f"hand_leaf_{n}"), .20, .55), .05, .25), 350), 6500, 1)), -29, .26))
        save(f"hand_stone_{k}", level(mono(low(high(ends(about(load(f"hand_stone_{n}"), .20, .32), .03, .12), 200), 5000, 1)), -28, .28))
        save(f"hand_water_{k}", level(mono(low(high(ends(about(load(f"hand_water_{n}"), .08, .6), .01, .3), 250), 5000, 1)), -28, .32))
        save(f"pluck_{k}", level(mono(low(high(ends(about(load(f"pluck_{n}"), .10, .30), .02, .15), 300), 5000, 1)), -30, .28))
    for k, n in enumerate("bcd"): save(f"hand_moss_{k}", level(mono(low(bright(high(ends(about(load(f"hand_moss_{n}"), .05, .22), .01, .1), 90), 300, 1.6), 2200)), -30, .34))          # soft: earth has no edge
    for k, n in enumerate("abc"): save(f"hand_bark_{k}", level(mono(low(bright(high(ends(about(load(f"hand_bark_{n}"), .06, .30), .01, .14), 90), 300, 1.6), 3000, 1)), -28, .38))
    answer("answers_0", "a", 220.0, "a"); answer("answers_1", "b", 293.7, "b"); answer("answers_2", "c", 196.0, "c")          # A D G
    answer("flower", "d", 293.7, "d", -25)                  # a flower opens, a word is chosen
    x = ends(low(high(load("feather_air_b"), 200), 5500, 1), .15, .5); y = np.zeros((int(1.9 * SR), 2)); y = put(y, x / abs(x).max(), 0, .55); y = put(y, note("a", 293.7), .55, .30); save("feather", level(round_(y), -26, .36))
