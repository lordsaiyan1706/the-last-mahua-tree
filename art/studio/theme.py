"""
The title song, "By the Fire". Written for this game: guitar at night, and two groups of people humming to one another across a fire.

What it takes from Gond song, after Roderic Knight's notes to "The Muria and Maria Gonds of Madhya Pradesh" (Folkways FW 4028, 1983):
the evening songs that are not danced are slow and barely metered; few notes in a narrow range (low 5, low 7, 1, 3, 4, 5 of a Dorian scale); voices slide on the way down;
three short equal phrases, A A' B, the third with a "hiccup", a rest; two groups answer, each coming in before the other has ended; drums of six pulses, felt in twos or in threes.
What it does not take: any actual melody or words; "relo", which may call a totem tree; the flute music of the Anga; the bana.
    python3 art/studio/theme.py          writes game/assets/sound/theme.ogg, string_0..2, pick
"""
import subprocess, sys, tempfile
import numpy as np
from scipy.io import wavfile
from sound import SR, N, OUT, band, room, ring, slow
from strings import guitar, pluck2, flute, mandar, jingle, fire, voices, squeak, place

E = .395                                              # one of six pulses; a bar is six
D2, G2, A2, B2, C3, D3, E3, F3, G3, A3, B3, C4, D4, E4, F4, G4, A4, C5, D5, F5, G5, A5 = -19, -14, -12, -10, -9, -7, -5, -4, -2, 0, 2, 3, 5, 7, 8, 10, 12, 15, 17, 20, 22, 24
HOLD = dict(Dm=(D2, (A2, D3, F3, A3)), C=(C3 - 12, (G2, E3, G3, C4)), G=(G2, (D3, G3, B3, D4)), Am=(A2, (E3, A3, C4, E4)), F=(F3 - 12, (A2, C3, F3, A3)), D5=(D2, (A2, D3, A3, D4)))
# the tune: (pitch, pulse, slide). Two bars each.
A_ = ((F4, 0, 0), (G4, 1, 0), (A4, 2, -2.0), (G4, 6, 0), (F4, 7, 0), (D4, 8, 3.0))
A2_ = ((F4, 0, 0), (G4, 1, 0), (A4, 2, -2.0), (G4, 6, 0), (F4, 7, 0), (C4, 8, 0), (D4, 10, -2.0))
B_ = ((D4, 0, 0), (F4, 1, 0), (F4, 4, 0), (D4, 5, 0), (C4, 6, 0), (A3, 7, 3.0), (D4, 9, -2.0))                     # after the first two notes, the hiccup
LINE = ((A_, ("Dm", "G")), (A2_, ("Dm", "C")), (B_, ("F", "Dm")))
g = np.random.default_rng(21)


class Page:
    def __init__(self, bars, per=6): self.x = np.zeros((int((bars * per * E + 9) * SR), 2)); self.far = np.zeros_like(self.x); self.k = 0; self.per = per
    def at(self, bar, p):
        """It breathes: each phrase leans in and hangs back before the next."""
        b = bar + p / self.per; return b * self.per * E + .11 * np.sin(np.pi * b) ** 2 + .05 * np.sin(b * 1.7) + g.normal(0, .008) + .05
    def note(self, n, bar, p, vel, dur, slide=0.0, pan=0.0, octave=False): self.k += 1; place(self.x, pluck2(n, float(np.clip(vel + g.normal(0, .05), .2, .95)), dur, slide, self.k, octave), self.at(bar, p), pan)
    def tune(self, bar, line, vel=.66, up=0, thin=False):
        for i, (n, p, sl) in enumerate(line):
            nxt = line[i + 1][1] if i + 1 < len(line) else p + 5
            self.note(n + up, bar, p, vel - .10 * (p in (1, 7, 5)) + .05 * (p == 2), (nxt - p) * E + .05, sl if not up else 0, .05)
            if nxt - p >= 4 and not thin: self.note(n + up, bar, p + 3, vel - .24, 1.6, 0, .05)                              # the string touched again, softly, while the note still hangs
    def under(self, chord, bar, how, vel=.40):
        bass, s = HOLD[chord]
        if how == "open": hits = ((0, "b"), (3, 1))
        elif how == "slow": hits = ((0, "b"), (2, 1), (3, 2), (5, 1))
        else: hits = ((0, "b"), (1, 1), (2, 2), (3, 0), (4, 2), (5, 1))
        for p, w in hits: self.note(bass if w == "b" else s[w], bar, p, vel + (.12 if w == "b" else -.07 * (p % 3 != 0)), 3.6 if w == "b" else 1.9, 0, -.2 if w == "b" else .16, w == 2)
        if g.random() < .3: place(self.x, squeak(bar), self.at(bar, -.3), .1)
    def brush(self, chord, bar, p=0, vel=.42):
        bass, s = HOLD[chord]; [place(self.x, pluck2(n, vel - .02 * i, 3.4, 0, i + bar, i == 2), self.at(bar, p) + i * .034, -.25 + i * .12) for i, n in enumerate((bass,) + s)]
    def hum(self, bar, line, high, vel=1.0, up=0, seed=0, pan=0.0, singers=5):
        seq = [(n + up, p * E, ((line[i + 1][1] if i + 1 < len(line) else p + 3.6) - p) * E * (.62 if (line is B_ and i == 1) else 1.02)) for i, (n, p, _) in enumerate(line)]
        v = voices(seq, high, singers, seed, vel); i0 = int((bar * self.per * E + .05) * SR); e = min(len(self.far), i0 + len(v)); self.far[i0:e] += v[:e - i0] * [1.15 * (1 - pan) / 1.4, 1.15 * (1 + pan) / 1.4]


