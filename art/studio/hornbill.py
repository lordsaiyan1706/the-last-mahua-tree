"""
The hornbill family of "The Hornbill Tree" (0.90): a Malabar pied hornbill, as it lives in the forests of central India: black, white below, a great pale bill with a casque.
The mahua lets its flowers fall in the weeks in which hornbills nest; the hen walls herself into a hollow tree and he brings her everything she eats. The marks on the wings are ours and mean nothing.
Parts to be moved by the game (game/src/hornbill.gd, chick.gd). He looks to the right.
    python3 art/studio/hornbill.py [look]
"""
import json, math, os, sys
from gouache import *
import kit
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../game/assets/environment/nest")); RG = np.random.default_rng
COAT, SHEEN, SNOW, BILL, BONE, AMBER, SKIN = (50, 40, 44), (84, 66, 66), (238, 226, 200), (232, 184, 92), (250, 226, 164), (206, 84, 34), (214, 190, 178)
CREAM_, RUST_, GOLDEN = (246, 232, 196), (196, 74, 40), (232, 170, 66)


def dots(a, P, gap, r, c, seed=0, al=.92):
    R = RG(seed)
    for i, (x, y) in enumerate(resample(spline(P, False), gap)): a.dot(x + R.normal(0, .5), y + R.normal(0, .5), r * R.uniform(.82, 1.12), c, al)


def dash(a, P, gap, l, w, c, seed=0):
    s = resample(spline(P, False), gap); n = normals(s); R = RG(seed)
    for (x, y), (nx, ny) in list(zip(s, n))[1:-1]: a.brush(np.array([(x - nx * l / 2, y - ny * l / 2), (x + nx * l / 2, y + ny * l / 2)]), [w * .6, w * R.uniform(.8, 1.1), w * .5], c, .9)


def body():
    """Without head, wings and tail. Hung by its middle (400, 200)."""
    a = Art(800, 420); B = spline([(150, 196), (230, 128), (360, 100), (500, 104), (600, 140), (660, 196), (640, 236), (560, 282), (430, 312), (290, 296), (190, 246)])
    gouache(a, B, COAT, 60, seed=1, along=-4, size=1.3)
    gouache(a, spline([(196, 244), (300, 258), (430, 262), (540, 240), (600, 250), (540, 292), (430, 318), (290, 302), (210, 268)]), SNOW, 30, seed=2, along=-6, size=1.1, contour=0)
    for i in range(26): x = 210 + i * 14.5; y = 250 + 12 * math.sin(i * 1.3); a.brush(np.array([(x + 12, y - 6), (x - 8, y + 13)]), [7, 2], COAT if i % 2 else SHEEN, .85)
    for k, (dy, c) in enumerate(((0, CREAM_), (22, GOLDEN))): dots(a, [(232, 168 + dy), (360, 134 + dy), (500, 138 + dy), (600, 172 + dy)], 17, 4.4 - k, c, k)
    for x0, x1, y in ((350, 322, 306), (420, 396, 310)):                                          # feet, drawn up
        a.brush(np.array([(x0, y), ((x0 + x1) / 2 - 14, y + 26), (x1 - 46, y + 34)]), [22, 15, 9], (92, 74, 70)); [a.brush(np.array([(x1 - 44, y + 33), (x1 - 76, y + 28 + q * 10), (x1 - 92, y + 38 + q * 10)]), [9, 7, 2], (70, 54, 52)) for q in range(3)]
    return a, dict(hold=[400, 200])


def tail():
    """Long, black in the middle, white at both edges. From (460, 110) to the left."""
    a = Art(480, 220)
    for i, (y, c) in enumerate(((34, SNOW), (186, SNOW), (62, SNOW), (160, SNOW), (88, COAT), (136, COAT), (112, COAT))):
        gouache(a, spline([(466, 96 + i), (300, 110 + (y - 110) * .62 - 17), (90, y - 15), (26, y - 3, 1), (40, y + 14), (110, y + 17), (300, 110 + (y - 110) * .62 + 17), (466, 126)]), c, 12, seed=20 + i, along=3, rim=.5)
        a.brush(np.array([(440, 111 + (y - 110) * .1), (240, 110 + (y - 110) * .7), (48, y)]), [1, 2.4, 1], (126, 104, 92) if c == SNOW else (22, 16, 18), .7)
    dots(a, [(420, 112), (240, 112), (70, 112)], 16, 3.2, CREAM_); return a, dict(hold=[452, 112])


