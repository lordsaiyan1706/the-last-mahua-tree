"""
The pictures that paint themselves while a place is loading (game/src/wall_picture.gd): one for each chapter, one for the title screen.
Every stroke is remembered in the order in which it was made: <name>_order.png holds, for each pixel, when it was painted (black first, white last).
Marks as in gond.py: dots, dashes, lines, chains, triangles, diamonds. No meaning is claimed for any of them.   python3 art/studio/wall_pictures.py [name]
"""
import os, sys, math
from multiprocessing import Pool
from PIL import Image
import skia
import gond as G
from gond import *
from kit import to_path
OUT = f"{ROOT}/game/assets/ui/walls"; W, H, FLOOR = 2400, 1080, 790      # a computer sees x 240..2160, a long phone all of it


class Wall(Art):
    """Remembers when each stroke was made. Large shapes are filled from left to right, as a brush would."""
    def __init__(self): super().__init__(W, H); self.o = Art(W, H); self.n = 1
    def _when(self, draw, x0, x1):
        k = max(1, int((x1 - x0) / 26))
        for i in range(k):
            p = skia.Paint(Color=skia.Color(self.n & 255, self.n >> 8, 255)); p.setAntiAlias(False); self.n += 1; self.o.c.save()
            if k > 1: self.o.c.clipRect(skia.Rect.MakeLTRB(x0 + (x1 - x0) * i / k - 1, 0, x0 + (x1 - x0) * (i + 1) / k + 1, H))
            draw(p); self.o.c.restore()
    def fill(self, pts, c, a=1.0, **k): super().fill(pts, c, a, **k); P = np.asarray(pts, float); self._when(lambda p: self.o.c.drawPath(to_path(pts), self._fat(p)), P[:, 0].min(), P[:, 0].max())
    def line(self, pts, c, w, a=1.0, closed=False, **k):
        super().line(pts, c, w, a, closed, **k)
        def d(p): p.setStyle(skia.Paint.kStroke_Style); p.setStrokeWidth(w + 3); self.o.c.drawPath(to_path(pts, closed), p)
        self._when(d, 0, 1)
    def dot(self, x, y, r, c, a=1.0, **k): super().dot(x, y, r, c, a, **k); self._when(lambda p: self.o.c.drawCircle(float(x), float(y), float(r) + 1.5, p), 0, 1)
    def _fat(self, p): p.setStyle(skia.Paint.kStrokeAndFill_Style); p.setStrokeWidth(3); return p


def bands(m, k):
    """The painted bands above and below, and the ground everyone stands on."""
    c = ((RED, YELLOW, WHITE, TEAL), (BLUE, TEAL, WHITE, YELLOW), (GREEN, YELLOW, WHITE, ORANGE), (ROSE, BLUE, WHITE, TEAL), (ORANGE, YELLOW, WHITE, RED))[k]; L = lambda y, w=0: np.array([[x, y + w * math.sin(x / 210 + k)] for x in range(-10, W + 20, 30)], float)
    for y, kind, col_, r, g in ((34, "line", c[0], 9, 0), (54, "dot", c[2], 4.6, 17), (80, "tooth", [c[1], c[2], c[0]], 11, 34), (106, "dot", c[2], 4.6, 17), (124, "line", c[1], 6, 0)): row(m, L(y), kind, col_, r, g, k)
    for y, kind, col_, r, g in ((FLOOR + 8, "line", c[0], 9, 0), (FLOOR + 28, "dot", c[2], 4.6, 17), (FLOOR + 48, "dash", c[3], 5.0, 26)): row(m, L(y, 4), kind, col_, r, g, k + 3)
    for y, kind, col_, r, g in ((1046, "line", c[0], 9, 0), (1026, "dot", c[2], 4.6, 17), (1000, "diamond", [c[1], c[3], c[2]], 11, 34), (974, "dot", c[2], 4.6, 17)): row(m, L(y), kind, col_, r, g, k)
    m.base = m.n                                          # the bands grow from the middle outwards, while the picture is painted


