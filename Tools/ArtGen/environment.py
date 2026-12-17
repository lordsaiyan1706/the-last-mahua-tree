"""
Forest (Chapter 1 / movement gym) environment pieces: tileable ground, platforms, vines,
water, parallax layers, collectibles, checkpoint marker and small VFX sprites.
World scale: 128 px = 1 unit. Parallax layers are 2048 px wide and tile horizontally.
"""
import math
import random
from PIL import Image, ImageDraw, ImageFilter
from gond import *

PPU = 128


# ---------------------------------------------------------------- Ground

def soil_fill(size=256, seed=11):
    """Seamless soil: dark bark with Gond-style dotted strata and pebble clusters."""
    img = new(size, size, rgba(BARK))
    d = ImageDraw.Draw(img)
    rnd = random.Random(seed)
    # wavy strata lines (seamless: sine periods divide the tile)
    for k in range(5):
        y0 = 22 + k * 50
        col = rgba(shade(BARK, 0.78)) if k % 2 else rgba(DEEP_BARK)
        pts = [(x, y0 + 7 * math.sin(2 * math.pi * x / size * 2 + k)) for x in range(0, size + 1, 4)]
        line(d, pts, col, 14)
        # rows of dots riding the strata
        for x in range(4, size, 9):
            y = y0 + 7 * math.sin(2 * math.pi * x / size * 2 + k) - 12
            circle(d, x, y, 1.6, rgba(OCHRE if k % 2 else TERRA, 200))
    # pebbles (wrapped)
    for i in range(16):
        cx, cy, r = rnd.uniform(0, size), rnd.uniform(0, size), rnd.uniform(5, 11)
        col = rnd.choice([TERRA_DARK, shade(OCHRE, 0.7), shade(BARK, 1.25)])

        def peb(dx, dy=0):
            ellipse(d, cx + dx, cy + dy, r, r * 0.7, rgba(col), rgba(DEEP_BARK), 1.6)
            circle(d, cx + dx - r * 0.3, cy + dy - r * 0.2, r * 0.18, rgba(IVORY, 160))
        for dx in (-size, 0, size):
            for dy in (-size, 0, size):
                peb(dx, dy)
    return finish(img, size, size)


def grass_top(width=256, height=96, seed=5):
    """Horizontally seamless mossy lip with leaf scallops; bottom half fades into soil."""
    img = new(width, height)
    d = ImageDraw.Draw(img)
    rnd = random.Random(seed)
    base = 30
    # moss band
    pts = [(x, base + 4 * math.sin(2 * math.pi * x / width * 3)) for x in range(0, width + 1, 2)]
    poly(d, [(0, height * 0.75)] + pts + [(width, height * 0.75)], rgba(MOSS))
    line(d, pts, rgba(BARK), 3.2)
    # dotted moss texture
    for x in range(3, width, 7):
        for row in range(3):
            y = base + 10 + row * 8 + 4 * math.sin(2 * math.pi * x / width * 3)
            circle(d, x + (row % 2) * 3.5, y, 1.3, rgba(LEAF_LIGHT, 220))
    # soil lip
    line(d, [(x, base + 36 + 3 * math.sin(2 * math.pi * x / width * 2)) for x in range(0, width + 1, 2)], rgba(DEEP_BARK), 5)
    # leaf tufts (wrapped)
    for i in range(9):
        x = i * width / 9 + rnd.uniform(-6, 6)
        for dx in (-width, 0, width):
            for a, l in ((-120, 22), (-70, 26), (-95, 30)):
                draw_leaf(img, x + dx, base + 2, l, 9, a + rnd.uniform(-8, 8), rnd.choice([LEAF, MOSS, LEAF_LIGHT]), dotted=False, ow=1.4)
    # fade the bottom so it overlaps the soil
    alpha = img.split()[3]
    grad = Image.new("L", img.size, 255)
    gd = ImageDraw.Draw(grad)
    for y in range(int(S(height * 0.55)), S(height)):
        v = int(255 * (1 - (y - S(height * 0.55)) / (S(height) - S(height * 0.55))))
        gd.line([(0, y), (S(width), y)], fill=v)
    img.putalpha(Image.composite(alpha, Image.new("L", img.size, 0), grad))
    return finish(img, width, height)


