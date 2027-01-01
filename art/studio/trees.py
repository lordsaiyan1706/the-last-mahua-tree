"""
Six more trees for the forest (0.79), each another kind, so that no two places look the same. Same brushes as wild.py; no figures on them.
    python3 art/studio/trees.py            -> game/assets/environment/golden/trunk_{d..i}_{plain,mid,far}.webp, mahua_afar.webp
d  a giant with deep square bark (after the saja)        e  a banyan: one body and the roots it has let down
f  a hollow giant: one sees through between its feet      g  two that lean apart from one foot
h  pale and smooth, with a fluted foot (after the arjun)  i  dead and broken off
"""
import json, sys
from multiprocessing import Pool
import golden
from wild import *
SAJA = [(26, 20, 17), (62, 48, 38), (104, 84, 64), (176, 146, 108)]
PALE_ = [(58, 50, 42), (118, 104, 84), (172, 154, 124), (230, 212, 176)]
DEAD = [(38, 32, 30), (84, 74, 66), (130, 118, 102), (196, 180, 152)]
H = 1750


def d_(L, c):
    for k, (dx, r) in enumerate(((-250, 96), (-130, 120), (150, 124), (262, 92))): L.tube([(c + dx * .2, H - 420), (c + dx * .42, H - 200), (c + dx * .74, H - 70), (c + dx * 1.05, H - 4)], [r * .8, r, r * .7, r * .2], SAJA, 60 + k, 11, .35, plates=.55)
    A = [(c, H + 20), (c - 6, 1400), (c + 14, 900), (c + 4, 420), (c - 16, -20)]; L.tube(A, [372, 292, 268, 250, 236], SAJA, 61, 15, .22, plates=.5, wobble=.35); L.tube([(c + 70, 560), (c + 190, 420), (c + 300, 372)], [64, 42, 14], SAJA, 66, 7, .2, plates=.6); return A, 40


def e_(L, c):
    for k, (x0, x1, r, y) in enumerate(((-360, -250, 34, 120), (-262, -200, 46, 60), (300, 210, 52, 30), (392, 290, 30, 200), (210, 150, 26, 340))): L.tube([(c + x0, H + 4), (c + x0 * .98, 1260), (c + (x0 + x1) / 2, 700), (c + x1 * .9, y), (c + x1 * .5, y - 190)], [r * 1.5, r, r * .82, r * .9, r * .8], SAL, 70 + k, 5, .2, plates=.9)
    for k, (dx, r) in enumerate(((-210, 110), (200, 118))): L.tube([(c + dx * .2, H - 460), (c + dx * .5, H - 180), (c + dx * 1.05, H - 4)], [r, r, r * .2], SAL, 76 + k, 9, .3)
    A = [(c, H + 20), (c - 10, 1350), (c + 20, 860), (c - 20, 380), (c + 30, -20)]; L.tube(A, [330, 236, 214, 236, 300], SAL, 78, 12, .26, plates=1.2, wobble=.8); L.tube([(c + 40, 760), (c - 30, 420), (c - 120, 120), (c - 170, -20)], [90, 104, 92, 84], SAL, 79, 9, .2)
    L.tube([(c - 40, 1340), (c + 66, 980), (c + 60, 520), (c + 120, 120), (c + 170, -20)], [70, 84, 90, 80, 70], SAL, 80, 9, .2); return A, 60


def f_(L, c):
    for k, (dx, r) in enumerate(((-470, 120), (-330, 150), (340, 150), (480, 116))): L.tube([(c + dx * .46, H - 520), (c + dx * .62, H - 250), (c + dx * .84, H - 84), (c + dx * 1.06, H - 4)], [r * .8, r, r * .7, r * .2], SAL, 84 + k, 11, .32, plates=1.2)
    A = [(c, H + 20), (c - 10, 1420), (c + 16, 1040), (c + 6, 640), (c - 40, 280), (c - 20, -20)]; L.tube(A, [640, 560, 486, 410, 360, 330], SAL, 91, 20, .24, plates=1.5, wobble=.45); L.tube([(c + 150, 700), (c + 300, 520), (c + 420, 470)], [110, 62, 16], SAL, 92, 9, .2); return A, 0


def hollow(a, c):
    """The opening at its foot: one sees the forest behind through it, and the thickness of the wood on one side."""
    r = np.random.default_rng(8); y, x = np.mgrid[0:a.h, 0:a.w].astype(np.float32); n = (noise(x / 46, y / 70, 3) - .5) * 44; up = np.clip((H - y) / 560, 0, 1.3)
    half = lambda m, w_: w_ * np.sqrt(np.clip(1 - (up / m) ** 2.4, 0, 1)) + n * (up < m)
    lean = 26 * np.sin(up * 2.2); inner = np.abs(x - (c + 8 + lean)) < half(.90, 128); outer = np.abs(x - (c - 16 + lean)) < half(1.0, 178)
    edge = ndi.gaussian_filter((outer & ~inner).astype(np.float32), 2.0)[..., None]; hole = ndi.gaussian_filter(inner.astype(np.float32), 1.6)[..., None]; streak = (.55 + .9 * noise(x / 9, y / 120, 5))[..., None]
    p = a.px.astype(np.float32); p[..., :3] = p[..., :3] * (1 - edge) + np.array([34, 22, 17], np.float32) * streak * edge * (p[..., 3:4] / 255); p *= 1 - hole; a.px[:] = np.clip(p, 0, 255).astype(np.uint8)


