"""
Chapter 1 ("The Fading Bloom") placeholder pieces: settlement huts, the bare Mahua tree,
puzzle props (lever, pressure plate, pushable block, bamboo gate, pattern shrine, root
bridge), the interact prompt, and wildlife (deer, small birds).

All of this is procedural PLACEHOLDER art in the project palette, to be replaced by real
art. Items with cultural weight are flagged [REVIEW] in ASSET_REGISTER.md:
  - huts: how a Gond settlement is depicted (architecture, wall painting) needs the lead's input;
  - shrine motif: the restored pattern is a generic dot/leaf/spiral stand-in, not a real motif.
"""
import math
import random
from PIL import Image, ImageDraw, ImageFilter
from gond import *
import gond


# ---------------------------------------------------------------- helpers

def _glow(img, cx, cy, rx, ry, color, alpha, blur):
    g = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ellipse(ImageDraw.Draw(g), cx, cy, rx, ry, rgba(color, alpha))
    img.alpha_composite(g.filter(ImageFilter.GaussianBlur(S(blur))))


def _dot_row(d, x0, x1, y, step, r, color):
    x = x0
    while x <= x1:
        circle(d, x, y, r, color)
        x += step


# ---------------------------------------------------------------- settlement

def hut(variant=0):
    """Mud-plastered hut with a thatched roof and a painted dot border at the plinth. [REVIEW]"""
    w, h = 640, 512
    old = gond.SS
    gond.SS = 2
    img = Image.new("RGBA", (w * 2, h * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rnd = random.Random(40 + variant)
    base = h - 12
    left, right = 90 + variant * 20, w - 90 - variant * 30
    wall_top = base - 210 - variant * 20
    # plinth
    d.rectangle([S(left - 18), S(base - 26), S(right + 18), S(base)], fill=rgba(shade(OCHRE, 0.75)))
    line(d, [(left - 18, base - 26), (right + 18, base - 26)], rgba(BARK), 3)
    # walls: ochre mud with a darker lower band
    d.rectangle([S(left), S(wall_top), S(right), S(base - 26)], fill=rgba(mix(OCHRE, IVORY, 0.35)))
    d.rectangle([S(left), S(base - 90), S(right), S(base - 26)], fill=rgba(TERRA_DARK))
    _dot_row(d, left + 10, right - 10, base - 58, 16, 3.2, rgba(IVORY))
    for x in range(int(left) + 18, int(right) - 10, 32):
        poly(d, [(x, base - 76), (x + 8, base - 88), (x + 16, base - 76)], rgba(MUSTARD))
    # door with a terracotta frame
    dx = (left + right) / 2 + (-60 if variant else 40)
    d.rounded_rectangle([S(dx - 34), S(wall_top + 60), S(dx + 34), S(base - 26)], radius=S(26), fill=rgba(DEEP_BARK))
    d.rounded_rectangle([S(dx - 34), S(wall_top + 60), S(dx + 34), S(base - 26)], radius=S(26), outline=rgba(TERRA), width=S(5))
    # small window
    wx = dx + (110 if variant else -120)
    d.rectangle([S(wx - 18), S(wall_top + 70), S(wx + 18), S(wall_top + 110)], fill=rgba(DEEP_BARK), outline=rgba(TERRA), width=S(4))
    line(d, [(left, wall_top), (left, base - 26)], rgba(BARK), 4)
    line(d, [(right, wall_top), (right, base - 26)], rgba(BARK), 4)
    # thatched roof: layered straw bands
    peak = (w / 2 + (variant * 14), wall_top - 150)
    eave_l, eave_r = (left - 60, wall_top + 22), (right + 60, wall_top + 22)
    poly(d, [eave_l, peak, eave_r], rgba(shade(OCHRE, 0.9)), rgba(BARK), 4)
    for k in range(1, 7):
        t = k / 7
        a = (eave_l[0] + (peak[0] - eave_l[0]) * t, eave_l[1] + (peak[1] - eave_l[1]) * t)
        b = (eave_r[0] + (peak[0] - eave_r[0]) * t, eave_r[1] + (peak[1] - eave_r[1]) * t)
        line(d, [a, b], rgba(shade(OCHRE, 0.7)), 3)
        for j in range(18):
            s = j / 17
            x = a[0] + (b[0] - a[0]) * s
            y = a[1] + (b[1] - a[1]) * s
            line(d, [(x, y), (x + rnd.uniform(-3, 3), y + 14)], rgba(shade(MUSTARD, 0.85)), 1.6)
    line(d, [eave_l, eave_r], rgba(BARK), 5)
    gond.SS = old
    return img.resize((w, h), Image.LANCZOS)


# ---------------------------------------------------------------- the bare Mahua tree

def _branch(d, x, y, angle, length, width, depth, rnd, tips):
    x2 = x + math.cos(math.radians(angle)) * length
    y2 = y - math.sin(math.radians(angle)) * length
    line(d, [(x, y), (x2, y2)], rgba(BARK), width + 3)
    line(d, [(x, y), (x2, y2)], rgba(shade(BARK, 1.5)), width)
    if depth == 0 or width < 2:
        tips.append((x2, y2, angle))
        return
    for spread in (-1, 1):
        if rnd.random() < 0.12 and depth < 3:
            continue
        _branch(d, x2, y2, angle + spread * rnd.uniform(18, 34), length * rnd.uniform(0.68, 0.8), width * 0.66,
                depth - 1, rnd, tips)


def mahua_bare_tree():
    """The great Mahua at the end of Chapter 1: alive but bare, no blossom (1024x1024, PPU 100)."""
    old = gond.SS
    gond.SS = 2
    size = 1024
    img = Image.new("RGBA", (size * 2, size * 2), (0, 0, 0, 0))
    # reuse the patterned trunk from the hero tree, then draw bare limbs in place of the canopy
    from environment import gond_tree
    trunk_only = Image.new("RGBA", img.size, (0, 0, 0, 0))
    gond_tree(trunk_only, size / 2, size - 20, 700, 150, 1, shade(BARK, 1.4), [shade(BARK, 1.2)], 101, flowers=0, detail=1.0)
    img.alpha_composite(trunk_only)
    d = ImageDraw.Draw(img)
    rnd = random.Random(9)
    tips = []
    top = (size / 2, size - 20 - 700 * 0.6)
    for a, l, wdt in ((60, 165, 42), (100, 185, 46), (130, 160, 38), (82, 150, 32), (36, 140, 28), (152, 140, 28)):
        _branch(d, top[0] + rnd.uniform(-20, 20), top[1] + rnd.uniform(0, 40), a, l, wdt, 4, rnd, tips)
    # a few dry leaves still hanging, and the bud scars where flowers should be
    for (x, y, a) in tips:
        if rnd.random() < 0.35:
            draw_leaf(img, x, y, rnd.uniform(22, 30), rnd.uniform(9, 12), -a + rnd.uniform(40, 90),
                      rnd.choice([shade(OCHRE, 0.8), shade(TERRA, 0.85), shade(MOSS, 0.85)]), vein=shade(IVORY, 0.8),
                      outline=BARK, ow=1.4, dotted=False)
        elif rnd.random() < 0.5:
            circle(d, x, y, 4, rgba(shade(OCHRE, 0.6)), rgba(BARK), 1.2)
    gond.SS = old
    return img.resize((size, size), Image.LANCZOS)


# ---------------------------------------------------------------- puzzle props

def lever(on):
    """Wooden lever in a carved stone base. Off leans left, on leans right with a lit knob. 1.5x2 u."""
    w, h = 192, 256
    img = new(w, h)
    d = ImageDraw.Draw(img)
    if on:
        _glow(img, w / 2 + 60, 92, 30, 30, MUSTARD, 120, 10)
    pivot = (w / 2, h - 52)
    angle = 28 if on else -28
    tip = (pivot[0] + math.sin(math.radians(angle)) * 140, pivot[1] - math.cos(math.radians(angle)) * 140)
    line(d, [pivot, tip], rgba(DEEP_BARK), 15)
    line(d, [pivot, tip], rgba(shade(BARK, 1.6)), 9)
    for k in (0.35, 0.55, 0.75):
        p = (pivot[0] + (tip[0] - pivot[0]) * k, pivot[1] + (tip[1] - pivot[1]) * k)
        circle(d, p[0], p[1], 3.5, rgba(TERRA))
    circle(d, tip[0], tip[1], 14, rgba(MUSTARD if on else OCHRE), rgba(DEEP_BARK), 3)
    circle(d, tip[0], tip[1], 4, rgba(IVORY if on else shade(IVORY, 0.7)))
    # stone base
    poly(d, [(50, h - 6), (58, h - 66), (w - 58, h - 66), (w - 50, h - 6)], rgba(shade(BARK, 1.7)), rgba(DEEP_BARK), 3)
    _dot_row(d, 66, w - 66, h - 36, 12, 2.6, rgba(MUSTARD if on else shade(IVORY, 0.6)))
    circle(d, pivot[0], pivot[1], 9, rgba(TERRA), rgba(DEEP_BARK), 2.5)
    return finish(img, w, h)


def pressure_plate(down):
    """Carved stone plate set into the ground, 1.75 u wide. The ground line is the image's middle row."""
    w, h = 224, 48
    img = new(w, h)
    d = ImageDraw.Draw(img)
    ground = 24
    top = ground - (2 if down else 10)
    d.rounded_rectangle([S(10), S(top), S(w - 10), S(h - 4)], radius=S(6), fill=rgba(shade(BARK, 1.8 if not down else 1.6)),
                        outline=rgba(DEEP_BARK), width=S(3))
    col = MUSTARD if down else shade(IVORY, 0.65)
    for k in range(5):
        x = 36 + k * 38
        circle(d, x, top + 9, 5, rgba(col), rgba(DEEP_BARK), 1.2)
        poly(d, [(x + 15, top + 4), (x + 22, top + 13), (x + 8, top + 13)], rgba(TERRA))
    if down:
        _glow(img, w / 2, top + 6, 90, 10, MUSTARD, 90, 6)
    return finish(img, w, h)


def pushable_block():
    """Heavy carved stone block, 1.25 u square (collider 1.2)."""
    w = h = 160
    img = new(w, h)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([S(4), S(4), S(w - 4), S(h - 4)], radius=S(10), fill=rgba(shade(BARK, 1.75)), outline=rgba(DEEP_BARK), width=S(4))
    d.rounded_rectangle([S(16), S(16), S(w - 16), S(h - 16)], radius=S(6), outline=rgba(OCHRE), width=S(3))
    # carved fish-scale band and a central rosette (generic ornament, not a specific motif)
    for row in range(2):
        for k in range(5):
            x = 34 + k * 23
            y = 38 + row * 86
            d.arc([S(x - 11), S(y - 8), S(x + 11), S(y + 12)], 200, 340, fill=rgba(TERRA), width=S(3))
    circle(d, w / 2, h / 2, 20, rgba(TERRA), rgba(DEEP_BARK), 2)
    for k in range(10):
        a = 2 * math.pi * k / 10
        circle(d, w / 2 + 28 * math.cos(a), h / 2 + 28 * math.sin(a), 3, rgba(IVORY))
    circle(d, w / 2, h / 2, 6, rgba(MUSTARD))
    # moss on top
    for x in range(20, w - 20, 26):
        draw_leaf(img, x, 8, 16, 7, -70 - (x % 3) * 15, MOSS, dotted=False, ow=1.2)
    return finish(img, w, h)


def bamboo_gate():
    """Gate of lashed bamboo poles, 0.875 x 3.5 u."""
    w, h = 112, 448
    img = new(w, h)
    d = ImageDraw.Draw(img)
    xs = [18, 46, 74, 100]
    for i, x in enumerate(xs):
        col = shade(OCHRE, 1.05) if i % 2 else shade(MUSTARD, 0.85)
        d.rounded_rectangle([S(x - 12), S(2), S(x + 12), S(h - 2)], radius=S(10), fill=rgba(col), outline=rgba(BARK), width=S(3))
        for y in range(40 + i * 9, h - 20, 70):
            line(d, [(x - 11, y), (x + 11, y)], rgba(shade(OCHRE, 0.65)), 3)
            line(d, [(x - 8, y + 4), (x + 8, y + 4)], rgba(IVORY, 140), 1.5)
    for y in (60, h / 2, h - 60):
        d.rectangle([S(4), S(y - 9), S(w - 4), S(y + 9)], fill=rgba(TERRA), outline=rgba(BARK), width=S(2))
        _dot_row(d, 12, w - 12, y, 12, 2, rgba(IVORY))
    # sharpened tips
    for x in xs:
        poly(d, [(x - 12, 14), (x, -2), (x + 12, 14)], rgba(shade(MUSTARD, 0.9)), rgba(BARK), 2)
    return finish(img, w, h)


def _shrine_stone(d):
    w, h = 256, 384
    body = [(44, h - 8), (34, 170), (50, 80), (92, 34), (128, 24), (164, 34), (206, 80), (222, 170), (212, h - 8)]
    poly(d, body, rgba(shade(BARK, 1.65)), rgba(DEEP_BARK), 4)
    return body


def _shrine_motif(img, d, vivid):
    """Placeholder motif [REVIEW]: concentric dot rings round a sun disc, flanked by two dotted leaves."""
    cx, cy = 128, 170
    a = 255 if vivid else 70
    ring = MUSTARD if vivid else IVORY
    circle(d, cx, cy, 34, rgba(TERRA if vivid else IVORY, int(a * (1 if vivid else 0.5))), rgba(DEEP_BARK, a), 2.5)
    circle(d, cx, cy, 12, rgba(ring, a))
    for r, n, col in ((48, 20, ring), (62, 26, IVORY), (76, 32, TERRA if vivid else IVORY)):
        for k in range(n):
            ang = 2 * math.pi * k / n
            circle(d, cx + r * math.cos(ang), cy + r * math.sin(ang), 3.2, rgba(col, a))
    if vivid:
        draw_leaf(img, cx - 28, 300, 66, 28, 200, LEAF, vein=IVORY, outline=DEEP_BARK, ow=2)
        draw_leaf(img, cx + 28, 300, 66, 28, -20, LEAF, vein=IVORY, outline=DEEP_BARK, ow=2)
    else:
        poly(d, leaf_shape(cx - 28, 300, 66, 28, 200), None, rgba(IVORY, a), 2)
        poly(d, leaf_shape(cx + 28, 300, 66, 28, -20), None, rgba(IVORY, a), 2)
    _dot_row(d, 70, 186, 352, 14, 3, rgba(MUSTARD if vivid else IVORY, a))


def pattern_shrine(vivid):
    """Standing stone carrying a painted pattern, 2 x 3 u. Faded vs. restored. Motif is [REVIEW]."""
    w, h = 256, 384
    img = new(w, h)
    if vivid:
        _glow(img, w / 2, 180, 110, 150, MUSTARD, 110, 22)
    d = ImageDraw.Draw(img)
    _shrine_stone(d)
    _shrine_motif(img, d, vivid)
    # grass at base
    for x in range(40, 220, 14):
        draw_leaf(img, x, h - 8, 22, 8, -90 + (x % 5 - 2) * 12, MOSS, dotted=False, ow=1.2)
    return finish(img, w, h)


def root_bridge_segment(seed=0):
    """One 1 u wide segment of a living root bridge. Walkable surface 12 px below the top."""
    w, h = 128, 96
    img = new(w, h)
    d = ImageDraw.Draw(img)
    rnd = random.Random(seed)
    top = 12
    # braided roots: three twisting strands across, overlapping neighbours by a few px
    for k, col in enumerate((shade(BARK, 1.25), shade(BARK, 1.55), shade(OCHRE, 0.75))):
        pts = [(x, top + 10 + k * 9 + 5 * math.sin((x / w) * 2 * math.pi + k * 2 + seed)) for x in range(-6, w + 7, 4)]
        line(d, pts, rgba(DEEP_BARK), 15)
        line(d, pts, rgba(col), 10)
    line(d, [(-6, top + 2), (w + 6, top + 2)], rgba(DEEP_BARK), 6)
    line(d, [(-6, top + 2), (w + 6, top + 2)], rgba(shade(BARK, 1.7)), 3)
    # hanging rootlets and leaves
    for i in range(3):
        x = rnd.uniform(10, w - 10)
        pts = [(x + 3 * math.sin(t / 6), top + 30 + t) for t in range(0, int(rnd.uniform(20, 46)), 3)]
        line(d, pts, rgba(shade(BARK, 1.3)), 3)
    for i in range(2):
        draw_leaf(img, rnd.uniform(10, w - 10), top + 4, 18, 8, rnd.uniform(-150, -30), LEAF, dotted=False, ow=1.2)
    return finish(img, w, h)


def interact_prompt():
    """Floating button prompt: ivory ring with a mustard diamond. Shows over usable objects."""
    w = h = 96
    img = new(w, h)
    _glow(img, w / 2, h / 2, 30, 30, MUSTARD, 90, 8)
    d = ImageDraw.Draw(img)
    circle(d, w / 2, h / 2, 26, rgba(DEEP_BARK, 220), rgba(IVORY), 4)
    poly(d, [(w / 2, h / 2 - 13), (w / 2 + 13, h / 2), (w / 2, h / 2 + 13), (w / 2 - 13, h / 2)], rgba(MUSTARD), rgba(BARK), 1.5)
    circle(d, w / 2, h / 2, 3.5, rgba(TERRA))
    for k in range(12):
        a = 2 * math.pi * k / 12
        circle(d, w / 2 + 36 * math.cos(a), h / 2 + 36 * math.sin(a), 1.8, rgba(IVORY, 200))
    return finish(img, w, h)


# ---------------------------------------------------------------- wildlife

DEER_W, DEER_H = 384, 256
DEER_GROUND = 248


def _deer(head_down=0.0, head_up=0.0, legs=(0, 0, 0, 0), body_lift=0.0, tail=0.0, stretch=0.0):
    """Spotted deer in profile facing right, body filled with Gond-style dot and band infill."""
    img = new(DEER_W, DEER_H)
    d = ImageDraw.Draw(img)
    bx, by = 190, 140 - body_lift
    blen = 104 + stretch * 16
    hip, shoulder = (bx - blen * 0.5, by), (bx + blen * 0.5, by - 4)
    leg_len = 92

    def leg(root, ang, back):
        knee = (root[0] + math.sin(math.radians(ang)) * leg_len * 0.5, root[1] + math.cos(math.radians(ang)) * leg_len * 0.5)
        foot = (knee[0] + math.sin(math.radians(ang * 0.4)) * leg_len * 0.55,
                min(DEER_GROUND, knee[1] + math.cos(math.radians(ang * 0.4)) * leg_len * 0.55))
        col = shade(TERRA, 0.75) if back else TERRA
        limb(d, root, knee, 9, col, BARK, 2)
        limb(d, knee, foot, 7, col, BARK, 2)
        circle(d, foot[0], foot[1], 4.5, rgba(DEEP_BARK))

    leg((hip[0] + 6, hip[1] + 14), legs[1], True)
    leg((shoulder[0] - 6, shoulder[1] + 16), legs[3], True)
    # tail
    line(d, [(hip[0] - 34, hip[1] - 18), (hip[0] - 48, hip[1] - 22 + tail * 14)], rgba(BARK), 10)
    line(d, [(hip[0] - 34, hip[1] - 18), (hip[0] - 48, hip[1] - 22 + tail * 14)], rgba(IVORY), 5)
    # body
    body = []
    for i in range(36):
        a = 2 * math.pi * i / 36
        body.append((bx + math.cos(a) * (blen * 0.5 + 32), by + math.sin(a) * 34 - (6 if math.sin(a) < 0 else 0)))
    poly(d, body, rgba(TERRA), rgba(BARK), 3)
    m = mask_from(lambda md: md.polygon([(S(x), S(y)) for x, y in body], fill=255), img.size)
    dots_in_mask(img, m, 11, 2.3, rgba(IVORY, 235), offset=(bx, by), jitter=0.1, seed=3)
    pat = Image.new("RGBA", img.size, (0, 0, 0, 0))
    pd = ImageDraw.Draw(pat)
    for k in range(-3, 4):
        x = bx + k * 22
        line(pd, [(x - 6, by - 34), (x + 6, by + 34)], rgba(OCHRE), 5)
    img.alpha_composite(Image.composite(pat, Image.new("RGBA", img.size, (0, 0, 0, 0)), m))
    line(d, [(bx - blen * 0.5 - 10, by + 20), (bx + blen * 0.5 + 10, by + 20)], rgba(IVORY, 160), 3)
    # neck + head
    neck_base = (shoulder[0] + 18, shoulder[1] - 16)
    ang = -55 + head_down * 110 - head_up * 15   # degrees below horizontal-forward
    head = (neck_base[0] + math.cos(math.radians(ang)) * 64, neck_base[1] + math.sin(math.radians(ang)) * 64)
    limb(d, neck_base, head, 22, TERRA, BARK, 3)
    snout = (head[0] + 30 * math.cos(math.radians(ang + 60)), head[1] + 30 * math.sin(math.radians(ang + 60)))
    limb(d, head, snout, 16, TERRA, BARK, 3)
    circle(d, snout[0], snout[1], 5, rgba(DEEP_BARK))
    eye = (head[0] + 7 * math.cos(math.radians(ang + 70)), head[1] + 7 * math.sin(math.radians(ang + 70)) - 2)
    circle(d, eye[0], eye[1], 3.4, rgba(DEEP_BARK))
    circle(d, eye[0] + 1, eye[1] - 1, 1, rgba(IVORY))
    for k in (-1, 1):
        ear_tip = (head[0] - 10 + k * 4 + math.cos(math.radians(ang - 120)) * 26, head[1] + math.sin(math.radians(ang - 120)) * 26)
        poly(d, [(head[0] - 6, head[1] - 4), ear_tip, (head[0] + 4, head[1] - 8)], rgba(shade(TERRA, 1.1)), rgba(BARK), 2)
    leg((hip[0] - 2, hip[1] + 18), legs[0], False)
    leg((shoulder[0] + 2, shoulder[1] + 20), legs[2], False)
    return finish(img, DEER_W, DEER_H)


def deer_graze():
    return [_deer(head_down=1.0, legs=(6, -4, -6, 4), tail=0.0), _deer(head_down=0.92, legs=(6, -4, -6, 4), tail=1.0)]


def deer_alert():
    return _deer(head_down=0.0, head_up=1.0, legs=(4, -2, -4, 2), tail=-0.6)


def deer_run():
    poses = [((-40, -28, 44, 30), 10, 1.0), ((10, 0, 16, 6), 22, 0.6), ((40, 34, -30, -22), 14, 0.2), ((0, 10, -6, 4), 4, 0.5)]
    return [_deer(head_down=0.25, legs=lg, body_lift=lift, tail=-1.0, stretch=st) for lg, lift, st in poses]


def bird(frame):
    """Small songbird, 0.5 u. frames: 'perch', 'peck', 'up', 'mid', 'down'."""
    w = h = 64
    img = new(w, h)
    d = ImageDraw.Draw(img)
    cx, cy = 30, 38
    peck = frame == "peck"
    flying = frame in ("up", "mid", "down")
    # tail
    poly(d, [(cx - 10, cy), (cx - 24, cy - (2 if flying else -6)), (cx - 22, cy + (6 if flying else 10))], rgba(TERRA_DARK), rgba(BARK), 1.2)
    ellipse(d, cx, cy, 13, 9, rgba(MUSTARD), rgba(BARK), 1.6)
    circle(d, cx - 3, cy + 2, 1.2, rgba(IVORY))
    circle(d, cx + 3, cy + 3, 1.2, rgba(IVORY))
    hx, hy = (cx + 12, cy - 4) if not peck else (cx + 14, cy + 4)
    circle(d, hx, hy, 6.5, rgba(TERRA), rgba(BARK), 1.4)
    circle(d, hx + 2, hy - 1.5, 1.4, rgba(DEEP_BARK))
    poly(d, [(hx + 5, hy - 1), (hx + 12, hy + (4 if peck else 1)), (hx + 5, hy + 2)], rgba(OCHRE), rgba(BARK), 1)
    if flying:
        lift = {"up": -22, "mid": -4, "down": 14}[frame]
        poly(d, [(cx - 6, cy - 3), (cx + 2, cy + lift), (cx + 8, cy - 3)], rgba(shade(TERRA, 1.1)), rgba(BARK), 1.4)
    else:
        ellipse(d, cx - 2, cy - 1, 8, 5, rgba(shade(TERRA, 1.1)), rgba(BARK), 1.2)
        line(d, [(cx - 2, cy + 8), (cx - 3, cy + 16)], rgba(BARK), 1.6)
        line(d, [(cx + 4, cy + 8), (cx + 5, cy + 16)], rgba(BARK), 1.6)
    return finish(img, w, h)