def branch_platform(width=256, height=56):
    """One-way branch/plank: bark with ochre bands and dot rows. Tiles horizontally."""
    img = new(width, height)
    d = ImageDraw.Draw(img)
    top, bot = 8, 40
    d.rectangle([0, S(top), S(width), S(bot)], fill=rgba(shade(BARK, 1.3)))
    line(d, [(0, top), (width, top)], rgba(DEEP_BARK), 4)
    line(d, [(0, bot), (width, bot)], rgba(DEEP_BARK), 4)
    for x in range(0, width, 64):
        line(d, [(x + 6, top + 3), (x + 6, bot - 3)], rgba(OCHRE), 4)
        line(d, [(x + 13, top + 3), (x + 13, bot - 3)], rgba(TERRA), 3)
        for k in range(22, 60, 8):
            circle(d, x + k, (top + bot) / 2, 1.8, rgba(IVORY, 230))
            circle(d, x + k + 4, top + 7, 1.2, rgba(MUSTARD, 200))
            circle(d, x + k + 4, bot - 7, 1.2, rgba(MUSTARD, 200))
    # hanging moss tufts below
    for x in range(20, width, 64):
        draw_leaf(img, x, bot, 14, 6, 100, MOSS, dotted=False, ow=1.2)
        draw_leaf(img, x + 8, bot, 11, 5, 75, LEAF, dotted=False, ow=1.2)
    return finish(img, width, height)


def log_platform(width=384, height=80):
    """Carved floating log for moving platforms (3 units wide)."""
    img = new(width, height)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([S(6), S(10), S(width - 6), S(58)], radius=S(22), fill=rgba(shade(BARK, 1.45)), outline=rgba(DEEP_BARK), width=S(4))
    # end grain
    for cx in (22, width - 22):
        ellipse(d, cx, 34, 14, 22, rgba(OCHRE), rgba(DEEP_BARK), 3)
        ellipse(d, cx, 34, 8, 13, None, rgba(TERRA), 2)
        circle(d, cx, 34, 2.5, rgba(DEEP_BARK))
    # carved band of triangles + dots
    for x in range(48, width - 48, 18):
        poly(d, [(x, 18), (x + 9, 30), (x - 9, 30)], rgba(TERRA))
        circle(d, x + 9, 44, 2.2, rgba(IVORY))
    line(d, [(42, 34), (width - 42, 34)], rgba(MUSTARD), 3)
    # moss on top
    for x in range(40, width - 40, 22):
        draw_leaf(img, x, 13, 16, 7, -60 - (x % 3) * 20, LEAF, dotted=False, ow=1.2)
    return finish(img, width, height)


def vine(width=96, height=256):
    """Vertically seamless climbable vine with paired leaves."""
    img = new(width, height)
    d = ImageDraw.Draw(img)
    cx = width / 2
    for dy in (-height, 0, height):
        pts = [(cx + 9 * math.sin(2 * math.pi * y / height * 2), y + dy) for y in range(0, height + 1, 4)]
        line(d, pts, rgba(BARK), 11)
        line(d, pts, rgba(MOSS), 6)
        pts2 = [(cx - 6 * math.sin(2 * math.pi * y / height * 2 + 1), y + dy) for y in range(0, height + 1, 4)]
        line(d, pts2, rgba(BARK), 7)
        line(d, pts2, rgba(LEAF), 3.5)
    for i in range(8):
        y = i * height / 8 + 10
        x = cx + 9 * math.sin(2 * math.pi * y / height * 2)
        side = 1 if i % 2 else -1
        for dy in (-height, 0, height):
            draw_leaf(img, x, y + dy, 30, 13, (-30 if side > 0 else -150), LEAF if i % 3 else LEAF_LIGHT, seed=i)
    return finish(img, width, height)


