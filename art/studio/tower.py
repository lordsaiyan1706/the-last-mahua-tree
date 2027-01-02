"""
The tower in Chapter 5 (0.95), and the settlement seen from its top, as it is now and as it was. Earth walls and timber, as the homes of the opening: no bricks.
It is this game's own place; what the tower was for is not said, and it is no shrine.       python3 art/studio/tower.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
from PIL import Image, ImageFilter
from chapter5 import *
import village as V
OUT = f"{ROOT}/game/assets/environment/tower"; RG = np.random.default_rng
WARM, PALE = (204, 140, 84), (126, 96, 76); WOOD, DRY = (134, 82, 46), (92, 76, 62)


def of(a): return Image.fromarray(a.px.astype(np.uint8), "RGBa").convert("RGBA")
def into(a, im): q = np.array(im.convert("RGBA")).astype(float); q[..., :3] *= q[..., 3:4] / 255.0; a.px[:] = q.astype(np.uint8); return a
def beam(a, x0, y0, x1, y1, w, c, seed, worn=0.0):
    r = RG(seed); S_ = np.linspace((x0, y0), (x1, y1), 9); S_[1:-1] += r.normal(0, 1.5 + 5 * worn, (7, 2)); a.brush(S_, [w] * 9, tuple(np.array(c) * .62)); a.brush(S_ - (w * .05, w * .10), [w * .80] * 9, c)
    d = np.array([x1 - x0, y1 - y0], float); d /= max(1, np.hypot(*d)); n = np.array([-d[1], d[0]])
    for q in range(5): o = (q - 2) * w * .17; a.brush(S_[q % 2:9 - q % 2] + n * o, [1.6, 2.6, 1.2], tuple(np.clip(np.array(c) * r.uniform(.6, 1.35), 0, 255)), .7)


def gone(a, seed, holes, soft=10):
    """Eats holes with ragged edges into what is painted: where the wall has come down."""
    h, w = a.h, a.w; Y, X = np.mgrid[0:h, 0:w].astype(float); k = np.ones((h, w)); n = noise(X / 34, Y / 34, seed) * .6 + noise(X / 11, Y / 11, seed + 1) * .4
    for x, y, rx, ry in holes: k = np.minimum(k, np.clip((np.hypot((X - x) / rx, (Y - y) / ry) - 1 + (n - .5) * .7) * min(rx, ry) / soft, 0, 1))
    a.px[:] = (a.px * k[..., None]).astype(np.uint8); return k


def room(k, then):
    """What stands behind her in a storey: 680 x 900, the floor at y = 890. Two windows, a shelf, bands of the settlement's own marks; now the plaster is off and the forest looks in."""
    w, h = 680, 900; a = Art(w, h); c = WARM if then else PALE; r = RG(k); P = [(0, 0), (w, 0), (w, h), (0, h)]; V.plaster(a, P, c, 5 + k, 1.0)
    for x in (12, 226, 454, 668): beam(a, x, -10, x + r.normal(0, 3), h + 10, 24, WOOD if then else DRY, 40 + k + x, 0 if then else .6)
    band = lambda y, q, al: marks(a, 30, 650, y, q, (246, 222, 178), al, 1.15)
    band(h - 74, k, .95 if then else .30); band(150, k + 1, .95 if then else .34)
    if then:
        g = h - 104
        if k == 0: V.tree(a, 340, g, 250, V.GERU, V.LEAFG, 1); V.deer(a, 130, g, .84, V.GERU, V.WHITE, "dots", False, 1); V.deer(a, 556, g, .84, V.SOOT, V.WHITE, "dash", True, 2)
        elif k == 1: [V.bird(a, x, y, .72, (V.INDIGO, V.GERU, V.TEAL)[q % 3], V.RAMRAJ, q % 2 == 1, True, q) for q, (x, y) in enumerate(((120, g - 40), (340, g - 120), (560, g - 50), (230, g - 250), (460, g - 260)))]
        else: [V.fish(a, x, y, .8, (V.TEAL, V.INDIGO, V.GERU)[q % 3], V.WHITE, q % 2 == 1, q) for q, (x, y) in enumerate(((120, g - 60), (560, g - 80), (340, g - 190)))]
    wins = ((118, 300), (560, 300)) if k != 1 else ((340, 330),)
    for x, y in wins:
        W_ = np.array([(x - 46, y + 74), (x - 44, y - 44), (x + 45, y - 46), (x + 46, y + 74)], float)
        a.fill(W_, (255, 224, 150) if then else (78, 116, 110)); a.line(W_, (92, 52, 32) if then else (60, 48, 42), 9, closed=True)
        for q in (-22, 0, 22): a.brush(np.array([(x + q, y - 44), (x + q, y + 72)]), [6, 6], (112, 66, 38) if then else (64, 54, 46))
        beam(a, x - 62, y - 50, x + 62, y - 50, 17, WOOD if then else DRY, int(x) + k, 0 if then else .5)
        if then: a.fill(np.array([(x - 58, y + 74), (x + 58, y + 74), (x + 52, y + 92), (x - 52, y + 92)]), (170, 108, 62))
    V.shade(a, P, .62 if then else .5, .34 if then else .10, (40, 18, 10) if then else (20, 22, 26))
    if not then:
        gone(a, 7 + k, [((150, 560, 190, 210), (470, 640, 150, 170), (600, 120, 150, 130))[q] for q in range(3)] if k == 0 else ([(450, 560, 230, 250), (110, 180, 150, 170)] if k == 1 else [(200, 300, 260, 330), (560, 640, 170, 210), (520, 90, 260, 150)]))
        for q in range(5): x = r.uniform(40, 640); wild.spray(a, [(x, 0), (x + r.normal(0, 30), 160), (x + r.normal(0, 50), r.uniform(260, 520))], 6, 26, wild.LEAF_, q + k, 0, 9)
        for q in range(26): x, y = r.uniform(20, 660), r.uniform(40, 860); a.brush(spline([(x, y), (x + r.normal(0, 22), y + 30), (x + r.normal(0, 40), y + r.uniform(60, 120))], False), [1, 3, 1], (54, 40, 34), .8) if of(a).getpixel((int(x), int(y)))[3] > 200 else None
    return a, {}