def bloom(m, x, y, q, c=WHITE, heart=ORANGE, g0=.3):
    for t in range(5): g = t * 1.2566 + g0; m.fill(kit.stroke_poly(np.array([(x, y), (x + q * .55 * math.cos(g), y + q * .55 * math.sin(g)), (x + q * math.cos(g), y + q * math.sin(g))]), [q * .30, q * .62, q * .50]), c, .96)
    m.dot(x, y, q * .26, heart)


def bough(m, P, w, c=RED, leaf=(GREEN, YELLOW, TEAL), q=34, every=30):
    B = spline(P, False); m.fill(kit.stroke_poly(B, np.linspace(w, w * .25, len(B))), c); row(m, B, "dot", WHITE, max(2.4, w * .14), max(10, w * .7), 2); S = resample(B, every); N = normals(S)
    for j in range(2, len(S)):
        d = S[j] - S[j - 1]; d = d / (np.linalg.norm(d) + 1e-6)
        for s in (-1, 1): e = S[j] + (N[j] * s * .85 + d * .5) * q; m.fill(kit.stroke_poly(np.array([S[j], (S[j] + e) / 2, e]), [2, q * .5, 1.5]), leaf[(j + (s > 0)) % len(leaf)], .96); m.line(np.array([S[j], S[j] * .2 + e * .8]), WHITE, 2, .9)
    return S


def plant(m, x, h, c, seed=0):
    r = RG(seed)
    for j in range(-3, 4): e = np.array([x + j * h * .20 + r.normal(0, 4), FLOOR - h * (1 - .055 * j * j)]); M = spline([(x + j * 4, FLOOR), (x + j * h * .08, FLOOR - h * .5), e], False); m.fill(kit.stroke_poly(M, [3, h * .10, 2]), c[abs(j) % len(c)], .95); row(m, M[2:-2], "dot", WHITE, 2.4, 11, j + 4)


def wings(m, x, y, s, c, c2, tilt=0.0):
    """A butterfly."""
    R = lambda P: np.array([(x + (u * math.cos(tilt) - v * math.sin(tilt)) * s, y + (u * math.sin(tilt) + v * math.cos(tilt)) * s) for u, v in P])
    for d in (-1, 1): flat(m, R(spline([(0, 0), (d * 26, -44), (d * 66, -52), (d * 60, -14), (d * 12, 6)])), c, [("dot", WHITE, 2.4 * s, 9 * s), ("dash", c2, 2.2 * s, 11 * s)], w=2.8 * s, gap=9 * s); flat(m, R(spline([(0, 2), (d * 40, 6), (d * 46, 38), (d * 18, 44)])), c2, [("dot", WHITE, 2.2 * s, 9 * s)], w=2.6 * s, gap=9 * s)
    m.brush(R([(0, -18), (0, 8), (0, 34)]), [5 * s, 9 * s, 3 * s], YELLOW)


def hut(m, x, w, h, wall, roof, k):
    y = FLOOR; P = np.array([(x - w / 2, y), (x - w / 2, y - h * .56), (x + w / 2, y - h * .56), (x + w / 2, y)], float); m.fill(P, wall, .95); L = lambda v: np.array([(x - w / 2 + 6, y - h * v), (x + w / 2 - 6, y - h * v)])
    for v, kind, c, r, g in ((.51, "tooth", [WHITE, YELLOW], 9, 26), (.45, "line", WHITE, 4, 0), (.16, "line", WHITE, 4, 0), (.10, "diamond", [YELLOW, WHITE, ORANGE], 9, 28), (.03, "dot", WHITE, 4, 15)): row(m, L(v), kind, c, r, g, k)
    D = np.array([(x - w * .11, y), (x - w * .11, y - h * .37), (x + w * .11, y - h * .37), (x + w * .11, y)], float); m.fill(D, BLACK); m.line(D, WHITE, 4); (bird_, fish_)[k % 2](m, x - w * .30, y - h * (.20 if k % 2 == 0 else .29), h * .0021, YELLOW, WHITE); deer_(m, x + w * .31, y - h * .175, h * .00105, WHITE, RED, True)
    T = np.array([(x - w * .62, y - h * .53), (x - w * .36, y - h), (x + w * .36, y - h), (x + w * .62, y - h * .53)], float); m.fill(T, roof, .95)
    for j in range(5): u = j / 5 + .08; a_ = T[0] * (1 - u) + T[1] * u; b_ = T[3] * (1 - u) + T[2] * u; row(m, np.array([a_ + (8, 0), b_ - (8, 0)]), "dash" if j % 2 else "bar", (WHITE, YELLOW)[j % 2], 3, 15, j)


