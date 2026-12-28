# No longer used in the game since 28 Dec 2026 (songs.py). Running it would overwrite the songs in game/assets/sound.
"""
Music for the scenes between the chapters. It is the title song (theme.py), broken up: in none of them does the tune reach its last note,
as the grandmother stopped before the end. The last chapter is meant to be the first to finish it.
Heard in the cinematics only: in play the forest does the talking.     python3 art/studio/story_music.py [2|3|4]
"""
import sys
import theme
from theme import *

theme.E = .4; BAR = 2.4
END = B_[:-1]                                         # the last phrase without its last note
UNFINISHED = ((A_, ("Dm", "G")), (A2_, ("Dm", "C")), (END, ("F", "C")))


def fire_(p, a, b, k=.55): f = fire(b - a, 7) * k; n = int(1.2 * SR); f[:n] *= np.linspace(0, 1, n)[:, None]; f[-n:] *= np.linspace(1, 0, n)[:, None]; i = int(a * SR); e = min(len(p.x), i + len(f)); p.x[i:e] += f[:e - i]
def verse(p, s, how, vel=.62, lines=UNFINISHED, tune=True, thin=True):
    for i, (line, ch) in enumerate(lines):
        for j, c in enumerate(ch): p.under(c, s / BAR + i * 2 + j, how, .42)
        if tune: p.tune(s / BAR + i * 2, line, vel, thin=thin)
def hums(p, s, lines, high=True, vel=.8, seed=1, singers=4, up=0):
    for i, (line, _) in enumerate(lines): p.hum(s / BAR + i * 2, line, high, vel, up if high else -12, seed * 10 + i, -.35 if high else .35, singers)
def drums(p, a, b, k=1.0):
    for i in range(int((b - a) / BAR)):
        for q, low, v in ((0, 1, .40), (2, 0, .14), (3, 1, .26), (4, 0, .18), (5, 0, .10)): place(p.far, mandar(low, v * k * (.6 + .4 * min(1, i / 3)), i * 9 + q), a + (i + q / 6) * BAR, .1)
def air(p, a, b, n=(D2, A2, D3), k=.030):
    """A held breath: low tones that swell and go, a little apart from one another."""
    s = b - a; t = T_(s); e = np.sin(np.pi * t / s) ** .8
    for i, m in enumerate(n): 
        for c in (0, 1): f = 220 * 2 ** ((m + (.05 if c else -.05)) / 12); y = (np.sin(2 * np.pi * f * t) + .35 * np.sin(4 * np.pi * f * t + i)) * e * (.7 + .3 * np.sin(2 * np.pi * .13 * t + i)) * k; i0 = int(a * SR); p.far[i0:i0 + len(y), c] += y[:len(p.far) - i0]
def T_(s): return np.arange(int(s * SR)) / SR
def fl(p, s, notes, vel=.7, seed=1): place(p.far, flute([(n, a * theme.E * 1.0, d * theme.E) for n, a, d in notes], vel, seed), s, .25)


def two():
    """0 the old woman paints; 11 the lamp goes out; 15.6 the unpainted wall; 27.4 one petal; 36.8 rain, the river; 47.8 to her."""
    p = Page(27); fire_(p, 0, 11.4)
    p.brush("Dm", 0, 1, .40); p.tune(1, A_, .56, thin=True); p.under("Dm", 1, "open"); p.under("G", 2, "open"); p.tune(3, A2_[:5], .50, thin=True); p.under("Dm", 3, "open"); p.note(C3, 4, 0, .36, 2.0)       # it stops in the middle
    p.note(D2, 5.4, 0, .34, 6); p.note(A3, 6.6, 0, .30, 3); p.note(C4, 7.2, 0, .28, 2.4); p.note(D4, 7.7, 0, .28, 4)
    air(p, 19.6, 29, (D2, A2, C3)); p.note(F4, 8.8, 0, .30, 2.5); p.note(E4, 9.4, 0, .28, 2.5); p.note(C4, 10.2, 0, .28, 4)
    p.tune(11.6, A_, .52, thin=True); p.under("Dm", 11.6, "slow", .34); p.under("F", 12.6, "slow", .34); p.note(A4, 13.8, 0, .42, 3, -2.0); p.note(G4, 14.4, 0, .36, 3)
    for i, c in enumerate(("Dm", "C", "F", "G")): p.under(c, 15.4 + i, "flow", .40 + .03 * i)
    fl(p, 38.4, ((A4, 0, 5), (C5, 5, 3), (D5, 8, 6), (A4, 14, 6)), .62, 3)
    verse(p, 47.8 - .1, "flow", .70, UNFINISHED[:2]); hums(p, 47.8, UNFINISHED[:2], True, .9, 2); hums(p, 47.8, UNFINISHED[:2], False, .8, 3, 5); drums(p, 47.8, 57)
    p.brush("F", 57.4 / BAR, 0, .50); p.tune(57.4 / BAR, END, .48, thin=True)
    return p, 63.5


