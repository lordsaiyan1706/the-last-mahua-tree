"""
The Traveller from every side (docs/characters/TURNING.md). Side view: wanderer.py. Here the same girl, with the same brushes and the same mixed colours, seen turned:
yaw 0 is the side view facing right, 90 she faces us, -90 her back is to us. Everything that is not round has its own painting for each of these.

Features sit on her head at a place forward (f), to her right (l) and down (y) in the sheet of the concept; _at() says where that is seen.
    python3 art/studio/angles.py heads out.png      python3 art/studio/angles.py body out.png
"""
import sys
from wanderer import *
from wanderer import _HEAD, _f, _q
import heroine as Q_
AX, HEADS, BODIES = 967.0, (15, 30, 45, 60, 75, 90, -15, -30, -45, -60, -75, -90), (22, 45, 68, 90, -22, -45, -68, -90)
HAIR_, SKIN_, RED_, GOLD_ = Q_.HAIR, Q_.SKIN, Q_.RED, Q_.GOLDEN
LASH = (24, 10, 7)


def _between(A, B, t, closed=True, n=26):
    """An outline part of the way from one to another. Both begin at the same place and go the same way round."""
    q = []
    for P in (A, B):
        S = np.array(spline([tuple(v[:2]) for v in P], closed), float)[:, :2]; S = np.r_[S, S[:1]] if closed else S; d = np.r_[0, np.cumsum(np.hypot(*np.diff(S, axis=0).T))]; u = np.linspace(0, d[-1], n + 1)[:-1] if closed else np.linspace(0, d[-1], n); q.append(np.c_[np.interp(u, d, S[:, 0]), np.interp(u, d, S[:, 1])])
    return [tuple(v) for v in q[0] * (1 - t) + q[1] * t]


def _cs(yaw): return math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
def _at(yaw, f, l=0.0): c, s = _cs(yaw); return AX + f * c - l * s
def _light(yaw): c, s = _cs(yaw); return (.80 * c + .12 * (1 - c), -.60 - .34 * (1 - c))          # it comes from before her in the side view and from above when she faces us: turning, it never jumps


def _skull(yaw):
    c, s = _cs(yaw); return AX - 62 * c, math.hypot(298 * c, 226 * s)


# ------------------------------------------------------------------ hair

def _hair(s, yaw, seed):
    """The whole of it, combed back to the tie; the face is laid on top."""
    c, sn = _cs(yaw); cx, R = _skull(yaw); away = yaw < 0; low = 640 if away else 606
    P = [(cx - R * .98, 440), (cx - R * .92, 300), (cx - R * .62, 192), (cx - R * .22, 146), (cx + R * .22, 146), (cx + R * .62, 192), (cx + R * .92, 300), (cx + R * .98, 440), (cx + R * .84, 552), (cx + R * .52, low - 8), (cx + R * .16, low + 10), (cx - R * .18, low + 10), (cx - R * .54, low - 6), (cx - R * .86, 554)]
    edge = {0: [(970, 138), (1022, 156), (1064, 184), (1084, 216), (1080, 262), (1050, 330)], 30: [(cx + R * .20, 142), (1050, 158), (1098, 196), (1124, 248), (1128, 312), (1100, 380)], 60: [(cx + R * .24, 144), (1070, 172), (1122, 226), (1150, 300), (1154, 372), (1136, 440)], 90: [(1017, 146), (1080, 172), (1139, 232), (1175, 300), (1186, 372), (1188, 440)]}          # beyond her forehead only an edge of it is seen
    if not away and yaw < 90: a_ = yaw // 30 * 30; k_ = (yaw - a_) / 30; far = [tuple(np.array(u) * (1 - k_) + np.array(v) * k_) for u, v in zip(edge[a_], edge[a_ + 30])]; P = P[:4] + far + [(cx + R * (.30 if yaw <= 60 else .66), 590)] + P[10:]
    s.form(P, HAIR_, 170, size=1.15, rim=0, patch=.4, contour=.5, way=(.10 * c, -.99), density=.9)
    tx, ty = _at(yaw, -262), 312                                                          # where it is tied
    if away:
        E = [(math.pi * 2 * i / 15 + .2) for i in range(16)]; F = []
        for a in E: x, y = cx + R * .97 * math.cos(a), 392 + 246 * math.sin(a); F.append([(x, y), (x * .72 + tx * .28 + 10 * math.sin(a * 2), y * .76 + ty * .24), (x * .36 + tx * .64, y * .40 + ty * .60), (tx + (x - tx) * .12, ty + (y - ty) * .12)])
        s.strands(F, 460, seed, clip=P, width=7.5)
        s.sparks([(cx + R * k, 150 + 210 * abs(k) ** 2.6) for k in (-.86, -.5, -.15, .2, .55, .86)], seed + 1, 6.5, .10, (255, 206, 128)); s.sparks([(cx + R * k * .84, 186 + 200 * abs(k) ** 2.4) for k in (-.8, -.4, 0, .4, .8)], seed + 2, 4.6, .5)
    else:
        top = _at(yaw, -250); F = []
        for k in np.linspace(-1, 1, 13): x0 = _at(yaw, 118 - 66 * abs(k) ** 1.5, -k * 150); y0 = 214 + 150 * abs(k) ** 2.0; F.append([(x0, y0), (x0 * .76 + (cx + k * R * .8) * .24, y0 - 34 + 6 * abs(k)), (x0 * .40 + (cx + k * R * .94) * .60, y0 * .62 + (152 + 120 * k * k) * .38 - 8), (cx + k * R * .9 * .6 + top * .4, 146 + 110 * k * k)])
        s.strands(F, 300, seed, clip=P, width=7.0)
        for q in (-1, 1):                                                                 # at the sides it goes back over the ears
            G = [[(_at(yaw, 60 - 20 * v, -q * (146 + 20 * v)), 330 + 190 * v), (_at(yaw, -40, -q * 196), 330 + 150 * v), (_at(yaw, -150, -q * 200), 320 + 120 * v), (_at(yaw, -230, -q * 120), 316 + 90 * v)] for v in (0, .25, .5, .75, 1)]; s.strands(G, 90, seed + 5 + q, clip=P, width=6.5)
        s.sparks([(cx + R * k, 150 + 210 * abs(k) ** 2.6) for k in (-.8, -.45, -.1, .25, .6, .86)], seed + 1, 7, .06, (255, 206, 128)); s.sparks([(cx + R * k * .8, 178 + 190 * abs(k) ** 2.3) for k in (-.8, -.4, 0, .4, .8)], seed + 2, 5, .5)
    return P