def jar(m, x, y, q, c, k):
    P = spline([(x + u * q, y + v * q, *w) for u, v, *w in ((-24, 0), (-54, -36), (-52, -70), (-24, -98), (-26, -110, 1), (26, -110, 1), (24, -98), (52, -70), (54, -36), (24, 0))]); m.fill(P, c, .95)
    for v, kind, c_, r, g in ((-80, "dot", WHITE, 3, 11), (-58, ("tooth", "diamond", "bar")[k % 3], [WHITE, YELLOW], 7, 18), (-36, "line", YELLOW, 3.4, 0), (-22, "dot", WHITE, 3, 11)): t = np.interp(v, [-98, -70, -36, 0], [24, 50, 52, 26]) - 5; row(m, np.array([(x - t * q, y + v * q), (x, y + (v + 6) * q), (x + t * q, y + v * q)]), kind, c_, r * q, g * q, k)
    m.brush(np.r_[P, P[:1]], [3, 3.4, 3], WHITE)


# ------------------------------------------------------------------ the pictures

def title(m): bands(m, 0); tree_(m, 1200, FLOOR, 640, RED, (GREEN, YELLOW, TEAL), 1, 1.5); deer_(m, 800, FLOOR, 1.25, ORANGE); deer_(m, 1600, FLOOR, 1.25, WHITE, RED, True, seed=4); tree_(m, 380, FLOOR, 420, YELLOW, (TEAL, GREEN, WHITE), 2, 1.2); tree_(m, 2020, FLOOR, 420, YELLOW, (TEAL, GREEN, WHITE), 3, 1.2); bird_(m, 610, 330, 1.1, BLUE, YELLOW); bird_(m, 1800, 320, 1.1, ROSE, YELLOW, True, 5, TEAL)

def chapter1(m):
    bands(m, 0); tree_(m, 760, FLOOR, 640, RED, (YELLOW, GREEN, ORANGE), 1, 1.45); r = RG(4)
    for i in range(13): bloom(m, 1010 + i * 62 + r.normal(0, 14), 240 + i * 24 + 70 * math.sin(i * 1.3), 25 - i * .5, WHITE, ORANGE, i)
    deer_(m, 1440, FLOOR, 1.15, ORANGE, seed=2); deer_(m, 1650, FLOOR, .72, YELLOW, RED, True, False, 5); plant(m, 1190, 120, (TEAL, BLUE), 1); plant(m, 1850, 150, (RED, ORANGE), 2); tree_(m, 2120, FLOOR, 430, YELLOW, (GREEN, TEAL, WHITE), 5, 1.1); plant(m, 330, 140, (GREEN, TEAL), 3); bird_(m, 1560, 330, 1.0, BLUE, YELLOW, True)