def wing(near):
    """Spread, laid out upwards from the shoulder (190, 850): arm, covers, eleven long feathers. The game bends it."""
    w, h = 620, 900; a = Art(w, h); c0 = COAT if near else (40, 31, 34); tips = []
    for i in range(11):
        t = i / 10; ang = math.radians(-96 + 128 * t ** 1.05); base = np.array([190 + 34 * t, 590 + 190 * t]) if i > 3 else np.array([196 + 6 * i, 430 + 52 * i]); L = 420 - 190 * t ** 1.5; d = np.array([math.cos(ang), math.sin(ang)]); n = np.array([-d[1], d[0]]); W_ = 40 + 7 * math.sin(t * 3)
        P = spline([tuple(base - n * W_ * .4), tuple(base + d * L * .5 - n * W_ * .9), tuple(base + d * L * .92 - n * W_ * .62), (*(base + d * L), 1), tuple(base + d * L * .9 + n * W_ * .52), tuple(base + d * L * .45 + n * W_ * .72), tuple(base + n * W_ * .4)]); tips.append((P, base, d, L, n, W_, i))
    for P, base, d, L, n, W_, i in tips[::-1]:
        gouache(a, P, c0 if i % 2 else tuple(int(v * 1.14) for v in c0), 13, seed=40 + i, along=math.degrees(math.atan2(d[1], d[0])), size=1.2, rim=.75 if near else .35)
        tip = spline([tuple(base + d * L * .80 - n * W_ * .66), tuple(base + d * L * .94 - n * W_ * .5), (*(base + d * L * .995), 1), tuple(base + d * L * .92 + n * W_ * .46), tuple(base + d * L * .80 + n * W_ * .56), tuple(base + d * L * .845)])
        gouache(a, tip, SNOW if near else (190, 176, 160), 9, seed=60 + i, along=math.degrees(math.atan2(d[1], d[0])), contour=1.6, rim=.3)
        a.brush(np.array([base, base + d * L * .96]), [3.4, 1.4], (22, 15, 17), .8)
        dots(a, [tuple(base + d * L * .28 + n * W_ * .34), tuple(base + d * L * .74 + n * W_ * .34)], 15, 3.0, CREAM_ if near else (170, 150, 130), i)
    arm = spline([(140, 872), (150, 760), (150, 620), (160, 480), (176, 392), (206, 384), (236, 470), (262, 600), (296, 720), (300, 812), (232, 884)]); gouache(a, arm, c0, 34, seed=80, along=80, size=1.2)
    for k, (c, gap, r) in enumerate(((CREAM_, 17, 4.6), (GOLDEN, 21, 3.6), (CREAM_, 15, 3.0))): dots(a, [(176 + k * 34, 850 - k * 8), (184 + k * 30, 640), (190 + k * 14, 450 + k * 24)], gap, r, c if near else tuple(int(v * .7) for v in c), 90 + k)
    dash(a, [(252, 838), (238, 660), (214, 486)], 22, 20, 4.0, RUST_ if near else (130, 52, 32), 95); return a, dict(hold=[190, 850])


