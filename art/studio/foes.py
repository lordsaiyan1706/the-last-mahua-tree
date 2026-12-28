"""
Things the Fade has made: dead roots and ash that move. Never the forest's real animals, and never a mask, a deity or a person.
    python3 art/studio/foes.py [name-filter]
"""
import json, os, sys, math
from multiprocessing import Pool
from painterly import *
import kit
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); OUT = f"{ROOT}/game/assets/environment/foes"
ASH = [(14, 14, 18), (44, 44, 52), (92, 90, 98), (156, 150, 152)]; EYE = (206, 236, 240)


def eye(a, x, y, r): kit.halo_glow(a, x, y, r * 4.4, EYE, .55); a.dot(x, y, r, EYE); a.dot(x, y, r * .5, (255, 255, 255))


def worn(a, pts, seed=0):
    """What is left of a pattern: a few pale dots, half rubbed away."""
    r = np.random.default_rng(seed); S = resample(spline(pts, False), 15); [a.dot(x, y, 3.2 * r.uniform(.5, 1), (150, 146, 150), r.uniform(.15, .75)) for x, y in S]


def frames(n, w, h, f):
    a = Art(w * n, h)
    for k in range(n): a.over(f(k), k * w, 0)
    return a


def husk(k):
    """A low creeper of dead roots. 0 1 2 walking, 3 drawn back, 4 lunging."""
    L = Layer(300, 220); s = [(0, 14, -10), (10, 0, 10), (-12, -12, 0), (24, 22, 26), (-34, -28, -40)][k]; up = [0, -4, 2, 10, -16][k]; fw = [0, 0, 0, -26, 34][k]
    for j, (x, d) in enumerate(((78, s[0]), (120, s[1]), (166, s[2]), (206, s[0]))): L.tube([(x + fw * .4, 120 + up), (x - 26 + d, 150), (x - 8 + d * 1.5, 206)], [26, 16, 6], ASH, 10 + j, 7, 0, plates=.9)
    L.tube([(34, 150 + up * .5), (70 + fw * .3, 104 + up), (140 + fw * .6, 84 + up), (204 + fw, 104 + up), (238 + fw, 132 + up)], [16, 56, 78, 62, 26], ASH, 20, 12, 0, plates=1.1)
    for j, (x, y, q) in enumerate(((96, 78, -.5), (134, 60, -.15), (170, 66, .25))): L.tube([(x + fw * .5, y + up + 16), (x + 16 * q + fw * .5, y - 24 + up), (x + 44 * q + fw * .4, y - 46 + up)], [18, 11, 3], ASH, 30 + j, 5, 0, plates=.8)
    a = L.brushed(length=16, width=4.5); worn(a, [(76 + fw * .3, 112 + up), (140 + fw * .6, 98 + up), (196 + fw, 112 + up)], k); eye(a, 206 + fw, 112 + up, 6.4); eye(a, 224 + fw, 120 + up, 4.4); return a


def moth(k):
    a = Art(200, 170); w = [-52, -8, 40][k]
    for q, m in ((1, .62), (-1, 1)):
        for (x, y, z) in ((58, 1, 1), (44, -.4, .7)):
            P = spline([(100, 86), (100 + q * x * .7, 86 + w * y * .8 - 16 * z), (100 + q * (x + 24), 86 + w * y - 4), (100 + q * (x + 6), 100 + w * y * .6 + 12 * z), (100 + q * 14, 98)]); c = ramp(np.array(.42 * m + .1), *ASH); a.fill(P, c); [a.brush(np.array([[100 + q * 6, 90], P[j]]), [2, 1], ramp(np.array(.16), *ASH), .8) for j in range(8, len(P) - 8, 7)]; a.line(P, (16, 16, 20), 2.6, closed=True); a.dot(100 + q * (x + 2), 88 + w * y * .72, 7 * z, (164, 160, 160), .75); a.dot(100 + q * (x + 2), 88 + w * y * .72, 3.4 * z, (22, 22, 28))
    a.brush(np.array([[100, 70], [102, 96], [98, 124]]), [15, 20, 5], ramp(np.array(.35), *ASH)); [a.brush(spline([(102, 72), (102 + q * 10, 56), (102 + q * 26, 50)], False), [3, 2, 1], (40, 40, 48)) for q in (-1, 1)]; eye(a, 96, 72, 3.6); eye(a, 108, 72, 3.6); return a


