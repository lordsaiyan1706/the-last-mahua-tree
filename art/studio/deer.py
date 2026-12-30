"""The deer of Chapter 1, 3 and the cinematics, drawn again with real joints (0.42).      python3 art/studio/deer.py
Gait after A. I. Dagg, "Gaits and Their Development in the Infraorder Pecora": light deer gallop with TWO moments in the air in every stride,
one stretched out after the hind legs have pushed, one gathered after the fore legs. About half a second. A fleeing chital carries its tail up, the white showing.
Hooves are placed first, the joints follow from them (stifle and carpus bend forward, hock back), so nothing slides or bends the wrong way.
Frames: 0, 1 grazing. 2 standing. 3 looking up. 4..15 the gallop. 16..23 the trot. 24 about to go: tail up."""
import math, json, sys
import numpy as np, skia
import kit
from kit import Art, spline, mix, keyline, capsule
DEER = (0xC4, 0x5A, 0x2E)
W, H, OX, OY, GROUND, K = 780, 620, 60, 110, 482, .46
sin, cos, pi = math.sin, math.cos, math.pi
rot = lambda a: np.array([[cos(a), -sin(a)], [sin(a), cos(a)]])
smooth = lambda t: (lambda t: t * t * (3 - 2 * t))(min(1, max(0, t)))