def bun_view(s, yaw):
    """Behind her head when she faces us, before it when we see her back. The tie goes round its foot."""
    c, sn = _cs(yaw); bx, by = _at(yaw, -392), 196; f, br = s.form, s.brush; away = yaw < 0; r = 160
    for q, (dx, dy, w) in enumerate(((-150, 150, 26), (-96, 226, 24), (140, 168, 25), (92, 236, 21))):          # loose locks
        if away and q in (1,): continue
        P = [(bx + dx * .35, by + 96), (bx + dx * .82, by + dy * .70), (bx + dx, by + dy), (bx + dx * 1.02 + (14 if dx > 0 else -14), by + dy + 62)]; q_ = spline(P, False); f(stroke_poly(q_, [w, w, w * .7, 3]), HAIR_, 13, along=lambda x, y: 100, size=.6, rim=.5, contour=.4); br([tuple(v + (3, -4)) for v in q_[4:-6:6]], [1, 5, 4, 1], (150, 84, 38), .8)
    B = [(bx + r * 1.02 * math.cos(a) * (1 + .03 * math.sin(3 * a + 1)), by + r * 1.05 * math.sin(a) * (1 + .03 * math.cos(2 * a))) for a in np.linspace(0, 2 * math.pi, 13)[:-1]]
    if away: f([(bx - 104, by + 120), (bx, by + 150), (bx + 104, by + 120), (bx + 88, by + 188), (bx, by + 206), (bx - 88, by + 188)], RED_, 30, along=4, patch=1, size=.7, rimw=1.4, expose=-.02)
    f(B, HAIR_, 120, size=1.0, rim=0, patch=.4, contour=.6, way=(.05 * c, -.99))
    F = [[(bx + r * k * math.cos(a), by + r * k * math.sin(a)) for a in np.linspace(a0, a0 + 2.3, 5)] for a0, k in ((2.4, .98), (2.7, .82), (3.0, .66), (3.3, .50), (3.6, .34), (3.9, .18))]; G = [[(bx + r * k * math.cos(a), by + r * k * math.sin(a)) for a in np.linspace(a0, a0 + 2.6, 5)] for a0, k in ((-.7, .98), (-.5, .80), (-.3, .62), (-.1, .44), (.2, .26))]
    s.strands(F, 150, 41, clip=B, width=6.5); s.strands(G, 130, 42, clip=B, width=6.5)
    s.sparks([(bx + r * .97 * math.cos(a), by + r * .99 * math.sin(a)) for a in np.linspace(3.5, 5.9, 6)], 43, 6, .10, (255, 196, 112)); s.sparks([(bx + r * .80 * math.cos(a), by + r * .82 * math.sin(a)) for a in np.linspace(3.4, 5.6, 5)], 44, 3.8, .55, (190, 112, 52))


def tie_view(s, yaw):
    """Seen from before her it looks over the top of her head."""
    c, sn = _cs(yaw); x = _at(yaw, -236); f, br = s.form, s.brush
    if yaw < 0:
        k = max(0.0, c); T = [(x + 26 * k - 60, 262), (x - 40 + 30 * k, 150), (x + 10 + 40 * k, 74), (x + 74 + 10 * k, 84), (x + 92, 150), (x + 66, 262), (x, 312)]
        if yaw == -90: return
    else: T = [(x - 74, 168), (x - 62, 104), (x - 20, 74), (x + 34, 70), (x + 76, 100), (x + 86, 168), (x + 40, 190), (x - 34, 190)]
    f(T, RED_, 34, along=-80, patch=1, size=.7, rimw=1.8, expose=.08)
    for d in (-34, 4, 40): br([(x + d * 1.1, 186), (x + d * .9, 130), (x + d * .7 + 6, 88)], [2, 8, 3], (104, 15, 12), .75, 1)
    br([(x - 14, 180), (x - 10, 126), (x - 2, 90)], [1, 6, 2], (255, 158, 100), .7, 1)


# ------------------------------------------------------------------ ear, eye, nose, mouth

def _ear(s, x, k, q, back=False):
    """q: which way its back lies on the picture. k: how much of its width we see."""
    f, br = s.form, s.brush; X = lambda v: x + (v - 946) * k * q; E = [(X(a), b) for a, b in ((902, 484), (902, 446), (930, 420), (968, 426), (992, 456), (992, 494), (972, 520), (950, 534), (924, 524))]
    f(E, SKIN_, 24, soft=True, patch=.1, size=.7, expose=-.06 if back else .02, rim=.4, contour=1.0)
    if not back: s.fill([(X(a), b) for a, b in ((922, 480), (922, 456), (944, 440), (966, 448), (976, 474), (966, 498), (948, 508), (938, 494), (952, 480), (944, 468), (934, 484))], (116, 46, 22), .82, 1.6)
    br([(X(916), 484), (X(914), 452), (X(936), 430), (X(966), 436)], [1, 5, 6, 1], (255, 192, 122), .75, 1)
    hx, w = X(958), 41 * max(.42, k); o = np.linspace(0, 2 * math.pi, 40)[:-1]
    s.a.c.drawPath(to_path(np.array(s.T([(hx + w * .76 * math.cos(q_), 562 + 31 * math.sin(q_)) for q_ in o]))), paint((52, 27, 14), stroke=22 * s.K)); s.a.c.drawPath(to_path(np.array(s.T([(hx + w * .76 * math.cos(q_), 562 + 31 * math.sin(q_)) for q_ in o]))), paint((214, 150, 46), stroke=17 * s.K)); br([(hx + w * .80 * math.cos(q_), 560 + 33 * math.sin(q_)) for q_ in np.linspace(3.3, 5.6, 7)], [2, 7, 2], (255, 232, 160), .95); br([(hx, 512), (hx + 2, 528)], [5, 5], (52, 27, 14))