def g_(L, c):
    for k, (x, r) in enumerate(((-330, 84), (-190, 110), (230, 116), (340, 70))): L.tube([(c + x * .24, H - 330), (c + x * .5, H - 150), (c + x * 1.02, H - 4)], [r, r, r * .2], SAL, 93 + k, 9, .3)
    B = [(c + 30, H + 20), (c + 70, 1440), (c + 170, 1080), (c + 236, 640), (c + 250, 240), (c + 220, -20)]; A = [(c - 30, H + 20), (c - 50, 1460), (c - 150, 1120), (c - 290, 700), (c - 372, 300), (c - 400, -20)]
    L.tube(B, [230, 176, 150, 134, 120, 110], SAL, 95, 9, .2, wobble=.6); L.tube(A, [300, 226, 186, 160, 140, 126], BARK, 96, 11, .30, plates=.8, wobble=.6); L.tube([(c + 214, 760), (c + 330, 600), (c + 430, 560)], [56, 34, 8], SAL, 98, 6, .2); return A, 46


def h_(L, c):
    for k, (dx, r) in enumerate(((-210, 84), (-96, 100), (40, 96), (170, 96), (250, 60))): L.tube([(c + 10 + dx * .22, H - 620), (c + 6 + dx * .36, H - 330), (c + dx * .66, H - 110), (c + dx, H - 4)], [r * .6, r, r * .9, r * .2], PALE_, 100 + k, 4, .08, plates=2.4)
    A = [(c, H + 20), (c + 20, 1400), (c - 26, 960), (c - 60, 620), (c - 120, 260), (c - 150, -20)]; L.tube(A, [270, 196, 170, 164, 120, 108], PALE_, 106, 4, .06, plates=2.6, wobble=.45); L.tube([(c - 46, 700), (c + 60, 430), (c + 130, 180), (c + 150, -20)], [120, 104, 88, 80], PALE_, 107, 4, .06, plates=2.6, wobble=.45); return A, 0


def i_(L, c):
    for k, (dx, r) in enumerate(((-230, 84), (190, 92), (270, 50))): L.tube([(c + dx * .2, H - 340), (c + dx * .5, H - 130), (c + dx * 1.05, H - 4)], [r, r, r * .2], DEAD, 110 + k, 8, .1)
    A = [(c, H + 20), (c - 14, 1380), (c + 10, 1060), (c + 24, 800)]; L.tube(A, [300, 220, 200, 186], DEAD, 113, 11, .08, plates=.9, wobble=.6)
    for k, (x, y, x1, y1, r) in enumerate(((-58, 850, -84, 560, 66), (-10, 860, -2, 430, 74), (46, 850, 62, 620, 70), (84, 880, 110, 720, 52))): L.tube([(c + 24 + x, y), (c + 24 + (x + x1) / 2, (y + y1) / 2), (c + 24 + x1, y1)], [r, r * .6, 3], DEAD, 114 + k, 6, 0, plates=.8, wobble=.4)
    L.tube([(c - 30, 1130), (c - 190, 960), (c - 250, 760), (c - 330, 660)], [70, 46, 26, 5], DEAD, 120, 6, .05); L.tube([(c - 214, 880), (c - 150, 760), (c - 156, 660)], [26, 14, 3], DEAD, 121, 4, 0); return A, 0


KINDS = dict(d=(d_, 860), e=(e_, 960), f=(f_, 1240), g=(g_, 1040), h=(h_, 760), i=(i_, 820))


def run(k):
    fn, w = KINDS[k]; L = Layer(w, H); A, n = fn(L, w / 2); a = L.brushed(seed=ord(k), density=.8 if k != "h" else .55, length=34 if k != "d" else 24, width=7)
    if n: S_ = resample(spline(A, False), 10); creeper(a, S_[:len(S_) * 2 // 3], 4 + ord(k), n, 17)
    if k == "f": hollow(a, w / 2)
    a.save(f"{GOLD}/trunk_{k}_plain.webp", quality=88); book = {f"trunk_{k}_plain": dict(foot=H - 26, size=[w, H])}
    for t in ("mid", "far"): s, q, _ = golden.SOFT[t]; n_, v = golden.soften((t, s, q, f"trunk_{k}")); book[n_] = v; book[n_]["of"] = f"trunk_{k}_plain"
    return book


def afar():
    """The Mahua very far away, bare as it has been since that morning (opening.gd): what she walks towards. One small soft picture."""
    from PIL import Image
    q = None
    for n in ("mahua_wood", "mahua_leaves_dry"):
        im = Image.open(f"{GOLD}/{n}.webp").convert("RGBA"); q = im if q is None else Image.alpha_composite(q, im)
    q = q.resize((q.size[0] * 3 // 8, q.size[1] * 3 // 8), Image.LANCZOS); p = np.asarray(q.convert("RGBa"), np.float32); p = np.dstack([ndi.gaussian_filter(p[..., c], 1.3) for c in range(4)])
    Image.fromarray(np.clip(p + .5, 0, 255).astype(np.uint8), "RGBa").convert("RGBA").save(f"{GOLD}/mahua_afar.webp", quality=90); foot = json.load(open(f"{GOLD}/pieces.json"))["mahua_wood"]["foot"]
    return {"mahua_afar": dict(foot=foot * 3 / 8, size=list(q.size))}


if __name__ == "__main__":
    want = "" if sys.argv[1:] == ["afar"] else (sys.argv[1] if len(sys.argv) > 1 else "defghi"); book = json.load(open(f"{GOLD}/pieces.json"))
    with Pool(4) as p:
        for b in p.imap_unordered(run, want): book.update(b)
    book.update(afar())  # noqa; json.dump(book, open(f"{GOLD}/pieces.json", "w")); print(len(book), "entries")
