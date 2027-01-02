"""The lookout tree (0.90): one that has stood alone long enough to be higher than all others, with boughs one can climb by. It stands in four levels (game/src/lookout.gd), and from its crown
she sees where she is going.        python3 art/studio/lookout.py"""
import json, os, sys
import chapter1 as C
from chapter1 import *
import wild
OUT = f"{ROOT}/game/assets/environment/lookout"
RG = np.random.default_rng
W_, H_, FOOT = 1700, 2180, 2110
STEPS = [(165 if i % 2 == 0 else -165, 205 * (i + 1)) for i in range(7)]; STEPS[6] = (0, 1435)          # where she stands: from the middle, above the foot


def tree(k):
    L = Layer(W_, H_); r = RG(800 + k); cx = W_ / 2; y = lambda up: FOOT - up
    for q, (x0, x1, w) in enumerate(((-150, -40, 130), (150, 46, 130), (-60, -12, 190), (70, 16, 190))):          # four stems grown into one
        L.tube([(cx + x0 * 1.9, FOOT + 60), (cx + x0 * 1.1, y(90)), (cx + x1, y(420)), (cx + x1 * .7 + r.normal(0, 14), y(900)), (cx + x1 * .5, y(1230)), (cx + x1 * .9, y(1620))], [w * 1.25, w * 1.05, w * .84, w * .68, w * .5, w * .2], BARK, 810 + q + 9 * k, 18, .30, plates=1.2, wobble=.45, knots=[(cx + x1, y(700), 40)] if q == 2 else [])
    for q, (dx, up) in enumerate(STEPS[:6]):
        s = 1 if dx > 0 else -1; L.tube([(cx - s * 30, y(up - 96)), (cx + s * 70, y(up - 40)), (cx + s * 190, y(up - 22)), (cx + s * 330, y(up - 26)), (cx + s * 430, y(up + 24))], [74, 64, 46, 32, 10], BARK, 840 + q + 9 * k, 12, .5, plates=.9, wobble=.3)
    for s in (-1, 1): L.tube([(cx, y(1315)), (cx + s * 90, y(1395)), (cx + s * 260, y(1411)), (cx + s * 420, y(1495))], [90, 70, 50, 12], BARK, 860 + s + 9 * k, 12, .5, plates=.9, wobble=.3)
    a = L.brushed(seed=80 + k, length=32, width=9)
    for q in range(8): x = cx + r.uniform(-120, 120); u = r.uniform(300, 1500); wild.spray(a, [(x, y(u)), (x + r.uniform(-12, 12), y(u - 70)), (x + r.uniform(-20, 20), y(u - 150))], 7, 20, wild.LEAF_, q + 10 * k, 0, 8)
    # leaves: at the ends of the boughs, and the crown round the place where she stands at last
    blobs = [(cx + (1 if dx > 0 else -1) * r.uniform(350, 480), y(up + r.uniform(0, 60)), 92, 56) for dx, up in STEPS[:6] for _ in range(3)]
    foliage(a, blobs, 21, LEAF_GREEN, 20 + k, .95, heart=.55)
    crown = [(cx + 560 * math.cos(t) * r.uniform(.5, 1.05), y(1675 + 230 * math.sin(t) * r.uniform(.5, 1.05)), 150, 92) for t in np.linspace(-.2, 3.34, 30)] + [(cx + s * r.uniform(330, 620), y(r.uniform(1435, 1575)), 120, 70) for s in (-1, 1) for _ in range(5)]
    foliage(a, crown, 24, LEAF_GREEN, 30 + k, 1.0, heart=.6)
    for dx, up in STEPS: foliage(a, [(cx + dx + q * 30, y(up - 4), 30, 11) for q in range(-4, 5)], 11, LEAF_GREEN, up, .75, heart=.4)
    return a


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); tree(0).save(f"{OUT}/lookout.webp", quality=86); json.dump({"lookout": {"size": [W_, H_], "foot": FOOT, "steps": [(185 if d > 0 else (-185 if d < 0 else 0), u) for d, u in STEPS], "half": 180}}, open(f"{OUT}/pieces.json", "w")); print("done")