def _eye(s, x, k, q, e, clip, look=0.0):
    """The eye of the side view, laid on her face where it is and as wide as we see it. q 1: its outer corner lies left."""
    br = s.brush; op = min(1.12, e["eye"]); k = k * 1.10; X = lambda P: [(x + (p[0] - 1112) * k * q, *p[1:]) for p in P]; w = lambda W: [v * (.55 + .45 * min(1, k)) for v in W]
    s.a.c.save(); s.a.c.clipPath(to_path(s.S(clip)), skia.ClipOp.kIntersect, True)
    if op > .1:
        q_ = lambda P: X([(p[0], 392 + (p[1] - 392) * op, *p[2:]) for p in P]); o = np.linspace(0, 2 * math.pi, 40)[:-1]; EYE = q_([(1072, 404, 1), (1081, 352), (1110, 324), (1140, 344), (1151, 400), (1143, 430), (1106, 428)])
        s.a.c.save(); s.fill(EYE, (246, 226, 188)); s.a.c.clipPath(to_path(s.S(EYE)), skia.ClipOp.kIntersect, True); br(q_([(1070, 372), (1106, 330), (1146, 344)]), [12, 24, 12], (150, 104, 66), .50, 6); br(q_([(1080, 420), (1110, 428), (1146, 428)]), [2, 9, 3], (255, 244, 216), .7, 3)
        ix, iy = x + (4 * q + look) * k + e["look"][0] * 1.4, 384 + e["look"][1] * 2; wide = lambda v: v * min(1.0, .30 + .72 * k); oval = lambda rx, ry, c, dx=0, dy=0: s.a.fill(np.array(s.T([(ix + dx + wide(rx) * math.cos(g), iy + dy + ry * math.sin(g)) for g in o])), c)
        oval(27, 43, (34, 15, 9)); oval(22, 37, (92, 44, 20)); br([(ix - wide(10), iy + 26), (ix + 2, iy + 32), (ix + wide(12), iy + 22)], [2, 12, 3], (196, 108, 44), .8, 3); oval(14, 27, (16, 7, 5), 0, -3); s.dot(ix + 5, iy - 19, 8, (255, 250, 236)); s.dot(ix - 6, iy + 16, 3.4, (255, 220, 160), .85); s.a.c.restore()
        br(q_([(1062, 408), (1070, 354), (1106, 320), (1140, 334), (1153, 366)]), w([3, 12, 14, 9, 3]), LASH); br(q_([(1066, 404), (1054, 408)]), w([5, 1.4]), LASH); br(q_([(1078, 412), (1104, 431), (1144, 432)]), [2.4, 4.6, 2.4], (62, 26, 15)); br(q_([(1080, 334), (1108, 306), (1138, 316)]), [1, 5, 1], (140, 60, 28), .55, 1.5)
    elif e.get("glad"): br(X([(1066, 408), (1088, 366), (1118, 358), (1150, 396)]), w([4, 14, 13, 4]), LASH)
    else: br(X([(1064, 388), (1088, 412), (1120, 416), (1150, 396)]), w([4, 12, 12, 4]), LASH); br(X([(1070, 402), (1058, 410)]), [4, 1.4], LASH)
    L_, t_ = e["brow"][0] * 2.4, e["brow"][1] * 2.4; b_ = lambda P: X([(a, b - L_ + t_ * (1.3 - (a - 1056) / 24)) for a, b in P]); br(b_([(1052, 326), (1072, 294), (1098, 280), (1130, 288)]), w([5, 15, 13, 4]), (28, 13, 9)); br(b_([(1064, 308), (1082, 288), (1106, 283)]), [1, 3, 1], (120, 64, 32), .7)
    s.a.c.restore()


def _nose(s, yaw):
    br = s.brush; c, sn = _cs(yaw); x = _at(yaw, 232)
    if yaw < 45: br([(x + 6, 466), (x - 8, 464), (x - 16, 452)], [1.4, 4.6, 1.6], (110, 40, 20), .9); br([(x - 22, 430), (x - 4, 435), (x + 3, 446)], [2, 6, 2], (255, 226, 168), .75, 1); return
    d = 20 * c; br([(x - 20 - d, 396), (x - 24 - d, 430), (x - 27 - d * .4, 452)], [1, 8, 2], (170, 78, 34), .34, 5)                       # the side of it
    br([(x - 25, 452), (x - 21, 463), (x - 11, 463)], [1.4, 4, 1.4], (110, 40, 20), .85); br([(x + 25, 452), (x + 21, 463), (x + 12, 463)], [1.4, 4, 1.4], (110, 40, 20), .85); br([(x - 9, 468), (x + 2, 470), (x + 11, 467)], [1.5, 5, 1.5], (150, 62, 28), .5, 2)
    br([(x - 5, 436), (x + 4, 432), (x + 13, 438)], [3, 11, 3], (255, 222, 160), .80, 2); br([(x, 384), (x + 2, 412)], [2, 6], (255, 204, 136), .35, 3)