def chapter2(m):
    bands(m, 1); X = np.arange(-10, W + 20, 24.0)
    for y, kind, c, r, g in ((300, "dot", WHITE, 5, 19), (324, "dash", TEAL, 5.6, 32), (346, "dot", YELLOW, 4.4, 18), (560, "dash", BLUE, 6, 34), (582, "dot", WHITE, 4.4, 18), (728, "dot", TEAL, 5, 19), (750, "dash", WHITE, 4.8, 30)): row(m, np.c_[X, y + 16 * np.sin(X / 260)], kind, c, r, g, int(y))
    for x, y, s, c, c2, f, k in ((760, 452, 2.3, ORANGE, YELLOW, 0, 1), (1190, 470, 1.7, TEAL, ROSE, 0, 2), (1560, 440, 2.5, ROSE, YELLOW, 1, 3), (960, 660, 1.6, YELLOW, RED, 0, 4), (1330, 668, 2.0, ORANGE, WHITE, 1, 5), (1760, 664, 1.5, TEAL, YELLOW, 1, 6), (330, 470, 1.9, YELLOW, ORANGE, 0, 7), (560, 664, 1.4, ROSE, WHITE, 0, 8), (2060, 460, 1.9, ORANGE, YELLOW, 1, 9)): fish_(m, x, y, s, c, c2, bool(f), k)
    bird_(m, 1010, 280, 1.15, BLUE, ORANGE); bird_(m, 1450, 284, 1.0, TEAL, YELLOW, True, 3); [plant(m, x, h, c, x) for x, h, c in ((180, 100, (GREEN, TEAL)), (2230, 100, (GREEN, TEAL)))]

def stairs(m):
    bands(m, 1); n = 6
    for i in range(n):
        x0, x1, y = 640 + i * 96, 1800, FLOOR - i * 84; P = np.array([(x0, y), (x0, y - 78), (x1, y - 78), (x1, y)], float); m.fill(P, (RED, (150, 70, 44))[i % 2], .93); L = lambda v: np.array([(x0 + 10, y - v), (x1 - 10, y - v)])
        row(m, L(68), "line", WHITE, 4); row(m, L(44), ("tooth", "diamond")[i % 2], [YELLOW, WHITE, ORANGE], 9, 28, i); row(m, L(16), "dot", WHITE, 4, 16, i)
    for j in range(7): x = 1470 + j * 26; row(m, np.array([(x, 300), (x, FLOOR - 4)]), "dash" if j % 2 else "dot", (WHITE, TEAL, BLUE)[j % 3], 6, (20, 32)[j % 2], j)
    for i, (x, q, c) in enumerate(((700, 1.0, ORANGE), (888, 1.0, TEAL), (1082, 1.0, YELLOW))): jar(m, x - 10, FLOOR - 84 * (i * 2 + 1) + 6, .72, c, i)
    bird_(m, 1290, FLOOR - 498, 1.1, BLUE, YELLOW); tree_(m, 420, FLOOR, 520, YELLOW, (GREEN, TEAL, WHITE), 2, 1.2); tree_(m, 2020, FLOOR, 560, RED, (GREEN, YELLOW, TEAL), 3, 1.2); plant(m, 180, 130, (TEAL, BLUE), 3); plant(m, 2270, 130, (RED, ORANGE), 4)

def chapter3(m):
    bands(m, 2); r = RG(7)
    for i, x in enumerate((130, 300, 390, 560, 690, 1010, 1090, 1390, 1500, 1730, 1830, 2010, 2130, 2290)):
        lean = r.normal(0, 26); w = r.uniform(24, 38); top = r.uniform(170, 250); c = (GREEN, YELLOW, TEAL)[i % 3]; k = 6
        for j in range(k):
            a_, b_ = [np.array([x + lean * t * t, FLOOR + (top - FLOOR) * t]) for t in (j / k, (j + .94) / k)]; m.fill(np.array([a_ + (-w / 2, 0), b_ + (-w * .44, 0), b_ + (w * .44, 0), a_ + (w / 2, 0)]), c, .94); row(m, np.array([a_ - (0, 8), b_ + (0, 8)]), "dot" if i % 2 else "bar", WHITE, 3.4, 15, j); m.brush(np.array([b_ + (-w * .56, 0), b_ + (w * .56, 0)]), [5, 5], RED)
            if j > 2:
                for s in (-1, 1): e = b_ + (s * r.uniform(50, 78), r.uniform(-34, 6)); m.fill(kit.stroke_poly(np.array([b_, (b_ + e) / 2 - (0, 9), e]), [3, 17, 2]), (YELLOW, GREEN, ORANGE)[(i + j) % 3], .96)
    wings(m, 850, 420, 1.7, ROSE, YELLOW, -.15); wings(m, 1245, 330, 2.1, WHITE, BLUE, .1); wings(m, 1615, 450, 1.6, ORANGE, TEAL, .2); deer_(m, 860, FLOOR, 1.05, ORANGE); deer_(m, 1250, FLOOR, 1.05, WHITE, RED, True, seed=3); deer_(m, 1610, FLOOR, .7, YELLOW, RED, True, False, 5)