def bone2(a, b, l1, l2, side):
    """The joint between a and b; side +1: it bends towards the head."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); far = l1 + l2 - .6
    if L > far: b = a + d / L * far; d = b - a; L = far
    x = (l1 * l1 - l2 * l2 + L * L) / (2 * L); y = math.sqrt(max(0, l1 * l1 - x * x)); u = d / L; n = np.array([u[1], -u[0]]) * side
    return a + u * x + n * y, b


class Body:
    """bend > 0: the back is round and the legs come together. pitch < 0: the nose goes up."""
    def __init__(s, bend=0., pitch=0., up=0.): s.c, s.p, s.up = bend * .0034 + 1e-7, math.radians(pitch), up
    def at(s, q):
        x, y = q; t = (x - 300) * s.c; v = y - 250; p = np.array([sin(t) / s.c - v * sin(t), (1 - cos(t)) / s.c + v * cos(t)]); p = rot(s.p) @ p; return p + (300, 250 - s.up)
    def turn(s, x): return s.p + (x - 300) * s.c


def pose(**k): return {**dict(bend=0, pitch=0, up=0, neck=0, head=0, tail=0, feet=None), **k}


def standing(**k):
    return pose(feet=dict(hn=(186, 482, 0), hd=(210, 482, 0), fn=(410, 482, 0), fd=(430, 482, 0)), **k)


def step(t, start, duty, mid, sweep, high, over, late=.85):
    """One hoof: on the ground it goes back as fast as the land; then it is folded, carried forward, and reaches."""
    t = (t - start) % 1.0
    if t < duty: return mid + sweep * (.5 - t / duty), 0., 0.
    s = (t - duty) / (1 - duty); x = -.5 + smooth((s - .06) / .80) - .10 * sin(pi * min(1, s / .30)) * (s < .30)
    return mid + sweep * x + over * sin(pi * smooth((s - .5) / .5)), high * sin(pi * s ** late) ** 1.15, sin(pi * min(1, s * 1.12)) if s < .893 else 0.


def gallop(t):
    a = 2 * pi * t; bend = cos(a - 2 * pi * .90); pitch = -8.5 * cos(a - 2 * pi * .27) + 1; up = 9 + 15 * cos(2 * (a - 2 * pi * .355)) + 3 * cos(a - 2 * pi * .33)
    f = {}
    for n, st, mid, sw, hi, ov in (("hn", .00, 222, 214, 78, 26), ("hd", .075, 236, 214, 74, 26), ("fd", .43, 430, 196, 108, 64), ("fn", .51, 420, 196, 116, 70)):
        x, y, fold = step(t, st, .215, mid, sw, hi, ov, .85 if n[0] == "h" else 1.45); f[n] = (x, GROUND - y, fold)
    return pose(bend=bend * .95 + .05, pitch=pitch, up=up, neck=22 - .55 * pitch + 5 * cos(a - 2 * pi * .42), head=-13 - .30 * pitch, tail=1.0 + .10 * sin(2 * a), feet=f)


def trot(t):
    a = 2 * pi * t; f = {}
    for n, st, mid, sw, hi in (("hn", 0., 194, 176, 40), ("fd", .02, 424, 170, 58), ("hd", .5, 212, 176, 40), ("fn", .52, 410, 170, 58)):
        x, y, fold = step(t, st, .44, mid, sw, hi, 8); f[n] = (x, GROUND - y, fold * .72)
    return pose(bend=.08 * sin(2 * a), pitch=1.0 * sin(2 * a + .6), up=5 + 6 * cos(2 * a - 2 * pi * .94), neck=6 + 2.2 * sin(2 * a + .4), head=-6 - 1.5 * sin(2 * a), tail=.12 + .05 * sin(2 * a), feet=f)


GO, TR = 12, 8
FRAMES = [("graze_0", standing(neck=98, head=-26)), ("graze_1", standing(neck=91, head=-14, tail=.10)), ("stand", standing()), ("alert", standing(neck=-7, head=-6, tail=.05))] \
    + [(f"run_{i}", gallop(i / GO)) for i in range(GO)] + [(f"trot_{i}", trot(i / TR)) for i in range(TR)] + [("wary", standing(neck=-13, head=-3, tail=1.0))]


def bands(l, a, b, w, colour, at=(.30, .46)):
    d = b - a; n = np.array([-d[1], d[0]]) / np.linalg.norm(d)
    for q in at: c = a + d * q; l.brush(np.array([c - n * w, c + n * w]), [5, 5], colour)


def draw(p):
    a = Art(W, H); a.c.translate(OX, OY); B = Body(p["bend"], p["pitch"], p["up"]); at = B.at

    def leg(k):
        far = k[1] == "d"; t = (lambda c: mix(c, kit.TEAL, .40)) if far else (lambda c: c); x, y, fold = p["feet"][k]; o = 20 if far else 0; foot = np.array([x, y], float)
        ankle = foot + (-1, -10)
        if k[0] == "h":
            hip = at((196 + o, 262)); lean = math.atan2(ankle[0] - hip[0], 210); al = math.radians(-4) - .62 * lean + fold * math.radians(66); hock = ankle + 84 * np.array([sin(al), -cos(al)])
            knee, hock2 = bone2(hip, hock, 74, 78, 1); ankle = ankle + (hock2 - hock); hock = hock2; J = [hip, knee, hock, ankle]; WD = [(74, 44), (37, 21), (18, 14)]; low = (hock, ankle); up_ = ((hip, knee, WD[0]), (knee, hock, WD[1]))
        else:
            reach = max(-26, min(30, (x - 412 - o * .5) * .24)); top = at((404 + o + reach, 296)); knee, ankle = bone2(top, ankle, 88, 92, 1); low = (knee, ankle); up_ = ((top, knee, (46, 25)),)
        turn = math.atan2(*(low[1] - low[0])); hoof = math.degrees(-turn) * (.35 if y > GROUND - 3 else 1.0)
        def lower(_):
            P = capsule(np.array([low[0], low[0] * .45 + low[1] * .55, low[1]]), [21 if k[0] == "f" else 19, 15, 14]); kit.shape(a, P, t(DEER), lambda l, g: bands(l, *low, 16, t(kit.CREAM)), volume=10, light=.6, ink=4, seed=4)
            if a.mode != "ink": a.c.save(); a.c.translate(*map(float, low[1])); a.c.rotate(hoof); a.fill(np.array([[-8, -3], [9, -3], [15, 11], [-8, 11]]), kit.INK); a.c.restore()
        def upper(_):
            for q0, q1, w in up_[::-1]:
                P = capsule(np.array([q0, q1]), w); kit.shape(a, P, t(DEER), lambda l, g: kit.dots_on(l, np.array([q0 * .9 + q1 * .1, q1]), 10, 3.3, t(kit.CREAM), np.random.default_rng(3)), volume=20, light=.6, ink=4, seed=3)
        return [lower, upper]

    def body(_):
        P = np.array([at(q) for q in spline([(150, 236), (190, 198), (290, 200), (378, 190), (438, 206), (456, 258), (430, 312), (370, 322), (290, 306), (220, 304), (166, 292)])])
        def pat(l, f):
            l.fill(np.array([at(q) for q in spline([(180, 300), (290, 288), (372, 300), (440, 292), (430, 345), (190, 345)])]), kit.CREAM, .9, blur=6)
            for x, y, r in ((206, 244, 24), (270, 242, 22), (330, 244, 23), (392, 238, 22), (238, 280, 13), (300, 280, 13), (360, 286, 14)):
                x, y = at((x, y))
                for q, c in ((r, kit.RUST), (r * .74, kit.MUSTARD), (r * .46, DEER), (r * .22, kit.CREAM)): l.dot(x, y, q, c)
                for k in range(10): l.dot(x + (r + 6) * cos(k * .628), y + (r + 6) * sin(k * .628), 2.2, kit.CREAM)
        kit.shape(a, P, DEER, pat, volume=60, light=.6, ink=5, seed=2, rim=.4)

    def tail(_):
        if a.mode == "ink": return
        v = p["tail"]; r = at((156, 232)); t = B.turn(156); an = math.radians(112 + 128 * v) + t; L = 40 + 16 * v; e = r + L * np.array([cos(an), sin(an)]); m = (r + e) / 2 + np.array([-9, -2 - 6 * v]); S = spline([tuple(r + (4, 2)), tuple(m), tuple(e)], False)
        a.brush(S, [15 + 7 * v, 23 + 9 * v, 6], kit.INK); a.brush(S, [8 + 5 * v, 15 + 9 * v, 2], kit.CREAM)
        if v < .5: a.brush(S + (3, -3), [8, 9, 2], DEER)

    def front(f, *more):                                   # what sits on the shoulders goes with them
        def g(_):
            c = at((420, 214)); a.c.save(); a.c.translate(*map(float, c)); a.c.rotate(math.degrees(B.turn(400)) + p["neck"]); a.c.translate(-420, -214)
            if more: a.c.rotate(p["head"], 478, 118)
            f(); a.c.restore()
        return g

    def neck():
        P = spline([(384, 206), (428, 160), (456, 104), (498, 108), (504, 150), (482, 206), (452, 276), (404, 268)])
        kit.shape(a, P, DEER, lambda l, f: [kit.dots_on(l, spline([(404 + k * 15, 236), (440 + k * 12, 178), (468 + k * 9, 118)], False), 13, 3.4, c, np.random.default_rng(k)) for k, c in ((0, kit.CREAM), (1, kit.MUSTARD), (2, kit.CREAM))], volume=34, light=.6, ink=5, seed=5, rim=.4)

    def head():
        if a.mode == "ink": return
        m, a.mode = a.mode, None
        for b in ([(470, 84), (452, 44), (400, 26), (366, 34)], [(452, 48), (436, 14), (404, -10)], [(424, 32), (402, 10), (372, 2)], [(478, 82), (476, 40), (442, 4)]):
            S = spline(b, False); a.brush(S, [15, 12, 6], kit.INK); a.brush(S, [8, 6, 2], kit.MUSTARD)
        E = spline([(462, 100), (424, 86), (404, 104), (430, 120)]); kit.shape(a, E, DEER, lambda l, f: l.fill(spline([(454, 104), (428, 94), (414, 105), (432, 114)]), kit.CREAM), volume=10, light=.5, ink=4, seed=1)
        P = spline([(456, 96), (486, 74), (524, 88), (566, 116), (590, 132), (586, 150), (550, 156), (504, 150), (468, 136)])
        kit.shape(a, P, DEER, lambda l, f: (l.fill(spline([(540, 150), (596, 130), (600, 164), (530, 166)]), kit.CREAM, 1, blur=3), kit.dots_on(l, spline([(496, 88), (532, 104), (566, 124)], False), 10, 2.6, kit.CREAM, np.random.default_rng(1))), volume=26, light=.55, ink=5, seed=6, rim=.4)
        a.dot(588, 136, 6.5, kit.INK); a.dot(514, 110, 11, kit.CREAM); a.dot(516, 110, 8.6, kit.INK); a.dot(519, 107, 2.6, kit.CREAM); a.brush(spline([(574, 150), (556, 150), (544, 144)], False), [3, 3, 1], kit.INK)
        a.mode = m

    for group in (leg("hd") + leg("fd"), [tail] + leg("hn") + leg("fn") + [front(neck), body], [front(head, True)]):
        for mode in ("ink", "fill"):
            a.mode = mode
            for f in group: f(None)
    a.mode = None
    return keyline(a, 5)


COLS = 5


def deer():
    w, h = round(W * K), round(H * K); small = Art(w * COLS, h * COLS); so = skia.SamplingOptions(skia.FilterMode.kLinear, skia.MipmapMode.kLinear)
    for k, (n, p) in enumerate(FRAMES): small.c.drawImageRect(draw(p).image(), skia.Rect.MakeWH(W, H), skia.Rect.MakeXYWH(k % COLS * w, k // COLS * h, w, h), so)
    return small, dict(frames=[n for n, _ in FRAMES], foot=round((GROUND + OY) * K))


if __name__ == "__main__":
    a, _ = deer(); a.save(sys.argv[1] if len(sys.argv) > 1 else "/tmp/deer.webp", quality=92)