def three():
    """0 what the river showed; 9.8 the road at night; 20 he turns; 23.4 one light; 34 the bamboo; 42.6 something comes; 53.8 to her."""
    p = Page(30); fl(p, 1.0, ((D5, 0, 4), (C5, 4, 2), (A4, 6, 7), (F4, 14, 3), (G4, 17, 5)), .60, 5)
    for i, c in enumerate(("Dm", "C", "Dm")): p.under(c, .3 + i, "slow", .36)
    for i in range(8): p.note((D2, A2)[i % 2], 4.2, i * 3, .40 - .015 * i, 1.0); place(p.far, mandar(1, .16, i), 10.2 + i * 1.2, 0)         # feet on the road
    p.tune(4.7, A_, .46, thin=True); p.note(F4, 7.0, 0, .36, 1.6); p.note(D4, 7.5, 0, .34, 2.6)
    p.brush("F", 23.5 / BAR, 0, .42); hums(p, 24.2, ((A_, 0), (A2_, 0)), True, .85, 6, 3); [p.under(c, 24.2 / BAR + i, "slow", .36) for i, c in enumerate(("Dm", "G", "Dm", "C"))]
    for i, c in enumerate(("C", "G", "F", "C")): p.under(c, 34.0 / BAR + i, "flow", .46)
    fl(p, 34.8, ((G4, 0, 2), (A4, 2, 2), (C5, 4, 4), (D5, 8, 3), (C5, 11, 2), (G4, 13, 5)), .62, 8); drums(p, 34.2, 42, .6)
    air(p, 42.0, 54.2, (D2, -18, A2, -11), .040); at = 43.0; gap = 1.5; i = 0
    while at < 53.2: p.note((D2, -18)[i % 2], at / BAR, 0, .36 + .012 * i, .9); place(p.far, mandar(1, .20 + .012 * i, i), at, 0); at += gap; gap = max(.30, gap * .90); i += 1
    for q, n in ((45.2, 16), (47.6, 15), (50.0, 21), (51.6, 20)): p.note(n, q / BAR, 0, .30, 2.5)
    verse(p, 53.8, "flow", .72, UNFINISHED[:2]); hums(p, 53.8, UNFINISHED[:2], False, 1.0, 7, 5); hums(p, 53.8, UNFINISHED[:2], True, .7, 8); drums(p, 53.8, 63.2, 1.25)
    p.brush("Dm", 63.4 / BAR, 0, .55); p.tune(63.4 / BAR, END, .46, thin=True)
    return p, 69.5


def four():
    """1.2, 3.6, 6.0 three voices; 15 let go; 19 alone; 30.6 the drawing, almost silence; 37 the last night, a lullaby that breaks off; 59.8 to her."""
    p = Page(32); air(p, 0, 9.4, (D2, A2), .024)
    for q, ns in ((1.2, (A4, C5, D5)), (3.6, (D4, F4, G4)), (6.0, (G3, A3, D4))): [p.note(n, q / BAR, k * .7, .44, 2.8) for k, n in enumerate(ns)]
    [p.under(c, 9.2 / BAR + i, "slow", .36) for i, c in enumerate(("F", "C", "G"))]; p.brush("Dm", 15.0 / BAR, 0, .46); hums(p, 15.0, ((((D4, 0, 0), (C4, 4, 0), (A3, 6, 0)), 0),), True, .7, 11, 3)
    p.note(D2, 19.2 / BAR, 0, .34, 5); p.note(F4, 20.4 / BAR, 0, .30, 2.4); p.note(E4, 21.6 / BAR, 0, .28, 3); p.note(C3, 24.2 / BAR, 0, .32, 4); p.note(A3, 25.6 / BAR, 0, .28, 3); p.note(C4, 27.0 / BAR, 0, .28, 3)
    p.note(D5, 33.4 / BAR, 0, .34, 4); p.note(A4, 34.6 / BAR, 0, .26, 4)
    fire_(p, 37.0, 57.6, .60); verse(p, 37.6, "open", .50); hums(p, 37.6 + 2 * 2 * BAR, (UNFINISHED[0], ), True, .55, 12, 1)                # one woman hums
    p.note(D4, 52.2 / BAR, 0, .32, 2.2); p.note(F4, 53.4 / BAR, 0, .30, 2.0)
    p.brush("F", 59.8 / BAR, 0, .48); verse(p, 59.8 + .1, "flow", .70, UNFINISHED[:2]); hums(p, 59.8, UNFINISHED[:2], True, 1.0, 13); hums(p, 59.8, UNFINISHED[:2], False, .9, 14, 5); drums(p, 62.2, 68.4, .9)
    p.brush("C", 69.0 / BAR, 0, .46); p.tune(69.0 / BAR, END, .44, thin=True)
    return p, 74.5


def finish(p, s, name):
    n = int(s * SR); near, far = room(p.x, 1.8, .18, 3), room(p.far, 3.0, .55, 5); x = np.zeros((n, 2)); a, b = near[:n], far[:n]; x[:len(a)] += a; x[:len(b)] += b * .85
    x *= np.clip((s - T_(s)[:n]) / 3.0, 0, 1)[:, None] ** 1.3; r = np.sqrt((x ** 2).mean()); x = np.tanh(x / r * .13)
    save(x, name, .12)


if __name__ == "__main__":
    for k, f in (("2", two), ("3", three), ("4", four)):
        if len(sys.argv) < 2 or sys.argv[1] == k: p, s = f(); finish(p, s, f"story_{k}")