def chapter4(m):
    bands(m, 3); r = RG(3)
    for x, h, c, l in ((200, 560, BLUE, (TEAL, ROSE, WHITE)), (640, 620, RED, (ROSE, ORANGE, YELLOW)), (1690, 620, RED, (ROSE, ORANGE, YELLOW)), (2160, 560, BLUE, (TEAL, ROSE, WHITE))): tree_(m, x, FLOOR, h, c, l, x, 1.25, None)
    deer_(m, 1170, FLOOR, 1.9, WHITE, TEAL, seed=2)
    for _ in range(46): x, y = r.uniform(880, 1480), r.uniform(180, 700); m.dot(x, y, r.uniform(4, 9), YELLOW); m.dot(x, y, 2.4, WHITE)
    bird_(m, 960, FLOOR, 1.1, TEAL, YELLOW); plant(m, 1400, 130, (BLUE, TEAL), 2)

def garden(m):
    bands(m, 3); x, y = 1200, 262; m.dot(x, y, 62, (236, 232, 214)); row(m, np.array([(x + 84 * math.cos(t), y + 84 * math.sin(t)) for t in np.linspace(0, 6.283, 60)]), "dot", WHITE, 4.6, 19, 1)
    for i, (x, h, c, c2) in enumerate(((330, 380, TEAL, BLUE), (600, 500, ROSE, WHITE), (900, 390, BLUE, TEAL), (1200, 300, ORANGE, YELLOW), (1500, 390, BLUE, TEAL), (1800, 500, ROSE, WHITE), (2070, 380, TEAL, BLUE))):
        s = -1 if x < 1200 else 1; T = spline([(x, FLOOR), (x + s * 26, FLOOR - h * .5), (x, FLOOR - h + 60)], False); m.fill(kit.stroke_poly(T, [15, 10, 7]), GREEN); row(m, T, "dot", WHITE, 2.8, 13)
        for j in (.28, .52): p = T[int(j * len(T))]; [m.fill(kit.stroke_poly(np.array([p, p + (d * 44, -26), p + (d * 88, -24)]), [4, 34, 2]), (GREEN, TEAL)[d > 0], .96) or row(m, np.array([p + (d * 8, -5), p + (d * 80, -24)]), "dot", WHITE, 2.6, 11) for d in (-1, 1)]
        top = np.array([x, FLOOR - h + 66.0]); q = h * .30
        for d in (-1.05, 1.05, -.55, .55, 0): e = top + (math.sin(d) * q, -math.cos(d) * q); M = np.array([top, (top + e) / 2 + (math.sin(d) * q * .12, 0), e]); m.fill(kit.stroke_poly(spline(M, False), [6, q * .40, 2]), c if abs(d) != .55 else c2, .96); row(m, M * .84 + top * .16, "dot", WHITE if abs(d) != .55 else RED, 3, 13)
        m.dot(*top, 11, YELLOW)