def head(kind):
    """calm, open (a call), closed (eyes shut). Neck at (70, 250). The lower bill is a piece of its own."""
    a = Art(560, 360)
    gouache(a, spline([(20, 300), (44, 210), (100, 130), (170, 96), (232, 110), (262, 156), (246, 206), (190, 236), (140, 290), (90, 340), (40, 336)]), COAT, 40, seed=3, along=-60, size=1.1)
    for i in range(7): x = 60 + i * 15; a.brush(np.array([(x + 24, 138 - i * 7), (x - 4, 128 - i * 8), (x - 26, 138 - i * 8)]), [7, 5, 1], SHEEN if i % 2 else COAT, .9)                     # the crest
    gouache(a, spline([(216, 168), (262, 128), (350, 118), (440, 142), (508, 190), (532, 236, 1), (500, 222), (430, 200), (340, 190), (250, 198)]), BONE, 22, seed=5, along=14, size=1.1)                     # the bill
    gouache(a, spline([(196, 118), (226, 66), (300, 40), (380, 52), (432, 86, 1), (420, 112), (360, 120), (280, 124), (226, 142)]), BILL, 24, seed=6, along=8, size=1.1)                     # its casque
    gouache(a, spline([(352, 52), (396, 62), (432, 86, 1), (416, 106), (376, 98), (346, 78)]), (58, 40, 34), 12, seed=7, contour=0, rim=.3); gouache(a, spline([(206, 122), (232, 80), (252, 84), (246, 118), (224, 140)]), (70, 48, 38), 10, seed=8, contour=0, rim=.2)
    a.brush(spline([(262, 190), (350, 182), (440, 194), (512, 224)], False), [2, 3.4, 3, 1], (120, 72, 38), .8); [a.brush(np.array([(300 + i * 36, 132 + i * 4), (306 + i * 37, 152 + i * 5)]), [1.5, 2.6, 1], (196, 140, 72), .6) for i in range(5)]
    gouache(a, spline([(178, 150), (204, 132), (232, 142), (234, 168), (206, 182), (180, 172)]), SKIN, 8, seed=9, contour=1.4, soft=True)                     # bare skin round his eye
    if kind == "closed": a.brush(spline([(188, 158), (206, 166), (226, 156)], False), [2, 4.4, 2], (40, 26, 26))
    else: a.dot(207, 155, 15, (30, 20, 20)); a.dot(207, 155, 12, AMBER); a.dot(209, 154, 7.4, (20, 12, 12)); a.dot(212, 150, 3, (255, 246, 226)); a.brush(spline([(188, 144), (206, 138), (226, 142)], False), [2, 4, 1.5], (40, 26, 26))
    dots(a, [(60, 250), (96, 176), (150, 130)], 15, 3.6, CREAM_); dots(a, [(84, 272), (118, 204), (164, 176)], 15, 2.8, GOLDEN); return a, dict(hold=[78, 262])


def jaw():
    """Under the head; it turns about (26, 30)."""
    a = Art(340, 90); gouache(a, spline([(10, 22), (60, 14), (170, 22), (262, 48), (306, 76, 1), (240, 66), (140, 50), (50, 50), (16, 42)]), BILL, 12, seed=11, along=10); a.brush(spline([(40, 20), (160, 26), (286, 66)], False), [1, 2.6, 1], (120, 72, 38), .7); return a, dict(hold=[26, 32])


# ------------------------------------------------------------------ the chick: mostly bill, some fluff, no idea