def _mouth(s, yaw, m):
    c, sn = _cs(yaw); br = s.brush; k = .42 + .58 * sn; x = _at(yaw, 206) - 4 * c; X = lambda P: [(x + a * k, b) for a, b in P]; D = (92, 28, 16)
    if m == "smile": br(X([(-44, 492), (-22, 510), (0, 515), (22, 510), (44, 492)]), [3, 5, 5.4, 5, 3], D); br(X([(-48, 494), (-43, 486)]), [1.4, 3.4], (120, 44, 22), .8); br(X([(48, 494), (43, 486)]), [1.4, 3.4], (120, 44, 22), .8)
    elif m == "down": br(X([(-34, 516), (0, 505), (34, 516)]), [2.4, 5, 2.4], D)
    elif m == "open": O = X([(-26, 500), (0, 494), (26, 500), (22, 522), (0, 532), (-22, 522)]); s.fill(O, (84, 22, 16)); s.fill(X([(-20, 501), (0, 497), (20, 501), (16, 508), (-16, 508)]), (244, 214, 170), .9); br(X([(-26, 502), (-18, 526), (0, 533), (18, 526), (26, 502)]), [2, 4, 4, 4, 2], (70, 20, 12))
    elif m == "soft": br(X([(-36, 499), (-14, 510), (0, 511), (14, 510), (36, 499)]), [2.4, 5, 5, 5, 2.4], D)
    else: br(X([(-32, 507), (0, 505), (32, 507)]), [2.4, 5, 2.4], D)
    br(X([(-18, 530), (0, 535), (18, 530)]), [1, 7, 1], (255, 186, 116), .55, 2); br(X([(-20, 526), (0, 529), (20, 526)]), [1, 4.4, 1], (150, 54, 30), .42, 2)


# ------------------------------------------------------------------ the head

def _face(yaw):
    """The skin we see, between the hair and the jaw."""
    if yaw in (15, 45, 75, -15, -45): lo = {15: 0, 45: 30, 75: 60, -15: 0, -45: -30}[yaw]; hi = lo + (30 if yaw > 0 else -30); P = _between(Q_.FACE if lo == 0 else _face(lo), _face(hi), .5)
    if yaw == 15: P = [(max(x, np.interp(y, [214, 300, 400, 500, 560, 622], [1050, 1002, 974, 960, 950, 978])), y) for x, y in P]          # behind that line is hair, and her ear
    if yaw in (15, 45, 75, -15, -45): return P
    if yaw == 90:
        R = [(0, 214), (62, 220), (124, 262), (150, 330), (166, 408), (174, 480), (162, 548), (118, 596), (58, 622), (0, 628)]; return [(AX + x, y) for x, y in R] + [(AX - x, y) for x, y in R[-2:0:-1]]
    if yaw == 60: return [(1016, 212), (1072, 226), (1118, 268), (1138, 326), (1143, 372), (1146, 420), (1150, 470), (1138, 532), (1106, 584), (1056, 616), (1004, 624), (940, 612), (876, 580), (836, 530), (828, 470), (846, 400), (866, 330), (908, 256), (958, 218)]
    if yaw == 30: return [(1062, 214), (1100, 250), (1126, 306), (1138, 366), (1144, 398), (1162, 420), (1182, 430), (1187, 446), (1174, 466), (1164, 478), (1168, 498), (1163, 520), (1165, 544), (1154, 582), (1118, 610), (1064, 622), (990, 616), (918, 580), (902, 500), (926, 390), (984, 262)]
    if yaw == -30: return [(1086, 280), (1112, 306), (1128, 352), (1140, 400), (1160, 424), (1168, 440), (1156, 458), (1148, 480), (1150, 520), (1138, 566), (1104, 596), (1052, 600), (1040, 520), (1050, 400)]
    if yaw == -60: return [(1128, 360), (1148, 410), (1152, 480), (1140, 540), (1108, 578), (1080, 560), (1084, 440)]