def chapter5(m):
    bands(m, 0); hut(m, 760, 480, 470, RED, YELLOW, 0); hut(m, 1330, 560, 540, (60, 96, 130), ORANGE, 1); hut(m, 230, 330, 360, (170, 92, 44), YELLOW, 2); hut(m, 2180, 330, 360, (170, 92, 44), YELLOW, 3); tree_(m, 1800, FLOOR, 540, YELLOW, (GREEN, TEAL, WHITE), 4, 1.15)
    for i, (x, q, c) in enumerate(((1036, .74, ORANGE), (1650, .8, TEAL))): jar(m, x, FLOOR, q, c, i)
    bird_(m, 780, FLOOR - 468, 1.0, BLUE, YELLOW); bird_(m, 1300, FLOOR - 538, 1.0, ROSE, YELLOW, True, 4, TEAL); bird_(m, 1440, FLOOR - 538, .8, TEAL, YELLOW)

def well(m):
    bands(m, 0); n = 7
    for i in range(n):
        w, y = 1300 - i * 172, 210 + i * 76; P = np.array([(1200 - w / 2, y), (1200 + w / 2, y), (1200 + w / 2, y + 70), (1200 - w / 2, y + 70)]); m.fill(P, (RED, (150, 70, 44), (170, 92, 44))[i % 3], .93)
        for s in (-1, 1): L = lambda v: np.array([(1200 + s * (w / 2 - 8), y + v), (1200 + s * (w / 2 - 80 if i < n - 1 else 6), y + v)]); row(m, L(12), "line", WHITE, 4); row(m, L(38), "tooth", [YELLOW, WHITE], 9, 24, i); row(m, L(60), "dot", WHITE, 4, 14, i)
        if i < n - 1: row(m, np.array([(1200 - w / 2 + 92, y + 40), (1200 + w / 2 - 92, y + 40)]), ("dot", "dash", "diamond")[i % 3], (WHITE, YELLOW, [ORANGE, TEAL, WHITE])[i % 3], (5, 5.4, 10)[i % 3], (19, 30, 32)[i % 3], i)
    for j in range(3): row(m, np.array([(1096, 690 + j * 22), (1304, 690 + j * 22)]), ("dash", "dot", "dash")[j], (WHITE, TEAL, BLUE)[j], 5.4, 26, j)
    fish_(m, 1200, 758, .7, ORANGE, YELLOW)
    for s in (-1, 1): tree_(m, 1200 + s * 800, FLOOR, 520, YELLOW, (GREEN, TEAL, WHITE), 4 + s, 1.15); jar(m, 1200 + s * 560, FLOOR, 1.0, (TEAL, ORANGE)[s > 0], 1 + s); bird_(m, 1200 + s * 470, 206, 1.0, BLUE if s < 0 else ROSE, YELLOW, s > 0); plant(m, 1200 + s * 1060, 140, (RED, ORANGE), 5 + s)

def chapter6(m):
    bands(m, 4)
    for s in (-1, 1):
        for a_, b_, w in ((400, 60, 34), (290, 20, 40)): P = spline([(1200 + s * 40, 640), (1200 + s * a_ * .42, 700 - b_ * .3), (1200 + s * a_ * .8, 742 - b_), (1200 + s * a_, FLOOR - 4)], False); m.fill(kit.stroke_poly(P, np.linspace(w, 8, len(P))), (RED, (150, 70, 44), ORANGE)[w % 3]); row(m, P, "dot", WHITE, 4, 17, w)
    tree_(m, 1200, FLOOR, 640, RED, (YELLOW, ORANGE, GREEN), 8, 1.9)
    for s in (-1, 1): deer_(m, 1200 + s * 590, FLOOR, 1.0, WHITE if s < 0 else ORANGE, RED if s < 0 else WHITE, s > 0, seed=6 + s); tree_(m, 1200 + s * 930, FLOOR, 430, YELLOW, (GREEN, TEAL, WHITE), 6 + s, 1.1); bird_(m, 1200 + s * 420, 330, 1.05, BLUE if s < 0 else ROSE, YELLOW, s > 0, 2, TEAL)
    for i in range(6): bloom(m, 1200 + (-1) ** i * (90 + i * 58), 210 + i * 34, 26, WHITE, ORANGE, i)


