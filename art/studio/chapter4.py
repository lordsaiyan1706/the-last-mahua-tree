"""
Chapter 4, "The Spirit Woods": ground, the boughs' outlines in dots, steps of light, moonflowers.
    python3 art/studio/chapter4.py [name-filter]
"""
import json, sys, os
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
from bloom import dots_in
from PIL import Image
OUT = f"{ROOT}/game/assets/environment/chapter4"; ONE = f"{ROOT}/game/assets/environment/chapter1"

C.WORLD, C.MAHUA_X, C.ROCKS, C.VAULT = 28300, -1e6, [], (-9e5, -8e5, -7e5, -6e5)
C.LAND = [[(-300, 640), (800, 650), (1500, 640), (1720, 640, 1)], [(2560, 600, 1), (3000, 590), (3240, 590, 1)], [(4560, 420, 1), (4820, 415, 1)], [(6000, 520, 1), (6150, 520), (6380, 520, 1)],      # dusk, and boughs that are there only in the light
          [(7560, 480, 1), (7760, 480, 1)], [(8720, 440, 1), (8900, 440, 1)],                                                                                                     # moonlight that walks
          [(9620, 560, 1), (9900, 600), (10300, 640), (11600, 646), (13120, 640), (13380, 640, 1)],                                                                              # the hollow of moonflowers
          [(14760, 600, 1), (15000, 600), (15120, 600, 1)], [(17900, 520, 1), (18160, 520, 1)], [(21200, 640, 1), (22000, 650), (23200, 636), (24900, 640), (26200, 632), (27300, 640), (28600, 640)]]                      # across the sky, and the clearing
C.BOTTOM, C.DEEPEST, C.HANG, C.FADE = 2000, 1510, 1500, (900, 1500)          # painted as far down as the camera looks (floor_line)
C.SOIL = [(34, 21, 25), (76, 48, 48), (124, 84, 72), (200, 150, 110)]
C.AIR = "night"
C.life_at = lambda x: .85


def dotted(k):
    """The bough of Chapter 1 as nothing but its outline in light."""
    im = np.asarray(Image.open(f"{ONE}/platform_{k}.webp").convert("RGBA"))[..., 3] > 120; m = np.zeros((im.shape[0] + 40, im.shape[1] + 40), bool); m[20:-20, 20:-20] = ndi.binary_opening(ndi.binary_closing(im, iterations=4), iterations=4)
    d = np.asarray(dots_in(m, 11, k + 1)); a = Art(m.shape[1], m.shape[0]); a.px[:] = pre(d); return a, dict(margin=20)


def pre(d): d = d.astype(np.float32); d[..., :3] *= d[..., 3:4] / 255.; return np.clip(d, 0, 255).astype(np.uint8)


def step_(k):
    """A step of light, one for each length."""
    w = (300, 420, 560)[k]; m = np.zeros((86, w), bool); X = np.arange(w); u = (X - w / 2) / (w / 2 - 12)
    for x in X:
        if abs(u[x]) < 1: m[14:14 + int(12 + 46 * (1 - abs(u[x]) ** 2.4) ** .7), x] = True
    a = Art(w, 86); a.px[:] = pre(np.asarray(dots_in(m, 10, k + 2))); return a, dict(half=w / 2 - 14, top=14)


def moonflower():
    """A night flower with a face like a dish. It looks to the right; the game turns it. Frame 0 asleep, 1 with the moon in it."""
    sh = Art(640, 300)
    for f in (0, 1):
        a = Art(320, 300); cx, cy = 130, 150; pale = (lambda c: c) if f else (lambda c: tuple(np.array(c) * .42 + np.array((34, 40, 58)) * .5))
        if f: kit.halo_glow(a, 205, cy, 112, (190, 220, 255), .6)
        for j, t in enumerate((-1.30, 1.30, -.86, .86, -.42, .42, 0)):
            L = 150 - 20 * abs(t); tip = np.array([cx + math.cos(t) * L, cy + math.sin(t) * L * .92]); b = np.array([cx, cy]); d_ = (tip - b) / np.linalg.norm(tip - b); m = np.array([-d_[1], d_[0]]); M = b + (tip - b) * .56
            kit.shape(a, spline([tuple(b - m * 10), tuple(M - m * 29), (*tip, 1), tuple(M + m * 29), tuple(b + m * 10)]), pale((206, 220, 246) if j % 2 else (170, 190, 232)), lambda l, fr, b=b, tip=tip, M=M, m=m: [kit.dots_on(l, spline([b + m * q * 6, M + m * q * 14, tip], False), 13, 2.7, pale(kit.RUST if q else kit.MUSTARD), np.random.default_rng(3)) for q in (-1, 0, 1)], volume=18, light=.6, ink=3.6, seed=j, rim=.4)
        kit.shape(a, spline([(cx - 46, cy), (cx - 26, cy - 34), (cx + 26, cy - 26), (cx + 40, cy), (cx + 26, cy + 26), (cx - 26, cy + 34)]), pale(kit.TEAL), lambda l, fr: [l.dot(cx + 16 * math.cos(q), cy + 16 * math.sin(q), 3.2, pale(kit.CREAM)) for q in np.linspace(0, 6.283, 9)[:-1]], volume=16, light=.6, ink=4)
        if f: a.dot(cx + 40, cy, 13, (255, 252, 226))
        sh.over(a, f * 320, 0)
    return sh, dict(frames=2, pivot=[130, 150])


def moonstem():
    a = Art(200, 260); kit.tube(a, spline([(70, 256), (58, 170), (96, 96), (100, 30)], False), [26, 21, 16, 13], [(1, kit.TEAL, "dots", kit.CREAM), (1, kit.MOSS, "leafs", kit.LEAF)], seed=4, ink=4)
    for x, y, t in ((62, 200, -150), (66, 210, -28), (74, 140, -158)): kit.leaf(a, x, y, 86, t, kit.TEAL, kit.MOSS, seed=int(y))
    return a, dict(foot=250)


JOBS = {**{f"ground_{i:02d}": (C.ground, i, a, b) for i, a, b in C.tiles()}, "bough_0": (dotted, 0), "bough_1": (dotted, 1), **{f"step_{k}": (step_, k) for k in range(3)}, "moonflower": (moonflower,), "moonstem": (moonstem,)}


def run(name): fn, *k = JOBS[name]; art, info = fn(*k); art.save(f"{OUT}/{name}.webp", quality=88); return {name: {**info, "size": [art.w, art.h]}}


if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; os.makedirs(OUT, exist_ok=True); book = json.load(open(f"{OUT}/pieces.json")) if os.path.exists(f"{OUT}/pieces.json") else {}
    with Pool(4) as p:
        for r in p.imap_unordered(run, [j for j in JOBS if want in j], chunksize=1): book.update(r)
    book["land"] = [np.round(top_line(k)[::3].tolist() + [top_line(k)[-1].tolist()], 1).tolist() for k in range(len(C.LAND))]; json.dump(book, open(f"{OUT}/pieces.json", "w")); print(len(book), "entries")