def head_view(s, yaw, e, back=True):
    c, sn = _cs(yaw); f, br = s.form, s.brush; hair = _hair(s, yaw, 34 + abs(yaw)) if yaw >= 0 else None; F = _face(yaw)
    if yaw >= 0:
        tie_view_first = None
        for l, q in ((1, 1), (-1, -1)):                                                    # ears: behind the cheek
            x = _at(yaw, -17, l * 184); k = max(0.0, math.cos(math.radians((90 - yaw) - l * 78)))
            if l > 0 or yaw >= 75: _ear(s, x, max(.46 if l > 0 or yaw == 90 else .30, k), q)
        f(F, SKIN_, 150, soft=True, patch=.10, size=1.0, expose=.03, rimw=2.4 if yaw < 90 else 1.6, contour=.35, density=1.2, way=_light(yaw), shade=[([(AX - 150 * sn, 576), (_at(yaw, 60), 602), (AX + 200, 588), (AX + 200, 660), (AX - 200, 660)], 20, .30), ([(_at(yaw, 60, 190), 300), (_at(yaw, 70, 140), 260), (_at(yaw, 60, 134), 480), (_at(yaw, 30, 150), 570), (_at(yaw, 0, 220), 560)], 26, .17)])
        s.a.c.save(); s.a.c.clipPath(to_path(s.S(F)), skia.ClipOp.kIntersect, True)
        for l in (1, -1): s.dot(_at(yaw, 138, l * 112), 494, 44 * max(.45, math.cos(math.radians((90 - yaw) - l * 38))), (236, 84, 40), .30, 20)
        s.dot(_at(yaw, 226), 446, 17, (236, 90, 44), .26, 8); br([(_at(yaw, 60, 96), 596), (_at(yaw, 130), 610), (_at(yaw, 60, -96), 596)], [4, 18, 5], (140, 58, 26), .42, 9)
        r = np.random.default_rng(2)
        for l in (1, -1):
            for dx, y in ((-14, 462), (0, 470), (13, 460), (-4, 454), (8, 476)): s.dot(_at(yaw, 158, l * 88) + dx * .8 + r.normal(0, 2), y + 6, 2.3, (164, 74, 34), .40 if l > 0 or yaw > 45 else 0)
        s.a.c.restore()
        # the parting line of skin and hair, and a lock before each ear
        for l in (1, -1):
            if l < 0 and yaw < 90: continue
            H = [(_at(yaw, 112, 0), 210), (_at(yaw, 100, l * 74), 228), (_at(yaw, 66, l * 134), 292), (_at(yaw, 36, l * 160), 372), (_at(yaw, 14, l * 174), 452)]; br(H, [6, 15, 17, 15, 5], HAIR_[1]); br([(a + 4, b - 4) for a, b in H[1:4]], [1, 5, 1], (150, 84, 38), .7)
            K = [(_at(yaw, 44, l * 156), 372), (_at(yaw, 26, l * 170), 456), (_at(yaw, 24, l * 166), 524), (_at(yaw, 34, l * 156), 566)]; br(K, [12, 17, 11, 1.5], HAIR_[1]); br([(a + 3, b) for a, b in K[:3]], [1, 4, 1], (130, 70, 32), .8)
        for l, q in ((-1, -1), (1, 1)):
            x = _at(yaw, 152, l * 87) - (({60: 12, 45: 15}.get(yaw, 0)) if l < 0 else 0); k = math.cos(math.radians((90 - yaw) - l * 27)) * .97
            if k > .22: _eye(s, x, max(.40, k), q, e, F, look=10 * c)
        _nose(s, yaw); _mouth(s, yaw, e["mouth"])
        for P, w in (([(_at(yaw, 116, 20), 212), (_at(yaw, 150, 30), 236), (_at(yaw, 160, 44), 270)], [5, 3.4, .6]),): br(P, w, HAIR_[1], .95)
        return
    # from behind: the edge of a cheek first, then her hair over it
    if F:
        f(F, SKIN_, 90, soft=True, patch=.10, expose=.0, rimw=2.2, contour=.5, way=_light(yaw))
        if yaw == -30: s.dot(1126, 494, 26, (236, 84, 40), .26, 12); br([(1128, 392), (1140, 366), (1137, 338)], [2, 8, 2], LASH); br([(1122, 312), (1132, 300)], [6, 3], (28, 13, 9))
    if yaw == -15: _eye(s, _at(yaw, 150, 88) - 4, .36, 1, e, F, look=8); _mouth(s, 0, e["mouth"])
    P = _hair(s, yaw, 34 + abs(yaw)) if yaw == -90 else None
    if yaw != -90:
        s2 = HairOver(s, yaw); s2.go()
    for l, q in ((1, -1), (-1, 1)):
        x = _at(yaw, -17, l * 184); k = max(0.0, math.cos(math.radians((90 - yaw) - l * 100)))
        if yaw == -15 and l > 0: _ear(s, x, .92, 1)
        elif l > 0 or yaw == -90: _ear(s, x, max(.40, min(.9, k + .2)), q, back=True)


class HairOver:
    """Her hair from behind and to one side: a head of it that leaves the cheek free."""
    def __init__(self, s, yaw): self.s, self.yaw = s, yaw
    def go(self):
        s, yaw = self.s, self.yaw; c, sn = _cs(yaw); cx, R = _skull(yaw); e = {-15: 1040, -30: 1062, -45: 1088, -60: 1112, -75: 1146}[yaw]; top = {-15: 1082, -30: 1092, -45: 1106, -60: 1120, -75: 1138}[yaw]
        P = [(cx - R * .98, 440), (cx - R * .92, 300), (cx - R * .62, 192), (cx - R * .22, 146), (cx + R * .20, 144), (cx + R * .52, 176), (top, 270), (e + 6, 350), (e - 14, 430), (e - 6, 520), (e - 40, 584), (cx + R * .20, 640), (cx - R * .18, 650), (cx - R * .54, 634), (cx - R * .86, 558)]
        s.form(P, HAIR_, 170, size=1.15, rim=0, patch=.4, contour=.5, way=(.10 * c, -.99), density=.9); tx, ty = _at(yaw, -262), 312; F = []
        Q = spline(P, True); idx = np.linspace(0, len(Q) - 1, 17).astype(int)
        for i in idx: x, y = Q[i]; F.append([(x, y), (x * .74 + tx * .26, y * .78 + ty * .22 - 8), (x * .38 + tx * .62, y * .42 + ty * .58), (tx + (x - tx) * .12, ty + (y - ty) * .12)])
        s.strands(F, 440, 60 + abs(yaw), clip=P, width=7.5); s.sparks([(cx - R * .8, 236), (cx - R * .45, 170), (cx, 146), (cx + R * .4, 160), (top - 12, 250)], 61, 6.5, .10, (255, 206, 128)); s.sparks([(cx - R * .6, 230), (cx - R * .2, 186), (cx + R * .25, 186)], 62, 4.6, .5)


def head_turned(a, yaw, face="neutral"):
    if a.mode == "ink": return
    s = Q_.Study.on(a, *_HEAD, 60)
    if yaw > 15: tie_view(s, yaw)
    head_view(s, yaw, EXPRESSIONS[face])
    if abs(yaw) == 15: Q_.head_tie(s)
    elif yaw < 0: tie_view(s, yaw)


def bun_turned(a, yaw):
    if a.mode != "ink": bun_view(Q_.Study.on(a, *_HEAD, 50), yaw)


# ------------------------------------------------------------------ body. Drawing of the puppet: her axis stands at x 668

def _key(yaw):
    """Which two of the drawn outlines this side lies between, and how far."""
    v = abs(yaw); lo = 0 if v < 45 else 45; return lo, lo + 45 if v != 45 else 45, 0.0 if v in (0, 45) else (1.0 if v == 90 else (v - lo) / 45.0)


def _of(yaw, side, half, full, closed=True):
    lo, hi, t = _key(yaw); K = {0: side, 45: half, 90: full}; return K[lo] if t == 0 else (K[hi] if t == 1 else _between(K[lo], K[hi], t, closed, 26 if closed else 5))