def chick():
    """8 frames of 180 by 190, feet at 168: calm, looks up, calls, blinks; then wings up, wings out, wings down; asleep."""
    s = Art(8 * 180, 190); DOWN = (150, 126, 114); PALE = (206, 184, 158)
    for i in range(8):
        a = Art(180, 190); up = i in (1, 2, 4, 5, 6); wing_ = {4: -1.0, 5: -.15, 6: .8}.get(i); cx, cy = 82, 128
        if wing_ is not None: gouache(a, spline([(cx - 8, cy - 18), (cx - 44, cy - 18 + 44 * wing_), (cx - 66, cy - 4 + 66 * wing_), (cx - 40, cy + 6 + 40 * wing_), (cx - 6, cy + 4)]), tuple(int(v * .8) for v in DOWN), 9, seed=2 + i, size=.6)
        for x in (72, 96): a.brush(np.array([(x, 150), (x - 1, 166)]), [7, 5], (196, 130, 74)); [a.brush(np.array([(x - 1, 165), (x + q * 9 + 3, 169)]), [4.5, 2], (176, 108, 60)) for q in (-1, 0, 1)]
        gouache(a, spline([(44, 130), (54, 100), (84, 88), (114, 100), (122, 130), (108, 154), (78, 160), (52, 150)]), DOWN, 26, seed=4, size=.6, along=70)
        gouache(a, spline([(64, 142), (84, 124), (110, 134), (106, 152), (82, 158)]), PALE, 12, seed=5, size=.5, contour=0, along=70); r = RG(9)
        for q in range(34): t = r.uniform(0, 6.283); x, y = cx + 38 * math.cos(t), 125 + 34 * math.sin(t); a.brush(np.array([(x, y), (x + 9 * math.cos(t + .5), y + 9 * math.sin(t + .5))]), [3.4, .8], mix(DOWN, PALE, r.random()), .9)
        hx, hy = (88, 70) if up else (90, 74); hx, hy = (hx, hy) if i != 7 else (80, 88); tilt = -32 if up else (26 if i == 7 else 0); H = Art(180, 190)
        gouache(H, spline([(58, 74), (66, 48), (92, 38), (116, 50), (122, 76), (106, 98), (78, 100), (62, 90)]), DOWN, 24, seed=6, size=.6)
        for q in range(9): x = 66 + q * 6; H.brush(np.array([(x, 50 - 5 * math.sin(q / 8 * math.pi)), (x - 6 - q * .4, 32 - 9 * math.sin(q / 8 * math.pi) - (q % 2) * 5)]), [4, .8], PALE if q % 3 == 0 else DOWN, .95)
        gape = {2: 20, 5: 9}.get(i, 0)
        gouache(H, spline([(104, 84), (136, 88 + gape * .6), (158, 98 + gape), (128, 98 + gape * .7), (102, 96)]), (236, 176, 104), 7, seed=7, size=.5)
        if gape: H.fill(spline([(108, 82), (140, 86), (140, 90 + gape * .6), (110, 92)]), (176, 62, 58))
        gouache(H, spline([(100, 72), (124, 58), (150, 66), (172, 92 - gape * .3, 1), (142, 88 - gape * .25), (106, 88)]), (246, 206, 136), 10, seed=8, size=.5); H.brush(spline([(112, 62), (128, 52), (142, 60)], False), [3, 7, 3], (236, 184, 110))
        if i in (3, 7): H.brush(spline([(86, 72), (95, 77), (104, 71)], False), [1.6, 3.4, 1.6], (48, 32, 32))
        else: H.dot(95, 70, 11.5, (238, 216, 198)); H.dot(96, 70, 8.6, (36, 24, 26)); H.dot(99.5, 66.5, 3.1, (255, 250, 236)); H.dot(93, 73.5, 1.5, (236, 196, 170))
        H.dot(104, 86, 5, (226, 130, 110), .5)
        a.c.save(); a.c.translate(hx, hy); a.c.rotate(tilt); a.c.translate(-90, -74); a.over(H); a.c.restore()
        if wing_ is not None: gouache(a, spline([(cx + 4, cy - 20), (cx - 30, cy - 22 + 58 * wing_), (cx - 52, cy - 10 + 86 * wing_), (cx - 26, cy + 4 + 54 * wing_), (cx + 12, cy + 6)]), (128, 104, 96), 10, seed=12 + i, size=.6); dots(a, [(cx - 6, cy - 16 + 20 * wing_), (cx - 36, cy - 10 + 66 * wing_)], 9, 2.2, CREAM_)
        else: gouache(a, spline([(58, 112), (82, 106), (96, 122), (84, 142), (56, 136), (40, 128)]), (128, 104, 96), 10, seed=12, size=.6); dots(a, [(56, 120), (82, 124)], 8, 2.0, CREAM_)
        s.over(a, i * 180, 0)
    return s, dict(frames=8, foot=168)


def hen():
    """Who looks out of the hole: her head, smaller casque, and her bill. 2 frames of 420 by 300: looks, calls."""
    s = Art(840, 300)
    for i in (0, 1):
        H, _ = head("calm"); J, _ = jaw(); a = Art(560, 400); a.c.save(); a.c.translate(222, 196); a.c.rotate(20 * i + 2); a.c.translate(-26, -32); a.over(J); a.c.restore(); a.over(H); im = a.px.copy().astype(float); im[..., :3] = im[..., :3] * np.array([1.05, .96, .88]); im = np.clip(im, 0, im[..., 3:4]); b = Art(420, 300); q = Art(560, 400); q.px[:] = im.astype(np.uint8)
        b.c.save(); b.c.scale(.74, .74); b.over(q); b.c.restore(); s.over(b, i * 420, 0)
    return s, dict(frames=2)