def wall():
    """The bare wall: clay smoothed by hand, a little uneven."""
    a = Art(1200, 540); yy, xx = np.mgrid[0:540, 0:1200].astype(float); n = noise(xx / 160, yy / 90, 3) * .55 + noise(xx / 34 + 9, yy / 20, 3) * .3 + noise(xx / 7, yy / 5 + 4, 2) * .15; a.px[..., :3] = np.clip(np.array([150, 104, 76]) * (.62 + .76 * n[..., None]), 0, 255).astype(np.uint8); a.px[..., 3] = 255; r = RG(2)
    for _ in range(420): x, y, g = r.uniform(0, 1200), r.uniform(0, 540), r.uniform(-.5, .5); t = np.linspace(-1, 1, 7); q = r.uniform(40, 120); k = 1 + r.normal(0, .16); c = np.clip(a.px[int(y), int(x), :3] * k, 0, 255); a.brush(np.c_[x + t * q, y + g * t * q * .5 - 16 * (1 - t * t)], [2, r.uniform(8, 22), 2], c, .30, blur=1.5)
    return a


def run(name):
    if name == "wall": Image.fromarray(wall().px[..., :3]).save(f"{OUT}/wall.webp", quality=88); return name
    m = Wall(); globals()[name](m); base = m.base; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); p = m.px.astype(np.float32); A = p[..., 3:4] / 255; c = np.where(A > 0, p[..., :3] / np.maximum(A, .004), 0)
    n = noise(xx / 26, yy / 15 + 3, 3) * .6 + noise(xx / 6, yy / 5, 1) * .4; c *= (.80 + .36 * noise(xx / 60 + 5, yy / 11, 3))[..., None]; A = A[..., 0] * (1 - .34 * step(.62, .84, n)); Image.fromarray(np.dstack([np.clip(c, 0, 255), A * 255]).astype(np.uint8), "RGBA").save(f"{OUT}/{name}.webp", quality=86, method=5)
    o = m.o.px.astype(int); k = np.where(o[..., 3] > 0, o[..., 0] + 256 * o[..., 1], 0); k = np.where(k == 0, ndi.maximum_filter(k, 9), k)      # soft edges belong to the stroke beside them
    t = np.where(k < base, np.abs(xx - W / 2) / (W / 2) * .92, np.clip((k - base) / (m.n - base), 0, 1)); Image.fromarray((t * 255).round().astype(np.uint8)[::2, ::2], "L").save(f"{OUT}/{name}_order.png", optimize=True); return f"{name}: {m.n} strokes"


def splash():
    """The very first thing seen, before the game itself can draw: the finished picture of the title screen, as the lamp shows it."""
    w = np.asarray(Image.open(f"{OUT}/wall.webp").convert("RGB").resize((W, H), Image.BICUBIC)).astype(float) / 255 * (.42, .36, .32); q = np.asarray(Image.open(f"{OUT}/title.webp").convert("RGBA")).astype(float) / 255; c = w * (1 - q[..., 3:]) + q[..., :3] * q[..., 3:]
    yy, xx = np.mgrid[0:H, 0:W].astype(float); L = np.exp(-.85 * (((xx - W / 2) / (H * .98)) ** 2 + ((yy - H * .6) / (H * .66)) ** 2))[..., None]; c *= np.array([.16, .16, .22]) * (1 - L) + np.array([1.16, 1.02, .84]) * L
    Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)[:, 240:2160]).resize((1280, 720), Image.LANCZOS).quantize(192, dither=Image.Dither.FLOYDSTEINBERG).save(f"{OUT}/splash.png", optimize=True)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); want = sys.argv[1] if len(sys.argv) > 1 else ""
    with Pool(4) as p: [print(q) for q in p.imap_unordered(run, [j for j in ("wall", "title", "chapter1", "chapter2", "stairs", "chapter3", "chapter4", "garden", "chapter5", "well", "chapter6") if want in j])]
    splash()