def torso_turned(a, yaw):
    """The straps of the basket go over both shoulders: before, down her chest and under her arms; behind, only their beginnings."""
    X, v = 668, abs(yaw); front = yaw > 0
    SIDE = [(660, 546), (712, 560), (740, 616), (742, 690), (732, 760), (730, 826), (670, 826), (610, 826), (604, 760), (594, 690), (593, 616), (612, 566)]
    HALF = [(X - 4, 546), (X + 44, 556), (X + 76, 596), (X + 80, 672), (X + 70, 750), (X + 68, 826), (X, 826), (X - 68, 826), (X - 70, 756), (X - 80, 680), (X - 82, 606), (X - 52, 556)]
    FULL = [(X, 546), (X + 40, 552), (X + 84, 580), (X + 88, 640), (X + 78, 720), (X + 74, 826), (X, 826), (X - 74, 826), (X - 78, 720), (X - 88, 640), (X - 84, 580), (X - 40, 552)]
    P = _of(yaw, SIDE, HALF, FULL)

    def pat(l, f):
        if front or v < 60: lozenges(l, spline([(X - 74, 742), (X, 752), (X + 74, 742)], False), 19, 15, PINK, 3, 1); paint_dabs(l, spline([(X - 76, 726), (X, 735), (X + 76, 726)], False), 6, PINK, 4)
        for k in ((-30, 26) if front else (-22, 24)): l.brush(spline([(X + k, 600), (X + k * 1.2, 700), (X + k * .9, 810)], False), [3, 13, 6], (112, 14, 14), .45, blur=2)
    gouache(a, spline(P), DRESS, 66, pat, seed=5)
    LOOP = [(618, 566), (674, 612), (708, 690), (690, 772), (628, 812)]                       # the strap at her right shoulder, from the side
    if front: S = [_of(yaw, LOOP, [(X - 44, 556), (X - 30, 600), (X - 22, 660), (X - 28, 740), (X - 62, 796)], [(X - 48, 556), (X - 52, 606), (X - 56, 660), (X - 60, 712), (X - 66, 772)], False)] + ([_of(yaw, None, [(X + 50, 562), (X + 58, 606), (X + 62, 660), (X + 60, 716), (X + 58, 770)], [(X + 48, 556), (X + 52, 606), (X + 56, 660), (X + 60, 712), (X + 66, 772)], False)] if v >= 45 else [])
    else: S = [_of(yaw, LOOP, [(X + 44, 556), (X + 58, 610), (X + 58, 680), (X + 42, 744), (X + 4, 800)], [(X + 48, 554), (X + 52, 580), (X + 55, 606), (X + 56, 634), (X + 56, 662)], False)] + ([[(X - 48 - 6 * (v < 90), 554), (X - 54, 600), (X - 56, 660)]] if v > 60 else [])
    if a.mode != "ink": a.c.save(); a.c.clipPath(to_path(spline(P)), skia.ClipOp.kIntersect, True)
    for i, q in enumerate(S): over(a, stroke_poly(spline(q, False), [24, 26, 26, 25, 22][:len(q)]), STRAP, 14, seed=6 + i, along=84, size=.8, rim=.5)
    if a.mode != "ink": a.c.restore()


def skirt_turned(a, yaw):
    X, back = 668, yaw < 0; c = _cs(yaw)[0]
    SIDE = [(604, 802), (668, 814), (734, 802), (774, 910), (814, 1040), (730, 1070), (650, 1060), (574, 1072), (510, 1036), (562, 910)]; TURNED = [(X - 66, 802), (X, 812), (X + 66, 802), (X + 108, 910), (X + 150, 1038), (X + 76, 1066), (X, 1073), (X - 76, 1066), (X - 150, 1038), (X - 108, 910)]; t = min(1, abs(yaw) / 45)
    M = [tuple(np.array(u) * (1 - t) + np.array(v) * t) for u, v in zip(SIDE, TURNED)]; P = spline([(*q, 1) if i in (0, 2, 4, 8) else q for i, q in enumerate(M)]); H = [M[8], M[7], M[6], M[5], M[4]]; lo = lambda d, k=1.0: spline([(H[0][0] + 46 * (1 - k), H[0][1] - d), (H[1][0], H[1][1] - 1 - d), (H[2][0], H[2][1] - 1 - d), (H[3][0], H[3][1] - 1 - d), (H[4][0] - 46 * (1 - k), H[4][1] - d)], False)

    def pat(l, f):
        for x0, x1 in ((-46, -108), (-18, -36), (18, 36), (46, 108)): l.brush(spline([(X + x0, 816), (X + (x0 + x1) / 2, 930), (X + x1, 1070)], False), [3, 12, 24], (96, 14, 14), .50, blur=2)
        lozenges(l, lo(128, .5), 23, 22, PINK, 5); paint_dabs(l, lo(74, .8), 9, PINK, 6, .05); lozenges(l, lo(47), 27, 24, PINK, 7, 1); paint_dabs(l, lo(22), 9, PINK, 8, .05)
    gouache(a, P, DRESS, 80, pat, seed=7, along=90, size=1.1)
    if back or yaw == 22: d = -108 * c ** 1.6 if c > .02 else 0.0; over(a, stroke_poly(spline([(X + d * .58, 818), (X + d * .88, 890), (X + d * 1.10 + 4 * (1 - c), 992)], False), [23, 31, 37]), LEATHER, 14, seed=8, along=92 + 14 * c, size=.9, rim=.5)          # the end of the belt hangs behind
    over(a, stroke_poly(spline([(X - 69, 805), (X, 820), (X + 69, 805)], False), [36, 38, 36]), LEATHER, 18, lambda l, f: paint_dabs(l, spline([(X - 66, 805), (X, 820), (X + 66, 805)], False), 14, STRAW, 9, .12), seed=9, along=1, size=.8)