def burr():
    """What the grey is on him: a knot of dead briar, with a dull ember in it. 170 wide, held at its middle."""
    a = Art(200, 200); r = RG(4); a.dot(100, 100, 64, (20, 16, 20), .5, blur=20)
    for i in range(30):
        t = r.uniform(0, 6.283); p = np.array([100 + 46 * math.cos(t), 100 + 40 * math.sin(t)]); q = np.array([100 + 50 * math.cos(t + 2 + r.normal(0, .5)), 100 + 44 * math.sin(t + 2)]); m = (p + q) / 2 + r.normal(0, 16, 2); P = spline([tuple(p), tuple(m), tuple(q)], False); c = (74, 66, 70) if i % 3 else (112, 100, 98)
        a.brush(P, [3, 9, 4], (26, 20, 24)); a.brush(P + np.array([-1, -2]), [1, 4, 1], c, .9)
        for k in (4, 10): b = P[min(k, len(P) - 1)]; u = r.uniform(0, 6.283); a.fill(np.array([b + np.array([-3, 3]), b + np.array([3, 3]), b + 24 * np.array([math.cos(u), math.sin(u)])]), c)
    a.dot(100, 100, 15, (150, 60, 50), .55, blur=8); return a, dict(hold=[100, 100])


def sky(k):
    """The sky of this level: 0 night over the forest, a few stars; 1 the same at sunrise. 2200 by 1240, like those of the Ridge."""
    w, h = 1100, 620; r = RG(80 + k); yy, xx = np.mgrid[0:h, 0:w].astype(np.float32); v = yy / h; u = xx / w
    stops = [[(0, (16, 20, 44)), (.45, (30, 44, 78)), (.72, (58, 78, 104)), (.82, (92, 104, 118)), (1, (40, 52, 66))], [(0, (74, 88, 134)), (.30, (150, 128, 158)), (.52, (232, 156, 128)), (.68, (252, 196, 118)), (.78, (255, 226, 160)), (1, (214, 150, 110))]][k]
    im = np.stack([np.interp(v + .035 * np.sin(u * 5 + k) * (v > .2), [s[0] for s in stops], [s[1][c] for s in stops]) for c in range(3)], -1)
    if k: d = np.hypot((u - .70) * 1.77, v - .735); im += np.array([90, 70, 30]) * np.exp(-(d / .16) ** 2)[..., None] + np.array([255, 236, 190]) * np.clip((.040 - d) * 60, 0, 1)[..., None]
    a = Art(w, h); a.px[..., :3] = np.clip(im, 0, 255).astype(np.uint8); a.px[..., 3] = 255; src = a.px[..., :3].copy()
    for i in range(5200):                                                                 # laid on with a broad dry brush
        x, y = r.uniform(0, w), r.uniform(0, h); L_ = r.uniform(20, 90); c = src[int(y), int(x)].astype(float) * (1 + r.normal(0, .035)); a.brush(np.array([[x - L_, y + r.normal(0, 3)], [x + L_, y + r.normal(0, 3)]]), [2, r.uniform(4, 13), 2], np.clip(c, 0, 255), .42)
    if k:
        for i in range(150): x, y = r.uniform(0, w), h * r.uniform(.30, .70); L_ = r.uniform(30, 150); a.brush(np.array([[x - L_, y], [x, y - 3], [x + L_, y + r.normal(0, 3)]]), [1, r.uniform(3, 10), 1], (255, 214, 160) if y > h * .5 else (224, 150, 150), .22)
    else: [a.dot(r.uniform(0, w), h * r.uniform(.02, .52), r.uniform(.5, 1.5), (226, 230, 240), r.uniform(.3, .9)) for _ in range(120)]
    return a, {}


JOBS = {"burr": (burr,), "sky_night": (sky, 0), "sky_dawn": (sky, 1), "horn_body": (body,), "horn_tail": (tail,), "horn_wing": (wing, 1), "horn_wing_far": (wing, 0), "horn_head": (head, "calm"), "horn_head_closed": (head, "closed"), "horn_jaw": (jaw,), "chick": (chick,), "hen": (hen,)}
def run(n): fn, *k = JOBS[n]; art, info = fn(*k); art.save(f"{OUT}/{n}.webp", quality=92); return {n: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    from multiprocessing import Pool
    p_ = f"{OUT}/pieces.json"; book = json.load(open(p_)) if os.path.exists(p_) else {}
    with Pool(4) as p: [book.update(r) for r in p.imap_unordered(run, JOBS)]
    json.dump(book, open(p_, "w")); print(len(book), "entries")
