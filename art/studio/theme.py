"""
The title song, "The Last Flower". Written for this game: guitar alone, much silence, then a bamboo flute and a mandar.
No existing tune is quoted, neither Gondi nor any other. The bana is left out on purpose: it calls Bada Dev and is not ours to imitate.
    python3 art/studio/theme.py          writes game/assets/sound/theme.ogg and the short phrases string_0..2, pick
"""
import subprocess, sys, tempfile
import numpy as np
from scipy.io import wavfile
from sound import SR, N, OUT, band, room, ring, slow
from strings import guitar, flute, mandar, timki, squeak, place

E = 60 / 69 / 2                                       # an eighth note at 69 beats a minute; a bar is eight
D2, F2, G2, A2, Bb2, C3, D3, E3, F3, G3, A3, Bb3, C4, D4, E4, F4, G4, A4, Bb4, C5, D5, E5, F5, G5, A5 = -19, -16, -14, -12, -11, -9, -7, -5, -4, -2, 0, 1, 3, 5, 7, 8, 10, 12, 13, 15, 17, 19, 20, 22, 24
# what the left hand holds: bass, and the inner strings that answer
HOLD = dict(Dm=(D2, (A3 - 12, D3, F3, A3)), Bb=(Bb2, (F3, Bb3 - 12, D3, F3)), F=(F2, (C3, F3, A3, F3)), C=(C3, (G3, E3, G3, C4)), Gm=(G2, (D3, G3, Bb3, G3)), Am=(A2, (E3, G3, C4, G3)), Dsus=(D2, (A3 - 12, D3, G3, A3)))
g = np.random.default_rng(21)


class Page:
    def __init__(self, bars): self.x = np.zeros((int((bars * 8 * E + 9) * SR), 2)); self.k = 0
    def at(self, bar, eighth):
        """Never a machine: phrases lean forward and settle back."""
        return bar * 8 * E + eighth * E + .035 * np.sin(bar * .8 + eighth * .2) + g.normal(0, .007) + .05
    def pluck(self, n, bar, e, vel=.6, slide=0.0, s=4.5, pan=0.0): self.k += 1; place(self.x, guitar(n, float(np.clip(vel + g.normal(0, .045), .2, .95)), s, slide, self.k), self.at(bar, e), pan)
    def under(self, chord, bar, pattern, vel=.42):
        """The accompanying fingers. pattern: which eighths, and which inner string (b: the bass)."""
        bass, inner = HOLD[chord]
        for e, w in pattern: self.pluck(bass if w == "b" else inner[w], bar, e, vel + .14 if w == "b" else vel - .06 * (e % 2), pan=-.18 if w == "b" else .14)
        if g.random() < .35: place(self.x, squeak(bar), self.at(bar, -.35), .1)
    def tune(self, bar, notes, vel=.70):
        for n, e, *how in notes: self.pluck(n, bar, e, vel + (how[1] if len(how) > 1 else 0), how[0] if how else 0.0, pan=.04)


THIN, OPEN, FLOW = ((0, "b"), (3, 1), (5, 2)), ((0, "b"), (2, 0), (3, 1), (5, 2), (6, 1)), ((0, "b"), (1, 0), (2, 1), (3, 2), (5, 1), (6, 2), (7, 1))
ONE = [("Dm", ((A4, 0), (C5, 3, -2.0, -.08), (A4, 4))), ("Bb", ((F4, 1), (G4, 2, -2.0, -.05), (F4, 4, 0, -.1))), ("F", ((A4, 0, 0, -.05), (G4, 3), (E4, 5, 0, -.08))), ("C", ((E4, 1, 0, -.05), (G4, 2), (C4, 6, 0, -.14)))]
TWO = [("Dm", ((D5, 0, -2.0), (C5, 3), (A4, 4))), ("Gm", ((Bb4, 1, 0, -.04), (A4, 3), (G4, 4))), ("Am", ((A4, 0, 0, -.08), (G4, 2), (E4, 3, 0, -.05), (F4, 6, -1.0, -.1))), ("Dm", ((D4, 0),))]


