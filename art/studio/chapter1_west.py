"""
The hidden part of Chapter 1, left of where it begins (0.40).     python3 art/studio/chapter1_west.py     (after chapter1.py, which forgets it)

Its ground is painted as one piece with the old first stretch, and goes over softly into it.
"""
import json
from multiprocessing import Pool
import chapter1 as C
from chapter1 import *
WEST = [(-4560, 1236), (-4300, 1238), (-3700, 1232), (-3100, 1236), (-2500, 1230), (-2246, 1234, 1), (-2230, 1612, 1), (-2080, 1616), (-1760, 1592), (-1400, 1530), (-1080, 1488), (-900, 1480), (-660, 1440), (-440, 1388), (-300, 1350)]
C.HANG, C.FADE, C.DEEPEST = 1500, (900, 1500), 1910
C.LAND[0] = WEST[:-1] + [(-300, 1352)] + C.LAND[0][1:]; _new = C.top_line(0)
SOFT = 460                                       # the new paint goes over into the old between x = 0 and here


def run(i):
    S = _new; ys = S[(S[:, 0] > i * TILE - 30) & (S[:, 0] < (i + 1) * TILE + 30), 1]; y0, y1 = int(ys.min()) - 70, int(min(ys.max() + C.HANG, C.DEEPEST))
    a, info = C.ground(i, y0, y1)
    if i == 0: X = np.arange(a.w)[None]; a.px[:] = (a.px * step(SOFT, 60, X + 130 * (noise(np.arange(a.w)[None] / 60 + np.zeros((a.h, 1)), np.arange(a.h)[:, None] / 40 + np.zeros((1, a.w)), 1) - .5))[..., None]).astype(np.uint8)
    n = f"ground_w{-i}"; a.save(f"{OUT}/{n}.webp", quality=88); return {n: {**info, "size": [a.w, a.h]}}


if __name__ == "__main__":
    book = json.load(open(f"{OUT}/pieces.json"))
    with Pool(4) as p:
        for q in p.imap_unordered(run, (-5, -4, -3, -2, -1, 0)): book.update(q)
    L = _new[_new[:, 0] <= -299]; book["land"] = [l for l in book["land"] if l[0][0] > -3000] + [np.round(L[::3].tolist() + [L[-1].tolist()], 1).tolist()]
    json.dump(book, open(f"{OUT}/pieces.json", "w")); print({k: v for k, v in book.items() if k.startswith("ground_w")}, len(book["land"]))