def pike(k):
    L = Layer(280, 130); b = (-14, 0, 14)[k]; L.tube([(14, 64 + b * 1.6), (70, 66 + b * .3), (150, 62), (222, 64), (266, 70)], [4, 34, 50, 38, 8], ASH, 40, 9, 0, plates=1)
    for x, q in ((90, -1), (130, -1), (168, -1), (120, 1)): L.tube([(x, 62 + q * 14), (x - 14, 62 + q * 34), (x - 32, 62 + q * 48)], [14, 8, 2], ASH, 50 + x, 5, 0, plates=.8)
    L.tube([(24, 64 + b * 1.4), (8, 38 + b * 2)], [14, 3], ASH, 61, 4, 0); L.tube([(24, 66 + b * 1.4), (6, 96 + b * 2)], [14, 3], ASH, 62, 4, 0)
    a = L.brushed(length=15, width=4); worn(a, [(70, 62), (140, 54), (210, 62)], k); a.brush(spline([(264, 74), (236, 80), (212, 76)], False), [2, 4, 1], (10, 10, 12)); eye(a, 224, 56, 5); return a


def choked():
    """The Choked Root, grown over the river's stone. Body, heart (shut and open) and one arm, moved by the game."""
    L = Layer(760, 640)
    for j, (x0, x1, x2, w) in enumerate(((60, 130, 250, 60), (700, 630, 500, 62), (180, 210, 300, 78), (580, 560, 450, 78), (330, 340, 360, 92), (450, 440, 410, 92))): L.tube([(x0, 636), (x1, 470), (x2, 330), (380, 210)], [w * .7, w, w * 1.05, w * .8], ASH, 70 + j, 13, 0, plates=1.1)
    L.tube([(214, 320), (300, 226), (384, 196), (470, 226), (552, 322)], [60, 130, 176, 134, 60], ASH, 80, 16, 0, plates=1.2)
    for j, (x, y, tx, ty) in enumerate(((290, 170, 210, 60), (350, 130, 330, 14), (430, 134, 470, 22), (490, 180, 580, 76), (250, 240, 140, 160), (520, 246, 640, 176))): L.tube([(x, y + 40), ((x + tx) / 2, (y + ty) / 2 + 6), (tx, ty)], [40, 24, 4], ASH, 90 + j, 8, 0, plates=1)
    a = L.brushed(length=26, width=6.5); [worn(a, p, j) for j, p in enumerate(([(230, 330), (380, 262), (530, 330)], [(210, 470), (260, 380), (300, 330)], [(550, 480), (510, 380), (470, 330)]))]
    for x, y, r in ((322, 226, 9), (438, 226, 9), (352, 200, 5), (408, 200, 5)): eye(a, x, y, r)
    shut, open_ = Art(300, 260), Art(300, 260); M = Layer(300, 260)
    for j in range(5): M.tube([(60 + j * 42, 250), (90 + j * 28, 130), (54 + j * 48, 14)], [16, 36, 12], ASH, 120 + j, 8, 0, plates=1)
    shut.over(M.brushed(length=18, width=5)); kit.halo_glow(open_, 150, 130, 126, (255, 150, 60), .9); kit.halo_glow(open_, 150, 130, 70, (255, 226, 150), 1)
    for r, n, c in ((62, 22, (96, 226, 214)), (44, 16, (240, 250, 226)), (26, 10, (255, 196, 90))): [open_.dot(150 + r * math.cos(t * 6.283 / n), 130 + r * .92 * math.sin(t * 6.283 / n), 5.4, c) for t in range(n)]
    open_.dot(150, 130, 13, (255, 246, 214)); A = Layer(230, 560); A.tube([(116, 14), (150, 150), (96, 300), (124, 430), (112, 544)], [46, 62, 56, 66, 26], ASH, 130, 12, 0, plates=1.1)
    for j, (x, y, q) in enumerate(((140, 160, 1), (96, 290, -1), (130, 380, 1), (104, 450, -1))): A.tube([(x, y), (x + q * 40, y + 26), (x + q * 74, y + 22)], [22, 13, 3], ASH, 140 + j, 6, 0, plates=.9)
    return {"choked": a, "heart_shut": shut, "heart_open": open_, "choked_arm": A.brushed(length=22, width=5.5)}