def water_tile(size=256):
    """Translucent teal body with fish-scale wave lines (tiles both ways)."""
    img = new(size, size, rgba(WATER, 175))
    d = ImageDraw.Draw(img)
    for row in range(0, size + 32, 32):
        off = 16 if (row // 32) % 2 else 0
        for x in range(-32, size + 32, 32):
            d.arc([S(x + off - 16), S(row - 8), S(x + off + 16), S(row + 16)], 200, 340, fill=rgba(WATER_LIGHT, 150), width=S(2))
            circle(d, x + off, row + 10, 1.3, rgba(IVORY, 90))
    return finish(img, size, size)


def water_surface(width=256, height=40):
    img = new(width, height)
    d = ImageDraw.Draw(img)
    pts = [(x, 14 + 4 * math.sin(2 * math.pi * x / width * 4)) for x in range(0, width + 1, 2)]
    poly(d, pts + [(width, height), (0, height)], rgba(WATER, 175))
    line(d, pts, rgba(IVORY, 230), 3)
    for x in range(6, width, 12):
        circle(d, x, 24 + 4 * math.sin(2 * math.pi * x / width * 4), 1.4, rgba(IVORY, 200))
    return finish(img, width, height)


def thorns(width=256, height=64):
    """Hazard: thorny bramble strip (terracotta thorns on dark stems), tiles horizontally."""
    img = new(width, height)
    d = ImageDraw.Draw(img)
    pts = [(x, 44 + 6 * math.sin(2 * math.pi * x / width * 3)) for x in range(0, width + 1, 2)]
    line(d, pts, rgba(BARK), 10)
    line(d, pts, rgba(shade(TERRA_DARK, 0.8)), 5)
    for i in range(16):
        x = i * width / 16 + 8
        y = 44 + 6 * math.sin(2 * math.pi * x / width * 3)
        a = -90 + (i % 3 - 1) * 28
        tip = (x + 26 * math.cos(math.radians(a)), y + 26 * math.sin(math.radians(a)))
        poly(d, [(x - 6, y), tip, (x + 6, y)], rgba(TERRA), rgba(BARK), 2)
        circle(d, x, y - 8, 1.4, rgba(IVORY))
    return finish(img, width, height)


# ---------------------------------------------------------------- Parallax backgrounds

BG_W, BG_H = 2048, 1152


def sky():
    img = Image.new("RGBA", (BG_W, BG_H))
    d = ImageDraw.Draw(img)
    top, mid, low = NIGHT, TEAL, mix(FOREST, MUSTARD, 0.35)
    for y in range(BG_H):
        t = y / BG_H
        c = mix(top, mid, t / 0.55) if t < 0.55 else mix(mid, low, (t - 0.55) / 0.45)
        d.line([(0, y), (BG_W, y)], fill=rgba(c))
    # warm light shafts (seamless: evenly spaced)
    glow = Image.new("RGBA", (BG_W, BG_H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for i in range(4):
        x = i * BG_W / 4 + 260
        gd.polygon([(x - 60, 0), (x + 60, 0), (x + 320, BG_H), (x + 80, BG_H)], fill=rgba(MUSTARD, 22))
    glow = glow.filter(ImageFilter.GaussianBlur(40))
    img.alpha_composite(glow)
    # faint concentric dot-circle motifs (Gond sun/seed pattern), very subtle
    for i in range(3):
        cx, cy = i * BG_W / 3 + 340, 260 + (i % 2) * 120
        for r in range(40, 200, 26):
            n = int(r * 0.45)
            for k in range(n):
                a = 2 * math.pi * k / n
                x, y = cx + r * math.cos(a), cy + r * math.sin(a)
                d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=rgba(IVORY, 16))
    return img


def gond_tree(img, x, base_y, height, trunk_w, canopy_r, trunk_col, canopy_cols, seed, flowers=0, detail=1.0, alpha=255):
    """A stylised Gond tree: patterned trunk, lobed canopy made of leaf clusters with dot infill."""
    rnd = random.Random(seed)
    d = ImageDraw.Draw(img)
    top_y = base_y - height
    # trunk with slight S-curve and flared roots
    pts_l, pts_r = [], []
    for i in range(21):
        t = i / 20
        y = base_y - t * height * 0.75
        sway = math.sin(t * 3 + seed) * trunk_w * 0.25
        w = trunk_w * (1.0 - 0.45 * t) + (trunk_w * 0.9 * (1 - t) ** 6)
        pts_l.append((x - w / 2 + sway, y))
        pts_r.append((x + w / 2 + sway, y))
    trunk = pts_l + pts_r[::-1]
    poly(d, trunk, rgba(trunk_col, alpha), rgba(BARK, alpha), max(1.5, trunk_w * 0.05))
    if detail > 0.3:
        # trunk pattern: vertical bands of terracotta/ochre stripes with dot rows (like the reference Mahua)
        m = mask_from(lambda md: md.polygon([(S(px), S(py)) for px, py in trunk], fill=255), img.size)
        pat = Image.new("RGBA", img.size, (0, 0, 0, 0))
        pd = ImageDraw.Draw(pat)
        band = max(6, trunk_w / 5)
        k = 0
        xx = x - trunk_w
        while xx < x + trunk_w:
            col = [TERRA, OCHRE, shade(BARK, 1.3)][k % 3]
            line(pd, [(xx, base_y + 10), (xx + trunk_w * 0.2, top_y + height * 0.2)], rgba(col, alpha), band * 0.55)
            for yy in range(int(top_y + height * 0.25), int(base_y), int(max(5, band * 0.8))):
                circle(pd, xx + band * 0.5 + (yy - top_y) * 0.02, yy, max(0.8, band * 0.12), rgba(IVORY, int(alpha * 0.85)))
            xx += band
            k += 1
        img.alpha_composite(Image.composite(pat, Image.new("RGBA", img.size, (0, 0, 0, 0)), m))
    # branches
    for side in (-1, 1):
        bx, by = x + side * trunk_w * 0.2, base_y - height * 0.62
        line(d, [(bx, by), (bx + side * canopy_r * 0.55, by - height * 0.2)], rgba(BARK, alpha), trunk_w * 0.28)
        line(d, [(bx, by), (bx + side * canopy_r * 0.55, by - height * 0.2)], rgba(trunk_col, alpha), trunk_w * 0.18)
    # canopy: overlapping lobes, each lobe a fan of leaves
    cy = top_y + canopy_r * 0.55
    lobes = [(0, -0.35, 0.75), (-0.62, 0.0, 0.62), (0.62, 0.0, 0.62), (-0.32, -0.15, 0.6), (0.32, -0.15, 0.6),
             (0, 0.18, 0.62), (-0.8, 0.3, 0.45), (0.8, 0.3, 0.45)]
    for lx, ly, lr in lobes:
        cx, ccy, r = x + lx * canopy_r, cy + ly * canopy_r, lr * canopy_r
        col = rnd.choice(canopy_cols)
        circle(d, cx, ccy, r * 0.82, rgba(shade(col, 0.8), alpha))
        # ring of pointed leaves radiating from the lobe centre gives a Gond leaf silhouette
        n = 13
        for k in range(n):
            a = 360 * k / n + rnd.uniform(-8, 8)
            lc = col if k % 3 else shade(col, 1.12)
            if detail > 0.3:
                draw_leaf(img, cx, ccy, r * rnd.uniform(0.95, 1.08), r * 0.42, a, lc, vein=shade(col, 1.45),
                          outline=BARK, ow=max(1.0, canopy_r * 0.012), seed=k)
            else:
                poly(d, leaf_shape(cx, ccy, r, r * 0.42, a), rgba(lc, alpha), rgba(BARK, alpha), max(1.0, canopy_r * 0.01))
    for i in range(flowers):
        a = rnd.uniform(0, 2 * math.pi)
        rr = rnd.uniform(0.15, 0.95) * canopy_r
        fx, fy = x + math.cos(a) * rr, cy + math.sin(a) * rr * 0.75
        # background blossoms: small, unlit dots-and-bell marks so they never read as collectibles
        circle(d, fx, fy, max(2, canopy_r * 0.035), rgba(shade(CREAM, 0.8), alpha), rgba(BARK, alpha), 1)


def tree_layer(seed, count, height_range, trunk_w, canopy, cols, trunk_col, ground_y, flowers=0, detail=1.0,
               ground_col=None, haze=None, alpha=255):
    w, h = BG_W, BG_H
    # draw at 2x for the big layers (full SS is too heavy at 2048px)
    scale = 2
    img = Image.new("RGBA", (w * scale, h * scale), (0, 0, 0, 0))
    global SS
    import gond
    old = gond.SS
    gond.SS = scale
    rnd = random.Random(seed)
    xs = [i * w / count + rnd.uniform(-w / count * 0.25, w / count * 0.25) for i in range(count)]
    for x in xs:
        hh = rnd.uniform(*height_range)
        for dx in (-w, 0, w):
            if -400 < x + dx < w + 400:
                gond_tree(img, x + dx, ground_y, hh, trunk_w * rnd.uniform(0.8, 1.2), canopy * rnd.uniform(0.85, 1.15),
                          trunk_col, cols, seed + int(x), flowers=flowers, detail=detail, alpha=alpha)
    if ground_col is not None:
        d = ImageDraw.Draw(img)
        pts = [(x, ground_y - 14 + 10 * math.sin(2 * math.pi * x / w * 3 + seed)) for x in range(0, w + 1, 8)]
        poly(d, pts + [(w, h), (0, h)], rgba(ground_col, alpha), rgba(BARK, alpha), 2)
        for x in range(0, w, 14):
            yy = ground_y + 6 + 10 * math.sin(2 * math.pi * x / w * 3 + seed)
            circle(d, x, yy, 1.6, rgba(shade(ground_col, 1.3), alpha))
    gond.SS = old
    img = img.resize((w, h), Image.LANCZOS)
    if haze is not None:
        overlay = Image.new("RGBA", (w, h), rgba(haze[0], haze[1]))
        img = Image.composite(Image.alpha_composite(img, overlay), img, img.split()[3])
    return img


def far_trees():
    return tree_layer(21, 9, (520, 760), 34, 190, [shade(FOREST, 0.75), shade(TEAL, 1.1)], shade(BARK, 1.1), 980,
                      flowers=0, detail=0.2, ground_col=shade(TEAL, 0.9), haze=(TEAL, 150))


def mid_trees():
    return tree_layer(37, 5, (700, 900), 70, 260, [FOREST, MOSS, shade(FOREST, 1.15)], shade(BARK, 1.35), 1040,
                      flowers=14, detail=1.0, ground_col=shade(FOREST, 0.7), haze=(NIGHT, 110))


def foreground_foliage():
    """Dark foreground ferns along the bottom; drawn in front of the gameplay plane."""
    w, h = BG_W, 512
    import gond
    old = gond.SS
    gond.SS = 2
    img = Image.new("RGBA", (w * 2, h * 2), (0, 0, 0, 0))
    rnd = random.Random(77)
    for i in range(14):
        x = i * w / 14 + rnd.uniform(-30, 30)
        for dx in (-w, 0, w):
            for k in range(7):
                a = -160 + k * 23 + rnd.uniform(-6, 6)
                draw_leaf(img, x + dx, h + 10, rnd.uniform(150, 260), rnd.uniform(50, 75), a,
                          rnd.choice([shade(FOREST, 0.45), shade(TEAL, 0.6), shade(MOSS, 0.45)]), vein=shade(OCHRE, 0.7),
                          outline=DEEP_BARK, ow=3, seed=k)
    gond.SS = old
    return img.resize((w, h), Image.LANCZOS)


def mahua_hero_tree():
    """Large flowering Mahua tree for the title screen and level landmarks (1024x1024)."""
    import gond
    old = gond.SS
    gond.SS = 2
    size = 1024
    img = Image.new("RGBA", (size * 2, size * 2), (0, 0, 0, 0))
    gond_tree(img, size / 2, size - 20, 700, 150, 360, shade(BARK, 1.4), [FOREST, MOSS, shade(FOREST, 1.2)], 101,
              flowers=0, detail=1.0)
    rnd = random.Random(5)
    for i in range(40):
        a = rnd.uniform(0, 2 * math.pi)
        rr = rnd.uniform(0.1, 0.95) * 360
        mahua_flower(img, size / 2 + math.cos(a) * rr, (size - 20 - 700 + 0.55 * 360) + math.sin(a) * rr * 0.7, 17, glow=True)
    gond.SS = old
    return img.resize((size, size), Image.LANCZOS)


# ---------------------------------------------------------------- Props / collectibles / VFX

def flower_collectible(size=128):
    img = new(size, size)
    mahua_flower(img, size / 2, size / 2 + 6, size * 0.24, glow=True)
    return finish(img, size, size)


def feather(size=128, glow=True):
    img = new(size, size)
    d = ImageDraw.Draw(img)
    cx, cy = size / 2, size / 2
    if glow:
        g = Image.new("RGBA", img.size, (0, 0, 0, 0))
        circle(ImageDraw.Draw(g), cx, cy, size * 0.26, rgba(MUSTARD, 80))
        img.alpha_composite(g.filter(ImageFilter.GaussianBlur(S(7))))
    pts = leaf_shape(cx - size * 0.32, cy + size * 0.26, size * 0.78, size * 0.28, -40)
    poly(d, pts, rgba(OCHRE), rgba(BARK), 2.2)
    m = mask_from(lambda md: md.polygon([(S(x), S(y)) for x, y in pts], fill=255), img.size)
    stripes = Image.new("RGBA", img.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(stripes)
    for k in range(-10, 12):
        line(sd, [(cx + k * 7 - 40, cy - 40), (cx + k * 7 + 10, cy + 40)], rgba(TERRA if k % 2 else MUSTARD), 3)
    img.alpha_composite(Image.composite(stripes, Image.new("RGBA", img.size, (0, 0, 0, 0)), m))
    poly(d, pts, None, rgba(BARK), 2.2)
    a = (cx - size * 0.32, cy + size * 0.26)
    b = rotate_pt((a[0] + size * 0.74, a[1]), a, -40)
    line(d, [(a[0] - 6, a[1] + 5), b], rgba(BARK), 2.6)
    for t in (0.3, 0.45, 0.6, 0.75):
        p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
        circle(d, p[0], p[1], 1.7, rgba(IVORY))
    return finish(img, size, size)


def checkpoint_stone(active):
    w, h = 128, 192
    img = new(w, h)
    d = ImageDraw.Draw(img)
    if active:
        g = Image.new("RGBA", img.size, (0, 0, 0, 0))
        ellipse(ImageDraw.Draw(g), w / 2, h * 0.45, 52, 74, rgba(MUSTARD, 120))
        img.alpha_composite(g.filter(ImageFilter.GaussianBlur(S(14))))
    body = [(30, h - 6), (24, 70), (36, 34), (64, 18), (92, 34), (104, 70), (98, h - 6)]
    poly(d, body, rgba(shade(BARK, 1.6) if not active else shade(BARK, 1.9)), rgba(DEEP_BARK), 3)
    # spiral + dot ring carving; lit when active
    col = MUSTARD if active else shade(IVORY, 0.55)
    cx, cy = w / 2, 92
    pts = []
    for i in range(60):
        t = i / 60
        a = t * 4.2 * math.pi
        r = 4 + t * 26
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    line(d, pts, rgba(col), 3)
    for k in range(18):
        a = 2 * math.pi * k / 18
        circle(d, cx + 36 * math.cos(a), cy + 36 * math.sin(a), 2.2, rgba(TERRA if active else shade(IVORY, 0.45)))
    # small flower carving on top
    circle(d, 64, 40, 7, rgba(col), rgba(DEEP_BARK), 1.5)
    for k in range(6):
        a = 2 * math.pi * k / 6
        circle(d, 64 + 11 * math.cos(a), 40 + 11 * math.sin(a), 3.2, rgba(col))
    # grass at base
    for x in range(28, 104, 12):
        draw_leaf(img, x, h - 6, 18, 7, -90 + (x % 5 - 2) * 12, MOSS, dotted=False, ow=1.2)
    return finish(img, w, h)


def soft_dot(size=32, color=IVORY):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for r in range(size // 2, 0, -1):
        a = int(255 * (1 - r / (size / 2)) ** 1.6)
        d.ellipse([size / 2 - r, size / 2 - r, size / 2 + r, size / 2 + r], fill=rgba(color, a))
    return img


def leaf_particle(size=48):
    img = new(size, size)
    draw_leaf(img, size * 0.15, size * 0.6, size * 0.75, size * 0.32, -25, LEAF, dotted=True, ow=1.2)
    return finish(img, size, size)