def song():
    B = 50; p = Page(B)
    def verse(at, rows, pat, vel=.70):
        for i, (c, tune) in enumerate(rows): p.under(c, at + i, pat if not (i == 3 and pat is THIN) else THIN[:2]); p.tune(at + i, tune, vel)
    # alone, feeling for the first notes
    p.under("Dsus", 0, ((0, "b"), (4, 2))); p.under("Dm", 1, ((0, 2), (3, 3)), .36); p.under("Dsus", 2, ((0, "b"), (3, 1), (4, 2))); p.tune(3, ((F4, 0), (E4, 3, 0, -.1)), .55)
    verse(4, ONE, THIN); verse(8, TWO, THIN)
    p.under("Dsus", 12, ((0, "b"), (4, 3)), .38)                                    # and lets it ring
    verse(14, ONE, OPEN); verse(18, TWO, OPEN)
    # the flute answers from across the valley; the drum is a heartbeat, no more
    CH = ("Dm", "F", "Gm", "Dm", "Bb", "F", "C", "Dm")
    for r in range(2):
        for i, c in enumerate(CH): p.under(c, 22 + r * 8 + i, FLOW if r else OPEN, .40)
        if r:
            for i in range(8):
                for e, low, v in ((0, 1, .40), (3, 0, .16), (4, 1, .24), (6, 0, .20), (7, 0, .11)): place(p.x, mandar(low, v * (.9 + .2 * g.random()), i * 9 + e), p.at(30 + i, e), -.12)
                if i > 3: [place(p.x, timki(.10, i * 5 + e), p.at(30 + i, e), .35) for e in (2, 5)]
    F1 = (((D4 + 12, 0, 3.6), (F5, 3.8, .9), (D5, 4.8, 2.6)), ((C5, 8.2, 2.4), (D5, 10.8, 3.6)), ((G5, 16.2, 2.6), (F5, 19, .8), (D5, 20, 3.0)), ((C5, 24.2, .7), (D5, 25, 5.4)))
    F2_ = (((A5, 0, 3.4), (G5, 3.6, .8), (F5, 4.6, 2.8)), ((G5, 8.2, .8), (F5, 9.1, .8), (D5, 10.1, 4.0)), ((C5, 16.2, 1.6), (D5, 18, .8), (F5, 19, 3.6)), ((G5, 24.2, .8), (F5, 25.1, .7), (D5, 26, 5.6)))
    for r, part in ((0, F1), (1, F2_)):
        for base in (0, 32):
            for j, ph in enumerate(part):
                if base == 32 and r == 0 and j < 2: continue
                first = ph[0][1]; bar = 22 + r * 8; seq = [(n - 0, (a - first) * E, s * E) for n, a, s in ph]
                if base == 32 and r and j == 2: seq = [(E5 if n == F5 else n, a, s) for n, a, s in seq]        # over the C chord
                place(p.x, flute(seq, .50 + .10 * r, j + r * 4 + base), p.at(bar, 0) + (first + base) * E, .30)
    # everything steps back; the first tune once more, slower to answer, and one open string
    verse(38, ONE, OPEN, .64); verse(42, TWO[:3], THIN, .60)
    p.under("Dm", 45, ((0, "b"), (3, 1), (5, 2)), .34); p.tune(46, ((D4, 0), (A4, 4, 0, -.2)), .48); p.pluck(D2, 48, 0, .42)
    x = room(p.x, 2.4, .20, 3); s = B * 8 * E; return ring(x, s)


def phrase(k):
    """A few notes when a light wakes."""
    p = Page(2); [p.pluck(n, 0, e, v, sl, pan=q) for n, e, v, sl, q in ((( D2, 0, .5, 0, -.1), (A4, 1, .6, 0, 0), (C5, 4, .5, -2.0, 0), (A4, 5, .5, 0, .1)), ((Bb2, 0, .5, 0, -.1), (F4, 1, .55, 0, 0), (G4, 3, .55, -2.0, 0), (D4, 6, .42, 0, .1)), ((D2, 0, .5, 0, -.1), (D5, 1, .55, -2.0, 0), (A4, 4, .5, 0, 0), (D4, 7, .4, 0, .1)))[k]]
    return room(p.x[:int(8.5 * SR)], 2.4, .24, 3)


def save(x, name, level, folder=OUT):
    x = np.asarray(x); f = int(.05 * SR)
    if name != "theme": x[-f:] *= np.linspace(1, 0, f)[:, None]
    x = np.tanh(x / np.sqrt((x ** 2).mean()) * .14) if name == "theme" else x                    # peaks lean back a little, as on tape
    x = x * min(.86 / np.abs(x).max(), level / np.sqrt((x ** 2).mean()))
    with tempfile.NamedTemporaryFile(suffix=".wav") as w: wavfile.write(w.name, SR, (x * 32767).astype(np.int16)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "6", f"{folder}/{name}.ogg"], check=True)
    print(f"{name} {len(x) / SR:.1f} s, peak {np.abs(x).max():.2f}")


if __name__ == "__main__":
    save(song(), "theme", .15)
    for k in range(3): save(phrase(k), f"string_{k}", .10)
    save(room(guitar(A4, .5, 3.0), 1.6, .25, 3), "pick", .12)