def song():
    B = 58; p = Page(B)
    def verse(at, how, tune=True, vel=.66, thin=False):
        for i, (line, ch) in enumerate(LINE):
            for j, c in enumerate(ch): p.under(c, at + i * 2 + j, how)
            if tune: p.tune(at + i * 2, line, vel, thin=thin)
    # only the fire; one string, then two
    p.note(D2, 2, 0, .42, 5); p.note(A3, 2, 3, .34, 3); p.note(D2, 3, 0, .38, 5); p.note(D4, 3, 2, .36, 3); p.note(C4, 3, 4, .30, .9); p.note(A3, 3, 5, .32, 3, 3.0)
    verse(5, "open", thin=True)
    verse(12, "slow")
    # someone across the fire begins to hum it; the others answer before she is done
    verse(19, "slow", tune=False)
    for i, (line, _) in enumerate(LINE): p.hum(19 + i * 2, line, True, .80, 0, 11 + i, -.45, 3)
    verse(25, "flow", tune=False)
    for i, (line, _) in enumerate(LINE): p.hum(25 + i * 2 - (1 / 6 if i == 0 else 0), line, False, .95, -12, 21 + i, .45, 5)
    def drum(a, b, k=1.0):
        for bar in range(a, b):
            for q, low, v in ((0, 1, .34), (2, 0, .13), (3, 1, .20), (4, 0, .16), (5, 0, .08)) if bar % 2 == 0 else ((0, 1, .32), (2, 1, .18), (4, 1, .22), (3, 0, .10), (5, 0, .12)): place(p.far, mandar(low, v * k * (.85 + .3 * g.random()), bar * 9 + q), p.at(bar, q), .12)      # one bar in twos, one in threes
            for q in (0, 3): place(p.far, jingle(.16 * k, bar * 5 + q), p.at(bar, q) + .02, -.3)
    drum(27, 44)
    # the guitar takes it back, and they all hum beneath, women above, men below
    verse(32, "flow", vel=.70)
    for i, (line, _) in enumerate(LINE):
        if i: p.hum(32 + i * 2, line, i % 2 == 1, .62, 0 if i % 2 else -12, 31 + i, -.4 if i % 2 else .4)
    verse(38, "flow", vel=.62)
    for i, (line, _) in enumerate(LINE): p.hum(38 + i * 2, line, True, .72, 0, 41 + i, -.4); p.hum(38 + i * 2, line, False, .72, -12, 51 + i, .4)
    # one by one they stop
    verse(45, "slow", vel=.60)
    p.brush("Dm", 52, 0, .34); p.tune(52, B_, .46, thin=True); p.note(D2, 54, 3, .34, 5)
    s = B * 6 * E; far = room(p.far, 3.0, .55, 5); near = room(p.x, 1.8, .16, 3); n = max(len(far), len(near)); x = np.zeros((n, 2)); x[:len(near)] += near; k = np.sqrt((near[int(12 * 6 * E * SR):int(18 * 6 * E * SR)] ** 2).mean()) / np.sqrt((far[int(25 * 6 * E * SR):int(31 * 6 * E * SR)] ** 2).mean()); x[:len(far)] += far * k * .85                          # the people as present as the guitar
    f = fire(s) * .55; x[:len(f)] += f
    return ring(x, s)


def phrase(k):
    """A few notes when a light wakes: the tune's three phrases."""
    p = Page(3); line, ch = LINE[k]; p.note(HOLD[ch[0]][0], 0, 0, .40, 4, 0, -.1); p.tune(0, line, .52, thin=True); return room(p.x[:int(8.0 * SR)], 2.4, .24, 3)


def save(x, name, level, folder=OUT):
    x = np.asarray(x); f = int(.05 * SR)
    if name != "theme": x[-f:] *= np.linspace(1, 0, f)[:, None]
    x = np.tanh(x / np.sqrt((x ** 2).mean()) * .15) if name == "theme" else x                    # peaks lean back a little, as on tape
    x = x * min(.86 / np.abs(x).max(), level / np.sqrt((x ** 2).mean()))
    with tempfile.NamedTemporaryFile(suffix=".wav") as w: wavfile.write(w.name, SR, (x * 32767).astype(np.int16)); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w.name, "-c:a", "libvorbis", "-q:a", "6", f"{folder}/{name}.ogg"], check=True)
    print(f"{name} {len(x) / SR:.1f} s, peak {np.abs(x).max():.2f}")


if __name__ == "__main__":
    save(song(), "theme", .15)
    for k in range(3): save(phrase(k), f"string_{k}", .10)
    save(room(guitar(A4, .5, 3.0), 1.6, .25, 3), "pick", .12)