def wrap_turned(a, yaw):
    """The shawl round her neck: before, it falls in a bow; behind, it lies high and lets the two ends go."""
    X, v, back = 668, abs(yaw), yaw < 0; SIDE = [(668, 512), (696, 510), (740, 530), (762, 574), (756, 612), (728, 626), (682, 610), (628, 602), (582, 598), (570, 560), (586, 530), (636, 516)]
    HIGH = [(X, 508), (X + 60, 520), (X + 92, 560), (X + 88, 600), (X + 44, 614), (X, 618), (X - 44, 614), (X - 88, 600), (X - 92, 560), (X - 60, 520)]
    HALF = [(X + 10, 512), (X + 68, 526), (X + 93, 570), (X + 85, 610), (X + 48, 632), (X + 6, 628), (X - 45, 612), (X - 87, 600), (X - 91, 556), (X - 56, 520)]; FULL = [(X, 514), (X + 66, 524), (X + 96, 566), (X + 88, 604), (X + 48, 628), (X, 640), (X - 48, 628), (X - 88, 604), (X - 96, 566), (X - 66, 524)]
    P = _of(yaw, SIDE, HIGH if back else HALF, HIGH if back else FULL); L = 24 if not back else 6; S = 14 * _cs(yaw)[0]

    def pat(l, f):
        for F, w in (([(X - 82, 556), (X + S, 566 + L), (X + 82, 558)], [5, 14, 5]), ([(X - 70, 588), (X + S, 598 + L * .8), (X + 74, 588)], [3, 11, 4]), ([(X - 50, 534), (X + S, 540 + L * .5), (X + 50, 534)], [3, 9, 3])): l.brush(spline(F, False), w, (112, 14, 16), .8, blur=2)
        for F, w in (([(X - 76, 542), (X + S, 552 + L * .7), (X + 76, 544)], [4, 11, 4]), ([(X - 78, 574), (X + S, 584 + L), (X + 78, 574)], [3, 10, 4])): l.brush(spline(F, False), w, (238, 84, 48), .75, blur=2)
    gouache(a, spline(P), SHAWL, 38, pat, seed=11, along=4)


def basket_turned(a, yaw):
    """Round, so one painting serves every angle that is not the side: the game puts it where her back is."""
    if a.mode == "ink": return
    s = Q_.Study.on(a, 0, 0, 1, .55, 40); f = s.form; X = 668; top, low = 652, 822
    for i, (dx, y, L, g, e) in enumerate(((-34, 668, 118, 132, -.10), (40, 668, 112, 52, -.04), (-10, 662, 126, 100, .06), (22, 664, 104, 76, .10), (-56, 672, 96, 156, .02), (60, 672, 90, 26, -.06))):
        q = math.radians(-g); u = np.array([math.cos(q), math.sin(q)]); m = np.array([-u[1], u[0]]); o = np.array([X + dx, y], float); f([tuple(o), tuple(o + u * L * .30 + m * L * .13), tuple(o + u * L * .66 + m * L * .12), (*(o + u * L), 1), tuple(o + u * L * .66 - m * L * .12), tuple(o + u * L * .30 - m * L * .13)], Q_.LEAF_, 13, along=-g, expose=e, size=.4, contour=.4, patch=.6, rimw=.5)
        s.brush([tuple(o + u * L * .05), tuple(o + u * L * .5 + m * 2), tuple(o + u * L * .95)], [2.5, 2, .6], (196, 186, 90), .7)
    B = [(X - 88, top + 10), (X, top - 8), (X + 88, top + 10), (X + 86, 716), (X + 72, 776), (X + 44, 812), (X, low), (X - 44, 812), (X - 72, 776), (X - 86, 716)]; f(B, [(38, 21, 11), (60, 36, 18), (88, 54, 27), (112, 70, 36), (150, 98, 50)], 40, size=.4, rim=.4, contour=.6)
    r = np.random.default_rng(5); s.a.c.save(); s.a.c.clipPath(to_path(s.S(B)), skia.ClipOp.kIntersect, True)
    for i in range(8):
        for k in range(10):
            u, v = (k + .5 + .5 * (i % 2)) / 10, (i + .5) / 8; R = 88 - 40 * v ** 2.6; x = X - R * math.cos(u * math.pi); y = top + 22 + (low - top - 20) * v + 9 * math.sin(u * math.pi) * (1 - .3 * v); w = max(3, 13 * math.sin(u * math.pi) + 1.5); h = 7.6
            lit = np.clip(.62 - .55 * abs(u - .5) - .42 * (v - .35) + r.normal(0, .12), 0, .99) * 4; j = int(lit); c = mix(Q_.STRAW[j], Q_.STRAW[min(4, j + 1)], lit - j); q = lambda A, C: (x + A * w * r.uniform(.84, 1.05), y + C * h * r.uniform(.82, 1.05))
            s.a.fill(np.array([q(-1, -1), q(1, -1), q(1, 1), q(-1, 1)]), c); s.a.fill(np.array([q(-.9, -.9), q(.5, -.9), q(-.6, .7)]), mix(c, Q_.CREAM_, .30), .55); s.a.brush(np.array([q(-.8, .7), q(.8, .7)]), [1.3, 1.3], UMBER, .45)
    s.a.c.restore(); RIM = [(X - 92, top + 4), (X - 50, top - 4), (X, top - 7), (X + 50, top - 4), (X + 92, top + 4), (X + 91, top + 28), (X + 50, top + 22), (X, top + 20), (X - 50, top + 22), (X - 91, top + 28)]
    f(RIM, Q_.STRAW, 12, lambda m: s.cut(m, [(X - 90, top + 16), (X, top + 7), (X + 90, top + 16)], 18, 17, (255, 218, 152), 6, "tooth"), along=0, size=.4, rimw=.6, expose=.04, contour=.5); s.brush([(X - 90, top + 30), (X, top + 23), (X + 90, top + 30)], [4, 6, 4], (56, 32, 17), .95)