def side(then):
    """A wall seen from its end: 130 x 900."""
    w, h = 130, 900; a = Art(w, h); c = (176, 112, 66) if then else (112, 84, 66); P = [(14, 0), (116, 0), (118, h), (12, h)]; V.plaster(a, P, c, 31, 1.2); beam(a, 24, -10, 24, h + 10, 26, WOOD if then else DRY, 3, 0 if then else .7); beam(a, 106, -10, 106, h + 10, 26, WOOD if then else DRY, 4, 0 if then else .7)
    for y in range(60, h, 190): beam(a, 10, y, 120, y, 22, WOOD if then else DRY, y, 0 if then else .5); marks(a, 42, 90, y + 88, y // 190, al=.9 if then else .3, s=.9)
    if not then: [wild.leaves(a, x, y, 40, 40, 40, 18, wild.LEAF_, q) for q, (x, y) in enumerate(((20, 140), (112, 420), (20, 700)))]; wild.creeper(a, resample(spline([(70, h), (40, h - 260), (86, h - 520), (52, 20)], False), 10), 3, 40, 16)
    return a, {}


def boards(then):
    """A floor: beams with boards on them, 680 x 90, its top at y = 16."""
    a = Art(680, 90); c = WOOD if then else DRY
    for x in range(18, 680, 74): a.fill(spline([(x - 15, 34, 1), (x + 15, 34, 1), (x + 15, 64, 1), (x - 15, 64, 1)]), tuple(np.array(c) * .66)); a.dot(x, 49, 7, tuple(np.array(c) * 1.1))
    beam(a, -6, 26, 686, 26, 26, c, 8, 0 if then else .3)
    if then: [a.dot(x, 26, 3, (236, 206, 140)) for x in range(20, 670, 26)]
    else: [wild.leaves(a, x, 18, 60, 8, 24, 13, wild.LEAF_, x) for x in (90, 300, 540)]; [blades(a, x, 18, 16, 4, x) for x in range(30, 660, 70)]
    return a, dict(top=16)


def step_(k):
    """0 a wooden step of then, 190 wide. 1 a stone that has always stuck out of the wall, 170."""
    a = Art(230, 130)
    if k == 0: beam(a, 46, 104, 92, 36, 15, WOOD, 2); beam(a, 184, 104, 138, 36, 15, WOOD, 3); beam(a, 16, 28, 214, 28, 30, (176, 112, 62), 1); a.brush(np.array([(14, 17), (114, 16), (216, 17)]), [6, 8, 6], (255, 222, 150)); a.brush(np.array([(14, 44), (216, 44)]), [5, 5], (62, 34, 22)); [a.dot(x, 30, 3.6, (250, 234, 190)) for x in range(30, 210, 18)]
    else: block(a, 24, 18, 184, 46, 3, (150, 124, 104), .6); block(a, 50, 62, 118, 34, 5, (132, 108, 92), .7); wild.leaves(a, 110, 20, 70, 8, 22, 12, wild.LEAF_, 2)
    return a, dict(top=20 if k else 15)


def hoist(then):
    """The platform that went up and down in the tower: 220 wide. Top of its boards at y = 300."""
    a = Art(260, 360); c = WOOD if then else DRY; rope = (196, 152, 96) if then else (96, 88, 70)
    for x in (34, 226): a.brush(spline([(130, 8), ((x + 130) / 2, 110), (x, 296)], False), [6, 6, 6], tuple(np.array(rope) * .55)); a.brush(spline([(130, 8), ((x + 130) / 2, 110), (x, 296)], False), [3.4] * 3, rope)
    beam(a, 20, 312, 240, 312, 28, c, 4, 0 if then else .5); beam(a, 30, 336, 230, 336, 18, tuple(np.array(c) * .8), 5, 0)
    if then: [a.dot(x, 312, 3.2, (244, 224, 170)) for x in range(34, 230, 18)]
    else: wild.leaves(a, 130, 304, 100, 10, 46, 15, wild.LEAF_, 4); [wild.spray(a, [(x, 330), (x + 4, 346), (x - 6, 358)], 4, 16, wild.LEAF_, x, 0, 7) for x in (50, 110, 200)]
    return a, dict(top=300)


def parapet(then):
    """The edge of the top, behind her: 540 x 190, its foot at y = 180. It is lower at its right end, where the stair came up."""
    w, h = 540, 190; a = Art(w, h); g = 180; c = WARM if then else PALE; V.plaster(a, spline([(10, g, 1), (10, 84, 1), (30, 64), (200, 56), (380, 62), (470, 70), (506, 96), (526, 150), (530, g, 1)]), c, 61)
    marks(a, 30, 486, 128, 1, al=.95 if then else .3, s=1.2)
    if not then: gone(a, 3, [(250, 40, 110, 80), (420, 80, 70, 90)]); [wild.leaves(a, x, 110, 70, 40, 50, 17, wild.LEAF_, x) for x in (110, 340, 470)]
    return a, dict(foot=g)


# ------------------------------------------------------------------ the whole place, from above
VW, VH, HZ = 2600, 1200, 400
ROWS = ((452, .085, 9), (520, .115, 8), (606, .155, 7), (716, .21, 6), (856, .285, 5), (1030, .37, 4))
def places():
    """Where the houses stand: (x, y, scale, which, flip). The same now and then."""
    r = RG(12); out = []
    for j, (y, s, n) in enumerate(ROWS):
        for i in range(n):
            x = (i + .5 + (.28 if j % 2 else -.05)) * VW / n + r.normal(0, 40)
            if j > 2 and abs(x - VW / 2) < 300 + 40 * j: continue                            # the tower itself stands there
            if 1640 < x < 2080 and j in (2, 3): continue                                    # and there the water
            out.append((x, y + r.normal(0, 10), s * r.uniform(.9, 1.1), int(r.integers(3)), bool(r.random() < .5)))
    return out


def tree_(a, x, y, s, then, seed):
    r = RG(seed); c = ((44, 62, 30), (96, 124, 46), (206, 196, 84)) if then else ((20, 40, 36), (44, 78, 60), (104, 136, 92)); a.brush(spline([(x, y), (x + r.normal(0, 5) * s, y - 40 * s), (x + r.normal(0, 9) * s, y - 92 * s)], False), [17 * s, 12 * s, 8 * s], (62, 40, 28) if then else (36, 36, 34))
    for q in range(46): u, v = r.normal(0, 1), r.normal(0, 1); X, Y = x + u * 36 * s, y - 120 * s + v * 27 * s; t = np.clip(.5 - .32 * v + .2 * u, 0, 1); k = mix(c[0], c[1], t * 2) if t < .5 else mix(c[1], c[2], t * 2 - 1); a.brush(np.array([(X - 15 * s, Y + 5 * s), (X, Y), (X + 14 * s, Y + 6 * s)]), [8 * s, 20 * s, 7 * s], k, .92)


def view(then):
    w, h = VW, VH; a = Art(w, h); r = RG(77); Y = np.linspace(0, 1, h)[:, None, None]; sky = ((150, 122, 104), (232, 168, 100), (255, 226, 150)) if then else ((40, 62, 72), (82, 112, 110), (150, 168, 146))
    t = np.clip(np.arange(h) / HZ, 0, 1)[:, None]; col = np.where(t < .6, np.array(sky[0]) * (1 - t / .6) + np.array(sky[1]) * (t / .6), np.array(sky[1]) * (1 - (t - .6) / .4) + np.array(sky[2]) * ((t - .6) / .4)); a.px[..., :3] = np.repeat(col[:, None], w, 1).astype(np.uint8); a.px[..., 3] = 255
    for q in range(900): x, y = r.uniform(0, w), r.uniform(0, HZ + 20); k = col[int(min(h - 1, y))] * r.uniform(.93, 1.08); L_ = r.uniform(40, 130); a.brush(np.array([(x - L_, y + r.normal(0, 5)), (x, y), (x + L_, y + r.normal(0, 5))]), [3, 15, 3], tuple(np.clip(k, 0, 255)), .5)
    for j, (y0, amp, c) in enumerate(((330, 60, (184, 138, 104) if then else (98, 122, 118)), (372, 42, (168, 126, 74) if then else (72, 100, 94)), (410, 26, (140, 122, 56) if then else (52, 82, 74)))):
        X = np.arange(-40, w + 41, 40); T_ = y0 - amp * (noise(X / 330 + 9 * j, X * 0.0, 5 + j) * 1.6) ; a.fill(np.r_[np.c_[X, T_], [[w + 40, h], [-40, h]]], c)
        for q in range(420): x = r.uniform(0, w); y = float(np.interp(x, X, T_)) + abs(r.normal(0, 24)); a.brush(np.array([(x - 20, y + 4), (x, y), (x + 20, y + 5)]), [3, 9, 3], tuple(np.clip(np.array(c) * r.uniform(.82, 1.2), 0, 255)), .6)
    # the ground of the valley
    near, far_ = ((166, 100, 50), (206, 160, 76)) if then else ((30, 46, 38), (58, 88, 72))
    for q in range(7200):
        y = HZ + 14 + (h - HZ) * r.random() ** 1.35; d = (y - HZ) / (h - HZ); x = r.uniform(-20, w + 20); g_ = noise(np.array([[x / 210]]), np.array([[y / 60]]), 4)[0, 0]; c = np.array(mix(far_, near, d)) * (.80 + .42 * g_) * r.uniform(.90, 1.1)
        if then and g_ > .58: c = c * .6 + np.array((128, 136, 50)) * .4                   # a green plot between
        L_ = 16 + 62 * d; a.brush(np.array([(x - L_, y + 3), (x, y), (x + L_, y + 2)]), [3 + 4 * d, 9 + 17 * d, 3 + 4 * d], tuple(np.clip(c, 0, 255)), .9)
    paths = ([(1300, h), (1240, 900), (1000, 760), (1120, 640), (980, 540), (1060, 450), (1010, HZ + 16)], [(1240, 900), (1520, 800), (1600, 650), (1820, 590), (1760, 500), (1900, HZ + 20)], [(1000, 760), (620, 800), (300, 700), (420, 580), (240, 500)], [(1520, 800), (2100, 830), (2440, 720), (2280, 580), (2420, 470)])
    for P in paths: S_ = spline(P, False); W_ = 3 + 46 * np.clip((S_[:, 1] - HZ) / (h - HZ), 0, 1) ** 1.1; a.brush(S_, list(W_), (214, 166, 102) if then else (66, 84, 66), .95 if then else .35); a.brush(S_ + (0, 2), list(W_ * .45), (236, 196, 132) if then else (78, 96, 76), .7 if then else .3)
    # the tank: full then, a dry hollow now
    O = spline([(1660, 612), (2030, 612), (2100, 690), (1640, 690)]); a.fill(spline([(1640, 604), (2050, 604), (2126, 700), (1612, 700)]), (168, 116, 74) if then else (64, 66, 54)); a.fill(O, (62, 128, 128) if then else (40, 48, 40))
    if then: [a.brush(np.array([(x - 40, y), (x, y - 1), (x + 40, y)]), [1, 4, 1], ((255, 226, 150), (120, 184, 172))[q % 2], .75) for q, (x, y) in enumerate(zip(r.uniform(1700, 2040, 34), r.uniform(618, 686, 34)))]
    return a, r


def houses(a, then):
    """The same homes: painted and whole, or what the forest has left."""
    im = of(a); r = RG(5); H = []
    for k in range(3):
        if then: q = V.house(k)[0]; b = of(q[f"house_{k}"]); b.alpha_composite(of(q[f"house_{k}_art"])); g = b.height - 36
        else: b = Image.open(f"{ROOT}/game/assets/environment/chapter5/hut_{k % 2}.webp").convert("RGBA"); g = 596; z = np.array(b).astype(float); z[..., :3] = z[..., :3] * .62 + np.array((34, 58, 52)) * .45; b = Image.fromarray(np.clip(z, 0, 255).astype(np.uint8), "RGBA")
        H.append((b, g))
    far_ = (214, 176, 104) if then else (74, 104, 96)
    for n, (x, y, s, k, f) in enumerate(sorted(places(), key=lambda q: q[1])):
        b, g = H[k]; z = s * (1 if then else 1.12); b = b.resize((int(b.width * z), int(b.height * z)), Image.LANCZOS); b = b.transpose(Image.FLIP_LEFT_RIGHT) if f else b; d = np.clip(1 - (y - HZ) / 520, 0, .62); q = np.array(b).astype(float); q[..., :3] = q[..., :3] * (1 - d) + np.array(far_) * d; b = Image.fromarray(q.astype(np.uint8), "RGBA")
        t = Art(VW, 700); y_ = 600; s_ = s * 3.0; side_ = ((-1, .62), (1, .66)) if then else ((-1, .36), (1, .40), (-1, .8), (1, .9), (0, .1))
        for m, (u, v) in enumerate(side_):
            if then and (n + m) % 3 == 0: continue
            tree_(t, x + u * v * H[k][0].width * s * 1.0, y_ - (4 if m < 2 else 0), s_ * (1.0 if then else r.uniform(.9, 1.5)), then, n * 9 + m)
        tr = np.array(of(t)).astype(float); tr[..., :3] = tr[..., :3] * (1 - d * .8) + np.array(far_) * d * .8; tr = Image.fromarray(tr.astype(np.uint8), "RGBA"); full = Image.new("RGBA", im.size); full.paste(tr, (0, int(y - y_))); house_ = Image.new("RGBA", im.size); house_.paste(b, (int(x - b.width / 2), int(y - g * z)))
        for L_ in ((full, house_) if then else (house_, full)): im.alpha_composite(L_)
    return im


def scene_(then):
    a, r = view(then); im = houses(a, then); a = into(Art(VW, VH), im)
    if not then:                                                                            # mist lies between the roofs
        Y, X = np.mgrid[0:VH, 0:VW].astype(float); m = np.clip((noise(X / 420, Y / 70, 8) - .42) * 2.2, 0, 1) * np.clip((Y - HZ + 40) / 120, 0, 1) * np.clip((980 - Y) / 300, 0, 1) * .46; a.px[..., :3] = (a.px[..., :3] * (1 - m[..., None]) + np.array((128, 156, 144)) * m[..., None]).astype(np.uint8)
    Y, X = np.mgrid[0:VH, 0:VW].astype(float); s_ = lambda v: np.clip(v, 0, 1) ** 2 * (3 - 2 * np.clip(v, 0, 1)); n = noise(X / 150, Y / 150, 2) * 70; f = s_((X - n) / 260) * s_((VW - X - n) / 260) * s_((Y - n * .4) / 170) * s_((VH - Y - n) / 190); a.px[:] = (a.px * f[..., None]).astype(np.uint8)
    return a, {}


JOBS = {**{f"tw_room_{k}_{t}": (room, k, t == "then") for k in range(3) for t in ("then", "now")}, **{f"tw_{n}_{t}": (fn, t == "then") for n, fn in (("side", side), ("boards", boards), ("hoist", hoist), ("edge", parapet), ("view", scene_)) for t in ("then", "now")}, "tw_step": (step_, 0), "tw_stone": (step_, 1)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=86); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
