"""
Baghdev in motion, from the approved drawing: nothing is redrawn, only joints turn.
    python3 art/studio/baghdev_moves.py          writes game/assets/characters/baghdev/{walk,stand}.webp and moves.json

The walk is solved, not guessed: a paw on the ground stays where it is while the body passes over it. Order of a big cat's walk:
hind, then fore on the same side, then the other side. The head stays level, the shoulder blade slides, the tail comes late.
Mouth closed always; no ornament, no light of his own (docs/characters/BAGHDEV.md, section 9).
"""
import json, os, sys
from multiprocessing import Pool
import numpy as np, skia
from scipy.optimize import least_squares
import baghdev as B
from baghdev import RIG, TAIL, Art, view
from kit import mix

OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../game/assets/characters/baghdev"))
UNIT = 277 / 928                       # world px for one px of the drawing: shoulder 277 high beside the Traveller
SHARP = 1.5; K = UNIT * SHARP
N, STRIDE, STANCE = 20, 430., .66      # frames, reach of a step in drawing px, share of the time a paw is down
LEGS = {"hind_near": ("thigh_near", "shank_near", "hock_near", "paw_near", (540, 1190), .00), "fore_near": ("shoulder_near", "forearm_near", "wrist_near", "forepaw_near", (1384, 1190), .25),
        "hind_far": ("thigh_far", "shank_far", "hock_far", "paw_far", (580, 1190), .50), "fore_far": ("shoulder_far", "forearm_far", "wrist_far", "forepaw_far", (1424, 1190), .75)}
CROP = (0, 300, 2700, 1470)            # of the rig's own canvas


def track(u):
    """Where a paw is at u (0..1 of its own cycle): along the ground, height, and how far it folds."""
    if u < STANCE: return STRIDE * (.5 - u / STANCE), 0., 0.
    s = (u - STANCE) / (1 - STANCE); e = s * s * (3 - 2 * s); return STRIDE * (-.5 + e), 74 * np.sin(np.pi * s) ** 1.2, np.sin(np.pi * min(1, s * 1.25)) if s < .8 else 0.


def pose(t):
    """t: 0..1 through one full walk."""
    P = {"root": (.45 * np.sin(4 * np.pi * t + .6), 0, 5 * np.cos(4 * np.pi * t)), "face": "calm"}
    P["chest"] = -.5 * np.sin(4 * np.pi * t + .6)
    for name, (a, b, c, d, at, ph) in LEGS.items():
        u = (t + ph) % 1; x, h, fold = track(u); hind = name.startswith("hind"); reach = x / STRIDE * 2          # 1 far forward, -1 far back
        slide = (0, 0) if hind else (7 * reach, -13 * max(0, reach) + 5 * max(0, -reach))
        goal = np.array([at[0] + x + (24 if hind else -30), at[1] - h])
        lo, hi = ((-56, -20, -55), (45, 62, 20)) if hind else ((-56, -20, -10), (32, 70, 45))
        want = np.array([-20 * reach, 10 + 34 * fold, -8 - 26 * fold]) if hind else np.array([-20 * reach, 4 + 40 * fold, 4 + 24 * fold])
        def put(v): Q = dict(P); Q[a] = (v[0], *slide); Q[b] = v[1]; Q[c] = v[2]; return Q
        def off(v): p = RIG.point(c, at, put(v)); return np.r_[(np.array(p) - goal) / 3., (v - want) * .035]
        v = least_squares(off, np.clip(want, np.array(lo) + 1, np.array(hi) - 1), bounds=(lo, hi)).x
        P = put(v); lean = sum(z[0] if isinstance(z, tuple) else z for z in (P.get("root"), 0 if hind else P["chest"], P[a], P[b], P[c])); push = 0.
        if u > STANCE - .13 and u < STANCE: push = 26 * ((u - STANCE + .13) / .13) ** 2                               # the heel lifts before the paw leaves
        P[d] = float(np.clip(-lean + push + (34 * fold if u >= STANCE else 0), -60, 60))
    P["neck"] = 2 - .5 * np.sin(4 * np.pi * t); P["head"] = 1 + .5 * np.sin(4 * np.pi * t - .3)
    P["cloth"] = {"tail": [(x + 16 * k * .3 * np.sin(2 * np.pi * t - .5 * k), y + 26 * (k / 6) ** 1.3 * np.sin(2 * np.pi * t - .75 * k - 1)) for k, (x, y) in enumerate([(476, 500), (366, 540), (268, 640), (212, 780), (150, 890), (62, 920), (0, 858)])]}
    return P


def small(a, box=CROP):
    w, h = round((box[2] - box[0]) * K), round((box[3] - box[1]) * K); s = Art(w, h)
    s.c.drawImageRect(a.image(), skia.Rect.MakeLTRB(*box), skia.Rect.MakeWH(w, h), skia.SamplingOptions(skia.FilterMode.kLinear, skia.MipmapMode.kLinear)); return s


def walk(i): return small(RIG.draw(pose(i / N), 6)).px.copy()


STAND = [("calm", 0), ("calm", 1), ("watchful", 0), ("gentle", 0), ("slow blink", 0), ("listening", 0)]


def stand(i):
    face, breath = STAND[i]; P = dict(B.POSES["stand"], face=face, neck=-1.2 * breath, chest=-.35 * breath)
    if breath: P["cloth"] = {"tail": [(x + (k / 6) ** 2 * 26, y + (k / 6) ** 2 * -14) for k, (x, y) in enumerate(TAIL)]}
    return small(RIG.draw(P, 6)).px.copy()


def turned(name):
    """The other views, put on the same canvas: the same sole line, and the middle of the body at the same place."""
    v = view(name); a = Art(2700, 1560); a.over(v, {"three_quarter": 440, "front": 520, "rear": 520}[name], 160); return small(a).px.copy()


def sheet(frames, cols, name, q=90):
    def art(px): a = Art(px.shape[1], px.shape[0]); a.px[:] = px; return a
    frames = [art(f) for f in frames]; w, h = frames[0].w, frames[0].h; rows = -(-len(frames) // cols); s = Art(w * cols, h * rows)
    for i, f in enumerate(frames): s.over(f, (i % cols) * w, (i // cols) * h)
    s.save(f"{OUT}/{name}.webp", quality=q); return dict(cols=cols, rows=rows, size=[w, h])


if __name__ == "__main__":
    with Pool(4) as p:
        W = p.map(walk, range(N)); S = p.map(stand, range(len(STAND))); V = p.map(turned, ["three_quarter", "front", "rear"])
    book = dict(walk=sheet(W, 5, "walk"), stand=sheet(S + V, 3, "stand"), frames=N, per_cycle=STRIDE / STANCE * UNIT, sharp=SHARP, foot=[(960 + 260) * K, (B.GROUND - CROP[1]) * K], faces=[f"{a}{b}" for a, b in STAND] + ["three_quarter", "front", "rear"])
    json.dump(book, open(f"{OUT}/moves.json", "w")); print(book)