def thorn(): L = Layer(80, 210); L.tube([(40, 6), (44, 90), (38, 204)], [30, 24, 2], ASH, 150, 7, 0, plates=1); return L.brushed(length=16, width=4)


def slash():
    """The path of the staff's head: a crescent of light with dots riding in it."""
    a = Art(420, 420); t = np.linspace(-2.25, .95, 60); q = np.sin(np.linspace(0, math.pi, 60)) ** .7
    for r0, w, c, al in ((168, 74, (255, 150, 60), .35), (172, 50, (255, 206, 120), .7), (180, 22, (255, 246, 220), 1)): S = np.c_[210 + r0 * np.cos(t), 210 + r0 * np.sin(t)]; a.fill(np.r_[np.c_[210 + (r0 + w * .5 * q) * np.cos(t), 210 + (r0 + w * .5 * q) * np.sin(t)], np.c_[210 + (r0 - w * .6 * q) * np.cos(t), 210 + (r0 - w * .6 * q) * np.sin(t)][::-1]], c, al)
    for k in range(6, 56, 5): a.dot(210 + 150 * math.cos(t[k]), 210 + 150 * math.sin(t[k]), 4.4, (255, 250, 232))
    return a


def butterfly(k):
    a = Art(90, 80); s = (1, .55, .2)[k]
    for q in (-1, 1):
        for y, z, c in ((-14, 1, (226, 118, 48)), (14, .72, (40, 118, 118))): P = spline([(45, 40), (45 + q * 22 * s, 40 + y * 1.5), (45 + q * 38 * s * z, 40 + y), (45 + q * 24 * s, 40 + y * .2)]); a.fill(P, c); a.line(P, kit.INK, 2, closed=True); a.dot(45 + q * 25 * s * z, 40 + y * .9, 3.6 * z, kit.CREAM)
    a.brush(np.array([[45, 26], [45, 56]]), [4, 3], kit.INK); return a


def bark():
    """A strip of dead bark that repeats end to end: the Watcher's limbs are drawn with it (game/src/watcher.gd)."""
    L = Layer(1100, 150); L.tube([(-200, 75), (500, 75), (1300, 75)], [126, 130, 126], [(34, 20, 15), (70, 43, 30), (112, 72, 48), (176, 126, 80)], 9, 11, .10, plates=.8, wobble=0); a = L.brushed(length=30, width=6)
    p, q, f = a.px[14:136, 300:812].astype(np.float32), a.px[14:136, 812:940].astype(np.float32), np.linspace(0, 1, 128)[None, :, None]; p[:, :128] = q * (1 - f) + p[:, :128] * f; b = Art(512, 122); b.px[:] = p.astype(np.uint8); return b


JOBS = {"bark": bark, "husk": lambda: frames(5, 300, 220, husk), "moth": lambda: frames(3, 200, 170, moth), "pike": lambda: frames(3, 280, 130, pike), "choked": choked, "thorn": thorn, "slash": slash, "butterfly": lambda: frames(3, 90, 80, butterfly)}


def run(n):
    r = JOBS[n](); r = r if isinstance(r, dict) else {n: r}; [a.save(f"{OUT}/{k}.webp", quality=90) for k, a in r.items()]; return list(r)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); w = sys.argv[1] if len(sys.argv) > 1 else ""
    with Pool(4) as p: print(sum(p.map(run, [j for j in JOBS if w in j]), []))
