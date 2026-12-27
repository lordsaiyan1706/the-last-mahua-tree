"""
Character specification boards:   python3 art/studio/boards.py
Every figure on every board is rendered from the same source as the game parts, so the boards cannot disagree.
"""
import os, sys, importlib
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
WORK, OUT = f"{ROOT}/art/_work/boards", f"{ROOT}/art/concepts"
FACE = skia.Typeface.MakeFromFile(os.path.join(os.path.dirname(os.path.abspath(__file__)), "fonts", "Alegreya.ttf"))
LINEAR = skia.SamplingOptions(skia.FilterMode.kLinear, skia.MipmapMode.kLinear)
BG = mix(TEAL, INK, .42)


def text(b, s, x, y, size=34, c=IVORY, align="left", a=1.0):
    f = skia.Font(FACE, size); f.setEdging(skia.Font.Edging.kAntiAlias)
    w = f.measureText(s)
    b.c.drawString(s, x - (w / 2 if align == "center" else w if align == "right" else 0), y, f, paint(c, a))
    return w


def para(b, s, x, y, width, size=30, c=IVORY, lead=1.3):
    f = skia.Font(FACE, size); line = ""
    for word in s.split():
        if f.measureText(line + " " + word) > width and line:
            text(b, line, x, y, size, c); y += size * lead; line = word
        else: line = (line + " " + word).strip()
    text(b, line, x, y, size, c)
    return y + size * lead


def board(w, h, title, sub):
    b = Art(w, h); b.c.drawPaint(paint(BG))
    halo_glow(b, w * .5, h * .55, h * .95, mix(TEAL, LEAF, .45), .5)
    text(b, title, 60, 92, 66, MUSTARD); text(b, sub, 62, 142, 34, IVORY, a=.8)
    b.line(np.array([[60, 168], [w - 60, 168]]), OCHRE, 3, .7)
    return b


def load(n): return skia.Image.open(f"{WORK}/{n}.png")


def pic(b, im, x, y, scale, src=None):
    """Draw with the point (src x, src y) of the picture landing on (x, y)."""
    sx, sy = src or (0, 0)
    b.c.drawImageRect(im, skia.Rect.MakeWH(im.width(), im.height()), skia.Rect.MakeXYWH(x - sx * scale, y - sy * scale, im.width() * scale, im.height() * scale), LINEAR)


def lens(b, im, cx, cy, r, sx, sy, zoom):
    p = skia.Path(); p.addCircle(cx, cy, r)
    b.c.save(); b.c.clipPath(p, True); b.c.drawPaint(paint(mix(TEAL, FOREST, .4))); pic(b, im, cx, cy, zoom, (sx, sy)); b.c.restore()
    b.c.drawCircle(cx, cy, r, paint(MUSTARD, stroke=5))


def done(b, name):
    os.makedirs(os.path.dirname(f"{OUT}/{name}"), exist_ok=True)
    b.save(f"{OUT}/{name}", quality=92); return name


T = dict(key="traveller", title="The Traveller", views=("front", "three_quarter", "side", "rear"), poses=("stand", "walk", "run", "jump"), cx=650)
B = dict(key="baghdev", title="Baghdev", views=("front", "three_quarter", "side", "rear"), poses=("stand", "walk", "stride"), cx=850)
NAMES = {"three_quarter": "three-quarter", "stand": "neutral stand", "stride": "long stride", "run": "run", "jump": "jump", "walk": "walk"}


def render(j):
    key, kind, n = j
    m = importlib.import_module(key)
    a = {"view": lambda: m.view(n), "pose": lambda: m.draw(n), "face": lambda: m.draw({**(m.POSES["stand"]), "face": n})}[kind]()
    a.save(f"{WORK}/{key}_{kind}_{n}.png")
    s = Art(a.w, a.h); s.px[..., 3] = a.px[..., 3]; s.px[..., :3] = (np.array(CREAM) * (a.px[..., 3:4] / 255.0)).astype(np.uint8)
    if kind != "face": s.save(f"{WORK}/{key}_{kind}_{n}_sil.png")


# ------------------------------------------------------------------ boards shared by both

