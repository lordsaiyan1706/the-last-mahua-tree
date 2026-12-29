"""
The grandmother's wall once more: the stepped well in a dry year, a young woman with one jar, the way she took into the forest, and one last bud.
Also the corner of old wall in Chapter 5 where the well paints itself.     python3 art/studio/story_well.py [name-filter]
Our own drawing in the manner of story.py: plain dots, dashes, lines, triangles in clear shapes; no rite, no deity, nobody's copied picture.
"""
import sys
from PIL import Image
from story_more import *
RIM, RISE_, IN_ = 262, 88, 84                           # the well: height of its rim, of one step, and how far each step comes in
BLUE_ = (52, 104, 128)


def steps(a):
    """Eight steps down from either side, and the ground they are cut in. The middle is open: the water stands behind."""
    for k in range(8):
        y = RIM + k * RISE_; x = 250 + (k + 1) * IN_; c, m, kind = ((CLAY, WHITE, "dots"), (OCHRE, GERU, "dash"), (GERU, RAMRAJ, "chain"), ((206, 142, 84), SOOT, "dots"))[k % 4]
        for P in ([(-20, y), (x, y), (x, y + RISE_ + 2), (-20, y + RISE_ + 2)], [(W + 20, y), (W - x, y), (W - x, y + RISE_ + 2), (W + 20, y + RISE_ + 2)]):
            figure(a, P, c, m, kind, k, 15); L = np.array([P[0], P[1]], float); a.line(L, WHITE, 5); kit.dots_on(a, L + (0, 15), 24, 4.4, WHITE if k % 2 else RAMRAJ, RG(k))
    y = RIM + 8 * RISE_; figure(a, [(-20, y), (W + 20, y), (W + 20, 1000), (-20, 1000)], SOOT, OCHRE, "slant", 3, 14)
    [sprig_(a, x, RIM, 40 + 18 * (x % 3), (LEAFG, GERU)[(x // 50) % 2]) for x in (40, 110, 180, 250, 1950, 2020, 2090, 2160)]


def water(a, top, x0=200, x1=2000, low=905):
    for i, y in enumerate(range(top, low, 66)):
        C = np.array([(x, y + 34 + 9 * math.sin(x * .011 + i * 1.3)) for x in np.linspace(x0, x1, 120)]); a.fill(kit.stroke_poly(C, np.full(len(C), 74.0)), (INDIGO, TEAL, BLUE_)[i % 3])
        for o in (-.30, .02, .34): D = C + (0, o * 70); [a.line(D[j:j + 3], WHITE if (i + int(o * 10)) % 3 else RAMRAJ, 3.0, .92) if (j // 3 + i) % 2 else None for j in range(0, len(D) - 3, 3)]
    a.line(np.array([(x, top + 2 + 9 * math.sin(x * .011)) for x in np.linspace(x0, x1, 120)]), WHITE, 5)


def well():
    s, p, full = Art(W, H), Art(W, H), Art(W, H); steps(s); water(p, 372)
    water(full, 372); steps(full)
    for k, (x, c, m) in enumerate(((330, GERU, "dots"), (440, INDIGO, "dash"), (1846, LEAFG, "slant"), (1730, GERU, "dash"), (1960, INDIGO, "dots"))):      # people of the wall, flat, coming for water
        y = RIM + (0 if x < 400 or x > 1900 else RISE_) - 2; fl = x > 1000; q = 1.15
        figure(full, T(spline([(-16, 0), (16, 0), (12, -40), (20, -66), (-6, -70), (-18, -40)]), x, y, q, fl), c, WHITE, m, k, 8, w=2.2); full.dot(x + (4 if not fl else -4), y - 97, 14, SOOT); full.line(T([(4, -64), (22, -84), (14, -102)], x, y, q, fl), SOOT, 6); figure(full, T(spline([(-14, -98), (14, -98), (20, -116), (8, -130), (-8, -130), (-20, -116)]), x, y, q, fl), CLAY, WHITE, "dots", k, 7, w=2)
    rough(s, p, full); return {"steps": s, "pool": p, "well_full": full}, {}


def jar_(a, hd, ha):
    x, y = hd[0] - 2, hd[1] - 30; kit.shape(a, spline([(x - 13, y + 6), (x - 31, y - 12), (x - 27, y - 36), (x - 11, y - 46), (x + 11, y - 46), (x + 27, y - 36), (x + 31, y - 12), (x + 13, y + 6)]), (176, 92, 54), lambda l, f: [kit.dots_on(l, np.array([(x - 28, y - 14 - q * 11), (x + 28, y - 14 - q * 11)]), 9, 2.4, (WHITE, RAMRAJ)[q % 2], RG(q)) for q in (0, 1)], volume=12, light=.5, ink=3.4, seed=2)
    a.fill(spline([(x - 15, y - 46), (x, y - 50), (x + 15, y - 46), (x, y - 41)]), (70, 38, 26))


def folk():
    w, h = 240, 400; f = h - 14
    return {"young_jar": sheet(4, w, h, lambda a, k: person(a, 110, f, (150, 44, 38), (226, 214, 184), (132, 80, 52), legs=STEP[k], arm=-2.75, load=jar_))}, {}


def into():
    """The way into the forest in the dry year: bare ochre trees, each larger; and at the end only the foot of a very great one."""
    a = Art(W, H); X = np.linspace(-20, W + 20, 120); Y = 968 + 10 * np.sin(X / 230); a.fill(np.r_[np.c_[X, Y], [(W + 20, 1070), (-20, 1070)]], OCHRE); L = np.c_[X, Y]
    for q, (c, r_, st) in enumerate(((WHITE, 5, 24), (GERU, 7, 34), (WHITE, 5, 24))): kit.dots_on(a, L + (0, 24 + q * 24), st, r_, c, RG(q))
    a.line(L, WHITE, 4.5); DRY_ = ((176, 132, 70), (150, 96, 58))
    for k, (x, s) in enumerate(((230, .74), (560, .92), (930, 1.12), (1310, 1.34))): tree_(a, x, s, (SOOT, GERU, CLAY)[k % 3], DRY_, k)
    for q in range(6):                                                                  # her: strands of one trunk, as the great tree has on the wall
        x = 1800 + q * 62; B = spline([(x - 70 + q * 12, 972), (x, 700), (x - 18 + q * 14, 380), (x - 50 + q * 26, -20)], False); a.fill(kit.stroke_poly(B, np.linspace(76, 54, len(B))), (GERU, SOOT, CLAY)[q % 3]); kit.dots_on(a, B, 19, 5, WHITE if q % 2 else RAMRAJ, RG(q + 9))
    B = spline([(1790, 560), (1690, 470), (1600, 474), (1560, 520)], False); a.fill(kit.stroke_poly(B, np.linspace(34, 9, len(B))), GERU); kit.dots_on(a, B, 14, 3.4, WHITE, RG(3))
    rough(a); fl = Art(220, 220); kit.blossom(fl, 110, 84, 58, 90, glow=0); return {"into": a, "one_flower": fl}, {}


def bud():
    """The last one, shut. The same bud waits in the crown (Chapter 6)."""
    a = Art(200, 240); B = spline([(100, 236), (96, 190), (100, 150)], False); a.fill(kit.stroke_poly(B, np.full(len(B), 11.0)), LEAFG)
    for s in (-1, 1): figure(a, spline([(100, 200), (100 + s * 34, 170), (100 + s * 72, 168), (100 + s * 40, 200)]), LEAFG, WHITE, "slant", 1, 8, w=2.4)
    for P, k in (([(100, 156), (54, 116), (56, 66), (74, 14, 1), (100, 80)], 1), ([(100, 156), (146, 116), (144, 66), (126, 14, 1), (100, 80)], 2), ([(100, 158), (68, 112), (78, 58), (100, 8, 1), (122, 58), (132, 112)], 3)): figure(a, spline(P), ((160, 40, 34), (160, 40, 34), (190, 52, 40))[k - 1], WHITE, "dots", k, 13, w=3)
    return {"bud": a}, {}


def corner():
    """A last piece of the old wall, standing by itself. And the well, small, for it to remember."""
    worn = Image.open(f"{ROOT}/game/assets/environment/village/mural_worn.webp").convert("RGB").crop((60, 200, 760, 1100)).resize((620, 797)); a = Art(620, 797); a.px[..., :3] = np.asarray(worn); a.px[..., 3] = 255
    m = Art(620, 797); m.fill(spline([(16, 797, 1), (8, 560), (22, 330), (14, 150), (62, 74), (150, 92), (228, 36), (340, 58), (420, 16), (520, 60), (598, 140), (590, 330), (612, 560), (604, 797, 1)]), (255, 255, 255)); a.px[..., 3] = m.px[..., 3]; edge = m.px[..., 3] > 0
    r = RG(5); dark = ndi.gaussian_filter(edge.astype(np.float32), 9)[..., None]; a.px[..., :3] = (a.px[..., :3] * np.clip(dark * 1.7 - .72, .30, 1)).astype(np.uint8)
    p = Image.open(f"{OUT}/well_full.webp").convert("RGBA").crop((180, 80, 2020, 1000)).resize((540, 430)); s = Art(620, 797); Z = np.asarray(p); s.px[186:616, 40:580] = Z
    fade = np.clip(np.minimum(np.arange(540), np.arange(540)[::-1]) / 26, 0, 1)[None]; s.px[186:616, 40:580, 3] = (s.px[186:616, 40:580, 3] * fade).astype(np.uint8)
    return {"corner": a, "corner_well": s}, {}


JOBS3 = dict(well=well, folk=folk, into=into, bud=bud, corner=corner)


def go3(n):
    for k, a in JOBS3[n]()[0].items(): a.save(f"{OUT}/{k}.webp", quality=88)


if __name__ == "__main__":
    names = [n for n in JOBS3 if len(sys.argv) < 2 or sys.argv[1] in n]
    with Pool(4) as p: p.map(go3, [n for n in names if n != "corner"])
    if "corner" in names: go3("corner")
    print(names)