def foot_turned(a, yaw):
    """Bound at the ankle of the near foot (642, 1424), as the one of the side view."""
    X = 644; SIDE = [(660, 1404), (674, 1432), (692, 1451), (719, 1466), (735, 1480), (724, 1491), (692, 1491), (664, 1490), (626, 1491), (612, 1478), (616, 1448), (626, 1406)]
    US = [(X + 19, 1406), (X + 26, 1450), (X + 33, 1482), (X + 28, 1499), (X + 6, 1505), (X - 18, 1504), (X - 32, 1494), (X - 31, 1474), (X - 22, 1444), (X - 18, 1406)]; AWAY = [(X + 18, 1406), (X + 20, 1440), (X + 26, 1466), (X + 24, 1488), (X, 1493), (X - 24, 1488), (X - 26, 1466), (X - 20, 1440), (X - 18, 1406)]
    P = US if yaw > 0 else AWAY
    if abs(yaw) == 45: P = [(660, 1405), (670, 1436), (688, 1458), (704, 1476), (706, 1492), (690, 1500), (662, 1500), (634, 1494), (615, 1481), (617, 1448), (626, 1406)] if yaw > 0 else [(660, 1405), (670, 1434), (686, 1452), (700, 1464), (703, 1478), (690, 1486), (662, 1490), (630, 1493), (611, 1484), (614, 1452), (626, 1406)]
    gouache(a, spline(P), SKIN, 22, seed=4, soft=True)
    if a.mode == "ink": return
    if yaw == 45:
        for k in range(4): a.brush(np.array([(700 - k * 12, 1480 + k * 2.4), (698 - k * 12, 1494 + k * 1.6)]), [1.5, 3], UMBER, .7)
    elif yaw == 90:
        for x in (-19, -7, 5, 17): a.brush(np.array([(X + x, 1485), (X + x + 1, 1501)]), [1.4, 3], UMBER, .7)
        a.brush(spline([(X - 20, 1470), (X, 1464), (X + 22, 1470)], False), [1, 5, 1], (255, 206, 138), .5, blur=2)
    else: a.brush(spline([(X - 1 - (12 if yaw == -45 else 0), 1436), (X - (12 if yaw == -45 else 0), 1462)], False), [1.5, 4], (150, 70, 34), .5, blur=1.5)
    for y, c in ((1404, UMBER), (1412, PINK), (1421, UMBER)): paint_dabs(a, spline([(X - 19, y), (X, y + 6), (X + 19, y)], False), 8, c, y)


def left_arm(a, seg):
    """Her left arm in the colours of the light. The game darkens whichever arm is the far one."""
    keep = wanderer_module._t; wanderer_module._t = lambda far: (lambda c: c)
    try: arm(a, FSH, FEL, FHAND, True, seg)
    finally: wanderer_module._t = keep


def left_leg(a, fn):
    keep = wanderer_module._t; wanderer_module._t = lambda far: (lambda c: c)
    try: fn(a, True, X_FAR)
    finally: wanderer_module._t = keep


import wanderer as wanderer_module


def _sheet_body(out):
    V = [0, 22, 45, 68, 90, -22, -45, -68, -90]; o = Art(620 * 9, 1500); o.c.drawPaint(paint((150, 118, 62))); HV = {0: 0, 22: 15, 45: 45, 68: 75, 90: 90, -22: -15, -45: -45, -68: -75, -90: -90}
    for i, y in enumerate(V):
        a = Art(W, H); cx = -117 * _cs(y)[0]
        def part(fn, dx=0):
            for m in ("ink", "fill"): a.mode = m; a.c.save(); a.c.translate(dx, 0); fn(); a.c.restore()
        c, sn = _cs(y); L = 60 * abs(sn)
        if y == 0: part(lambda: (thigh(a, True, 46), shin(a, True, 46), foot(a, True, 46))); part(lambda: basket(a))
        elif y > 0: part(lambda: basket_turned(a, y), cx); part(lambda: bun_turned(a, y))
        if y:
            for q in (-1, 1): part(lambda: (thigh(a, False), shin(a, False), foot(a, False) if abs(y) == 22 else foot_turned(a, (1 if y > 0 else -1) * (45 if abs(y) == 45 else 90))), 24 + q * 46 * abs(sn))
        else: part(lambda: (thigh(a, False), shin(a, False), foot(a, False)))
        part(lambda: torso(a) if y == 0 else torso_turned(a, y)); part(lambda: skirt(a) if y == 0 else skirt_turned(a, y)); part(lambda: neck(a)); part(lambda: wrap(a) if y == 0 else wrap_turned(a, y))
        if y == 0: part(lambda: bun(a)); part(lambda: head(a))
        else: part(lambda: head_turned(a, HV[y]))
        if y < 0: part(lambda: bun_turned(a, HV[y])); part(lambda: basket_turned(a, y), cx)
        a.mode = None; varnish(a); o.over(a, i * 620 - 340, -70)
    o.save(out, scale=.36)


def _sheet_heads(out, faces=("neutral",)):
    V = [0, 15, 30, 45, 60, 75, 90, -15, -30, -45, -60, -75, -90]; w, h = 560, 560; o = Art(w * 7, h * 2 * len(faces)); o.c.drawPaint(paint((150, 118, 62)))
    for j, fc in enumerate(faces):
        for i, y in enumerate(V):
            a = Art(W, H)
            for m in ("ink", "fill"):
                a.mode = m
                if y == 0: bun(a); wrap(a) if m == "x" else None; head(a, {"face": fc})
                elif y > 0: bun_turned(a, y); neck(a); head_turned(a, y, fc)
                else: neck(a); head_turned(a, y, fc); bun_turned(a, y)
            a.mode = None; varnish(a); o.over(a, (i % 7) * w - 330, (i // 7 + 2 * j) * h - 190)
    o.save(out, scale=.5)


if __name__ == "__main__":
    if sys.argv[1] == "heads": _sheet_heads(sys.argv[2], tuple(sys.argv[3:]) or ("neutral",))
    else: _sheet_body(sys.argv[2])