def turnaround(C):
    m = importlib.import_module(C["key"]); trav = C["key"] == "traveller"
    W, H = (3400, 1500) if trav else (4300, 1500)
    b = board(W, H, f"{C['title']}: turnaround", "One set of measurements in every view. The guide lines are the landmarks each view is drawn to.")
    k, base = (.72, 1390) if trav else (.80, 1390)
    marks = [(176, "crown"), (377, "eyes"), (563, "chin"), (640, "shoulder"), (880, "waist"), (1120, "hem"), (1232, "knee"), (1492, "sole")] if trav else \
            [(244, "ear"), (308, "shoulder"), (462, "eyes"), (712, "chin"), (806, "belly"), (1034, "wrist"), (1236, "sole")]
    for y, n in marks:
        yy = base - (m.FEET - y) * k
        b.line(np.array([[60, yy], [W - 60, yy]]), OCHRE, 2, .38); text(b, n, 66, yy - 8, 27, MUSTARD, a=.9)
    xs = (560, 1330, 2230, 2950) if trav else (560, 1430, 2700, 3850)
    for x, v in zip(xs, C["views"]):
        im = load(f"{C['key']}_view_{v}")
        if v == "side": pic(b, im, x, base, k, ((998, 1692) if trav else (1260, 160 + m.FEET)))
        else: pic(b, im, x, base, k, (C["cx"], m.FEET))
        text(b, NAMES.get(v, v), x, 1462, 38, IVORY, "center")
    return done(b, f"{C['key']}/1_turnaround.webp")


def poses(C):
    trav = C["key"] == "traveller"; m = importlib.import_module(C["key"])
    W, H = (4000, 1900) if trav else (3000, 2900)
    b = board(W, H, f"{C['title']}: poses", "The same parts turned at their joints. Nothing is redrawn between poses. Silhouettes below test each pose on its own." if trav else "The same parts turned at their joints. The shoulder blade slides; the tail follows late; the head stays level.")
    for i, p in enumerate(C["poses"]):
        im, si = load(f"{C['key']}_pose_{p}"), load(f"{C['key']}_pose_{p}_sil")
        if trav:
            x, g = 530 + i * 1000, 1330
            pic(b, im, x, g, .64, (998, m.GROUND)); pic(b, si, x, 1800, .22, (998, m.GROUND))
            b.line(np.array([[x - 400, g + 4], [x + 420, g + 4]]), OCHRE, 3, .6); text(b, NAMES.get(p, p), x, 1392, 40, IVORY, "center")
        else:
            g = 1010 + i * 880
            pic(b, im, 1010, g, .66, (1260, m.GROUND)); pic(b, si, 2480, g, .30, (1260, m.GROUND))
            b.line(np.array([[160, g + 4], [1900, g + 4]]), OCHRE, 3, .6); text(b, NAMES.get(p, p), 160, g + 52, 42)
    return done(b, f"{C['key']}/2_poses.webp")


