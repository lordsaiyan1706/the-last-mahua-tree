"""What stands so close to the eye that it is only a soft dark shape: one set for each kind of place, so that places stop sharing the same leaves.
    python3 art/studio/front.py        -> game/assets/environment/front (small pictures, blurred here, drawn three times as large)"""
import json, math, os
import numpy as np, scipy.ndimage as ndi
from painterly import *
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../game/assets/environment/front")); K, M = 3, 72; INK = (255, 255, 255)


def finish(name, a, foot=None, blur=2.6):
    h, w = a.h // K, a.w // K; al = ndi.zoom(ndi.uniform_filter(a.px[..., 3].astype(np.float32), K), 1 / K, order=1)[:h, :w]; al = ndi.gaussian_filter(np.pad(al, M // K), blur); o = Art(al.shape[1], al.shape[0]); al = np.clip(al, 0, 255)
    for c in range(4): o.px[..., c] = al.astype(np.uint8)
    o.save(f"{OUT}/{name}.webp", quality=86); return {name: dict(size=[a.w, a.h], k=K, margin=M, **(dict(foot=foot) if foot else {}))}


def limb(a, r, x, y, ang, n, wide, deep, leaves):
    P = [(x, y)]; t = ang
    for i in range(5): t += r.normal(0, .16) + .03; x += math.cos(t) * n / 5; y += math.sin(t) * n / 5; P.append((x, y))
    a.brush(spline(P, False), [wide, wide * .8, wide * .5, max(1.5, wide * .22)], INK)
    if deep:
        for f, s in ((.35, -1), (.55, 1), (.75, -1), (.92, 1)):
            if r.random() < .85: q = P[int(f * 5)]; limb(a, r, q[0], q[1], t + s * r.uniform(.4, 1.0), n * r.uniform(.34, .55), wide * .45, deep - 1, leaves)
    elif r.random() < leaves: a.brush(np.array([[x, y], [x + 6, y + 14], [x + r.normal(0, 8), y + 34]]), [2, 15, 2], INK)


def twigs(k):                                                           # the grove: bare branches from above, one leaf in ten still there
    r = np.random.default_rng(20 + k); a = Art(1700, 980)
    for x, t, n in ((260, .75, 1150), (420, .35, 1150)): limb(a, r, x, -40, t - .08 * k, n, 40, 3, .12)
    return finish(f"twigs_{k}", a)


def roots(k):                                                           # the vault: old roots coming down through the roof, with threads of moss
    r = np.random.default_rng(40 + k); a = Art(1600, 820)
    a.brush(spline([(160, -60), (460, -4), (900, -30), (1240, 0), (1460, -60)], False), [40, 52, 60, 46, 40], INK)
    for x in np.linspace(60, 1540, 15):
        n = r.uniform(140, 720) * (.45 + .55 * abs(math.sin(x * .004 + k))) * min(1, (x + 60) / 420, (1660 - x) / 420); s = r.uniform(-90, 90); a.brush(spline([(x, 20), (x + s * .5, n * .4), (x + s * .3 + r.normal(0, 20), n * .75), (x + s, n)], False), [r.uniform(16, 38), 17, 9, 2], INK)
        for q in range(4): z = x + r.normal(0, 60); a.brush(np.array([[z, 50], [z + r.normal(0, 6), 50 + r.uniform(60, 260)]]), [5, 1.5], INK)
    return finish(f"roots_{k}", a)


def dry(k):                                                             # the grove: long dead grass
    r = np.random.default_rng(80 + k); a = Art(1100, 620)
    for x in np.sort(r.normal(550, 230, 90)): n = r.uniform(180, 540) * math.exp(-((x - 550) / 420) ** 2); s = r.normal(40, 90); a.brush(spline([(x, 610), (x + s * .25, 610 - n * .5), (x + s, 610 - n)], False), [9, 7, 1.5], INK)
    return finish(f"dry_{k}", a, 606)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); book = {}
    for f in (twigs, roots, dry):
        for k in (0, 1): book.update(f(k))
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print(book)