def faces(C):
    trav = C["key"] == "traveller"; m = importlib.import_module(C["key"])
    E = list(m.EXPRESSIONS)
    use = {"neutral": "default", "curious": "discoveries, looking up", "determined": "running, pushing", "joyful": "restoring, animals return", "worried": "danger, heights", "sad": "the faded tree", "effort": "climbing, landing", "resting": "blink, idle, listening",
           "calm": "default", "watchful": "watching from afar", "listening": "ears turn before the head", "gentle": "recognition", "stern": "a warning look, never a snarl", "weary": "while the forest fades", "slow blink": "ease; how cats show trust"}
    cols = 4; rows = math.ceil(len(E) / cols)
    b = board(3200, 260 + rows * 760, f"{C['title']}: expressions", "Only eyelid, gaze, brow and mouth move. Skull, hair and jewellery never change." if trav else "Small changes only: eyelid, brow, ears and mouth corner. His mouth stays closed in every expression.")
    src = skia.Rect.MakeXYWH(640, 330, 580, 480) if trav else skia.Rect.MakeXYWH(1600, 300, 740, 612)
    for i, e in enumerate(E):
        x, y = 60 + (i % cols) * 775, 220 + (i // cols) * 760
        d = skia.Rect.MakeXYWH(x, y, 730, 604); rr = skia.RRect.MakeRectXY(d, 28, 28)
        b.c.save(); b.c.clipRRect(rr, True); b.c.drawPaint(paint(mix(TEAL, FOREST, .45))); b.c.drawImageRect(load(f"{C['key']}_face_{e}"), src, d, LINEAR); b.c.restore()
        b.c.drawRRect(rr, paint(OCHRE, .8, stroke=4))
        text(b, e, x + 8, y + 652, 44, MUSTARD); text(b, use[e], x + 8, y + 692, 31, a=.85)
    return done(b, f"{C['key']}/3_expressions.webp")


def silhouettes(C):
    """Clean silhouettes, then old and new at real game size on the real background."""
    from PIL import Image
    trav = C["key"] == "traveller"; m = importlib.import_module(C["key"])
    W, H = 3400, (2090 if trav else 1640)
    b = board(W, H, f"{C['title']}: silhouette and size test", "Top: every view and pose as a flat shape. Below: original and refined at game sizes on the real forest layers.")
    items = [("view", v) for v in C["views"]] + [("pose", p) for p in C["poses"][1:]]
    k = .33 if trav else .205
    for i, (kind, n) in enumerate(items):
        x = 40 + (i + (.44 if trav else .52)) * (W - 120) / len(items); im = load(f"{C['key']}_{kind}_{n}_sil")
        full = kind == "pose" or n == "side"
        pic(b, im, x, 900 if trav else 640, k, ((998 if trav else 1260), m.GROUND) if full else (C["cx"], m.FEET))
        text(b, NAMES.get(n, n), x, 960 if trav else 710, 34, IVORY, "center")
    y0 = 1010 if trav else 780
    bg = Image.new("RGBA", (4096, 1800))
    for l in ("sky", "far", "mid", "plants", "ground"): bg.alpha_composite(Image.open(f"{ROOT}/game/assets/environment/forest/{l}.webp").convert("RGBA"))
    old = Image.open(f"{ROOT}/art/_work/{C['key']}_v1.png"); new = Image.open(f"{WORK}/{C['key']}_pose_stand.png")
    gy = lambda x: 1376 + max(0, x - 2300) * .0
    unit = 233 / 1316 if trav else 277 / 928                                         # source px to game px
    x = 1390 if trav else 1160
    for size, tag in ((1, "game size"), (.5, "half"), (.27, "distant")):
        for art_, foot, ox, name in ((old, m.FEET, 668 if trav else 960, "original"), (new, m.GROUND, 998 if trav else 1260, "refined")):
            s = unit * size; q = art_.convert("RGBa").resize((round(art_.width * s), round(art_.height * s)), Image.LANCZOS).convert("RGBA")
            bg.alpha_composite(q, (int(x - ox * s), int(gy(x) - foot * s))); x += (250 if trav else 660) * (size * .9 + .1)
    crop = bg.crop((1230, 1090, 2310, 1420)) if trav else bg.crop((800, 1000, 3100, 1420))
    zoom = 3280 / crop.width
    big = crop.resize((3280, round(crop.height * zoom)), Image.LANCZOS)
    hh = min(big.height, H - y0 - 90); big = big.crop((0, big.height - hh, 3280, big.height)); big.save(f"{WORK}/{C['key']}_size.png")
    b.c.drawImage(skia.Image.open(f"{WORK}/{C['key']}_size.png"), 60, y0)
    b.c.drawRect(skia.Rect.MakeXYWH(60, y0, 3280, hh), paint(OCHRE, stroke=4))
    text(b, f"Each pair: original left, refined right. Shown enlarged {zoom:.1f}x: full game size, half{', and far in the distance' if trav else ''}.", 60, y0 + hh + 52, 36)
    return done(b, f"{C['key']}/4_silhouette_and_size.webp")


def joints(C):
    trav = C["key"] == "traveller"; m = importlib.import_module(C["key"])
    W, H = (2900, 2000) if trav else (3600, 1800)
    b = board(W, H, f"{C['title']}: joints and range", "Left: where each part turns. Right: extreme bends, checking that no gap or stray line opens.")
    k, gx, gy = (1.0, 1060, 1900) if trav else (.86, 1130, 1500)
    im = load(f"{C['key']}_pose_stand"); ox = 998 if trav else 1260
    b.c.saveLayerAlpha(None, 150); pic(b, im, gx, gy, k, (ox, m.GROUND)); b.c.restore()
    P = m.POSES["stand"]; dy = m.RIG.drop(P)
    at = {n: m.RIG.point(n, m.JOINTS[n][1], P) for n in m.JOINTS}
    scr = {n: (gx + (p[0] + m.RIG.origin[0] - ox) * k, gy + (p[1] + dy + m.RIG.origin[1] - m.GROUND) * k) for n, p in at.items()}
    skip = {"root", "skirt"} if trav else {"root", "chest"}
    for n, (par, _) in m.JOINTS.items():
        if par and n not in skip and par not in skip: b.line(np.array([scr[par], scr[n]]), GLOW, 5, .8)
    cloth = m.SCARF if trav else m.TAIL
    pts = np.array([(gx + (x + m.RIG.origin[0] - ox) * k, gy + (y + dy + m.RIG.origin[1] - m.GROUND) * k) for x, y in cloth]); b.line(pts, GLOW, 5, .8)
    for q in pts[1:-1]: b.dot(*q, 13, INK); b.dot(*q, 9, TERRA)
    i = 0
    for n, q in scr.items():
        if n in skip: continue
        i += 1; b.dot(*q, 19, INK); b.dot(*q, 15, MUSTARD if "far" not in n else OCHRE); text(b, str(i), q[0], q[1] + 8, 22, INK, "center")
        X = 1700 if trav else 2330
        text(b, f"{i}  {n.replace('_', ' ')}", X + ((i - 1) % 2) * 330, 260 + ((i - 1) // 2) * 48, 34)
    ends = 260 + (i // 2 + 1) * 48
    text(b, f"red dots: bones of the {'scarf' if trav else 'tail'}", X, ends, 34, TERRA)
    im = load(f"{C['key']}_pose_test")
    pic(b, im, 2260 if trav else 2900, 1900 if trav else 1640, .72 if trav else .50, (ox, m.GROUND))
    return done(b, f"{C['key']}/5_joints.webp")


HEX = lambda c: "#%02X%02X%02X" % tuple(int(round(v)) for v in c)


def colours(C):
    trav = C["key"] == "traveller"; m = importlib.import_module(C["key"])
    b = board(3400, 1900, f"{C['title']}: colour and pattern reference", "Base colours before light. Patterns are decoration drawn for this game; they carry no stated meaning.")
    im = load(f"{C['key']}_pose_stand")
    if trav:
        sw = [("tunic, skirt", m.CLOTH), ("scarf, leggings, tie", RED), ("borders", RUST), ("sash, rims, rings", MUSTARD), ("strap, hem", OCHRE), ("basket", m.BASKET), ("dots", CREAM), ("stripe", IVORY), ("hem edge", MOSS), ("skin", SKIN), ("skin, far side", m.SKIN_D), ("hair", m.HAIR), ("ink line", INK), ("outline", IVORY)]
        z = [("Scarf: two dot rows, diamonds between", 640, 925, 1.5), ("Tunic: one sprig per hand-width, dotted border", 1012, 945, 1.6), ("Hem: band, large dots, triangles, green edge", 990, 1270, 1.5), ("Leggings: red, one dot band, two stripes", 975, 1430, 1.5), ("Basket: over-under weave, one triangle band", 790, 1010, 1.4), ("Staff: ringed head, dots, three collars", 1236, 640, 1.6)]
    else:
        sw = [("coat", m.COAT), ("pale fur", m.PALE), ("paws", mix(m.COAT, m.PALE, .5)), ("stripes, ink", INK), ("dots, first row", CREAM), ("line, dots", RED), ("second line", MUSTARD), ("iris", GLOW), ("nose", TERRA), ("outline", IVORY)]
        z = [("Flank: stripe, red line, cream dots, open coat", 1080, 730, 1.2), ("Shoulder: marks fan with the muscle", 1590, 720, 1.2), ("Thigh: stripes curve round the haunch", 870, 770, 1.2), ("Foreleg: bars narrow toward the paw", 1625, 1130, 1.5), ("Tail: rings, dots between, dark tip", 545, 900, 1.3), ("Ear: pale spot, as on real tigers", 1880, 460, 2.2)]
    for i, (n, c) in enumerate(sw):
        x, y = 60 + (i % 7) * 470, 215 + (i // 7) * 200
        b.c.drawRoundRect(skia.Rect.MakeXYWH(x, y, 120, 120), 18, 18, paint(c)); b.c.drawRoundRect(skia.Rect.MakeXYWH(x, y, 120, 120), 18, 18, paint(IVORY, .5, stroke=2))
        text(b, n, x + 138, y + 52, 32); text(b, HEX(c), x + 138, y + 94, 30, MUSTARD)
    for i, (n, sx, sy, zoom) in enumerate(z):
        cx, cy = 330 + i * 548, 960; lens(b, im, cx, cy, 250, sx, sy, zoom); para(b, n, cx - 230, 1268, 470, 33)
    text(b, "How to place it", 60, 1440, 48, MUSTARD)
    rules = (["Large pattern at the hem, small on the tunic, none on skin: the eye goes to the face first.", "Leave open cloth around every motif. If two motifs touch at game size, remove one.", "Dots are never smaller than 1 px on screen: 5.6 px in the source drawing.", "The far arm and leg use the same colours, 42% toward teal."] if trav else
             ["Stripes first. They stay true to a real tiger and carry the design at a distance.", "Around each stripe: red line, cream dots, mustard line, red dots. Then stop and leave open coat.", "Rows follow the stripe, so they bend with the muscle under it.", "Legs on the far side use the same pattern, 44% toward teal."])
    y = 1500
    for r in rules: b.dot(74, y - 10, 7, TERRA); y = para(b, r, 100, y, 3200, 36) + 14
    return done(b, f"{C['key']}/6_colour_and_pattern.webp")


def compare(C):
    trav = C["key"] == "traveller"; m = importlib.import_module(C["key"])
    W, H = (3400, 2150) if trav else (3700, 2700)
    b = board(W, H, f"{C['title']}: original and refined", "Same scale, same ground line. Numbers match the change list in the specification.")
    old = skia.Image.open(f"{ROOT}/art/_work/{C['key']}_v1.png"); new = load(f"{C['key']}_pose_stand"); ox = 998 if trav else 1260
    if trav:
        k, g = 1.18, 1990; ax, bx = 960, 2560
        pic(b, old, ax, g, k, (668, m.FEET)); pic(b, new, bx, g, k, (ox, m.GROUND))
        q = lambda x, y, s: ((ax + (x - 668) * k) if s == 0 else (bx + (x - 668) * k), g - (m.FEET - y) * k)
        N = [(1, (846, 372), (846, 372)), (2, (440, 780), (452, 800)), (3, (690, 760), (700, 790)), (4, (640, 1210), (640, 1210)), (5, (330, 330), (330, 330)), (6, (528, 262), (528, 214)), (7, (660, 1060), (660, 1060)), (8, (200, 650), (230, 730)), (9, (700, 940), (690, 950)), (10, (770, 850), (780, 845)), (11, (745, 1300), (745, 1300)), (12, (690, 290), (690, 290))]
        labels = (ax, bx)
    else:
        k, g1, g2 = 1.0, 1330, 2600; ax = 1330
        pic(b, old, ax, g1, k, (960, m.FEET)); pic(b, new, ax, g2, k, (ox, m.GROUND))
        q = lambda x, y, s: (ax + (x - 960) * k, (g1 if s == 0 else g2) - (m.FEET - y) * k)
        N = [(1, (1340, 380), (1340, 380)), (2, (600, 460), (600, 460)), (3, (500, 960), (495, 965)), (4, (1370, 1040), (1376, 1040)), (5, (640, 1160), (740, 1160)), (6, (1000, 780), (1000, 780)), (7, (900, 600), (930, 600)), (8, (120, 1000), (124, 1000)), (9, (560, 1215), (560, 1215)), (10, (1440, 320), (1440, 320))]
    for n, p0, p1 in N:
        for s, p in ((0, p0), (1, p1)):
            x, y = q(*p, s); b.dot(x, y, 27, INK, .9); b.dot(x, y, 23, TERRA if s == 0 else MUSTARD); text(b, str(n), x, y + 11, 32, IVORY if s == 0 else INK, "center")
    if trav:
        text(b, "original", ax, 2090, 48, IVORY, "center"); text(b, "refined", bx, 2090, 48, MUSTARD, "center")
    else:
        text(b, "original", 60, 260, 48); text(b, "refined", 60, 1500, 48, MUSTARD)
        L = ["shoulder slides under one coat", "haunch joins the back", "a real hock", "a real wrist", "four legs, always countable", "warm pale belly", "fewer, larger marks", "tail: thick root, slow curve", "flatter, heavier paw", "neck flows into shoulder"]
        for i, t in enumerate(L): b.dot(2660, 1560 + i * 88, 24, MUSTARD); text(b, str(i + 1), 2660, 1571 + i * 88, 32, INK, "center"); text(b, t, 2704, 1572 + i * 88, 40)
    return done(b, f"{C['key']}/0_original_and_refined.webp")


BOARDS = [compare, turnaround, poses, faces, silhouettes, joints, colours]


def make(j): return BOARDS[j[0]]((T, B)[j[1]])


if __name__ == "__main__":
    os.makedirs(WORK, exist_ok=True)
    jobs = [(C["key"], "view", v) for C in (T, B) for v in C["views"]]
    jobs += [(C["key"], "pose", p) for C in (T, B) for p in (*C["poses"], "test")]
    jobs += [(C["key"], "face", e) for C in (T, B) for e in importlib.import_module(C["key"]).EXPRESSIONS]
    with Pool(4) as p:
        if "--boards" not in sys.argv: p.map(render, jobs, chunksize=1)
        for n in p.imap_unordered(make, [(i, c) for i in range(len(BOARDS)) for c in (0, 1)], chunksize=1): print(n)
