"""
Shared drawing helpers for The Last Mahua Tree placeholder art.

Everything is drawn supersampled (SS x) and downsampled with Lanczos for smooth edges.
The vocabulary follows ART_BIBLE.md: bold dark-bark outlines, interiors filled with
rows of dots and fine lines, organic leaf/flower motifs, and the seven-colour palette.

These are *procedural placeholders* that establish palette, silhouette, scale and
readability in-engine. They are intended to be replaced by artist-made sprites.
"""
import math
import random
from PIL import Image, ImageDraw, ImageFilter

SS = 4  # supersampling factor

# ---- Palette (ART_BIBLE.md §3) -------------------------------------------------------
FOREST = (0x24, 0x4C, 0x38)
TEAL = (0x15, 0x3C, 0x3B)
TERRA = (0xB9, 0x51, 0x32)
OCHRE = (0xC2, 0x8B, 0x38)
MUSTARD = (0xD6, 0xA2, 0x3C)
IVORY = (0xE9, 0xD9, 0xB8)
BARK = (0x34, 0x27, 0x1F)

# Derived support tones (documented in the art bible as tints/shades of the core seven)
NIGHT = (0x0E, 0x24, 0x23)
DEEP_BARK = (0x22, 0x19, 0x14)
MOSS = (0x3C, 0x68, 0x3E)
LEAF = (0x5A, 0x86, 0x44)
LEAF_LIGHT = (0x8D, 0xA8, 0x52)
TERRA_DARK = (0x86, 0x37, 0x22)
SKIN = (0x8C, 0x56, 0x38)
SKIN_SHADE = (0x6E, 0x40, 0x2A)
HAIR = (0x1C, 0x14, 0x10)
CREAM = (0xF4, 0xE6, 0xB8)
WATER = (0x1F, 0x6B, 0x66)
WATER_LIGHT = (0x4F, 0x9C, 0x8C)


def rgba(c, a=255):
    return (c[0], c[1], c[2], a)


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def shade(c, k):
    """k < 1 darkens, k > 1 lightens toward ivory."""
    if k <= 1:
        return tuple(int(v * k) for v in c)
    return mix(c, IVORY, min(1.0, k - 1))


def new(w, h, color=(0, 0, 0, 0)):
    return Image.new("RGBA", (w * SS, h * SS), color)


def finish(img, w, h):
    return img.resize((w, h), Image.LANCZOS)


def S(v):
    return v * SS


def circle(d, cx, cy, r, fill, outline=None, width=0):
    d.ellipse([S(cx - r), S(cy - r), S(cx + r), S(cy + r)], fill=fill, outline=outline, width=int(S(width)) if width else 0)


def ellipse(d, cx, cy, rx, ry, fill, outline=None, width=0):
    d.ellipse([S(cx - rx), S(cy - ry), S(cx + rx), S(cy + ry)], fill=fill, outline=outline, width=int(S(width)) if width else 0)


def poly(d, pts, fill, outline=None, width=0):
    sp = [(S(x), S(y)) for x, y in pts]
    d.polygon(sp, fill=fill)
    if outline and width:
        d.line(sp + [sp[0]], fill=outline, width=max(1, int(S(width))), joint="curve")
        for x, y in sp:
            d.ellipse([x - S(width) / 2, y - S(width) / 2, x + S(width) / 2, y + S(width) / 2], fill=outline)


def line(d, pts, fill, width):
    sp = [(S(x), S(y)) for x, y in pts]
    d.line(sp, fill=fill, width=max(1, int(S(width))), joint="curve")
    r = S(width) / 2
    for x, y in (sp[0], sp[-1]):
        d.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def limb(d, a, b, width, fill, outline=BARK, ow=2.2):
    """Capsule from a to b with an outline."""
    line(d, [a, b], rgba(outline), width + ow * 2)
    line(d, [a, b], rgba(fill), width)


def rotate_pt(p, origin, deg):
    a = math.radians(deg)
    x, y = p[0] - origin[0], p[1] - origin[1]
    return (origin[0] + x * math.cos(a) - y * math.sin(a), origin[1] + x * math.sin(a) + y * math.cos(a))


def dir_from_down(deg):
    """Unit vector for an angle measured from straight down, positive toward +x (image space)."""
    a = math.radians(deg)
    return (math.sin(a), math.cos(a))


def dots_in_mask(img, mask, spacing, radius, color, offset=(0, 0), stagger=True, jitter=0.0, seed=1):
    """Fill the white area of `mask` (L-mode, same size as img) with a grid of dots."""
    rnd = random.Random(seed)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    w, h = img.size
    sp = S(spacing)
    r = S(radius)
    row = 0
    y = S(offset[1]) % sp
    while y < h + sp:
        x0 = (S(offset[0]) + (sp / 2 if (stagger and row % 2) else 0)) % sp - sp
        x = x0
        while x < w + sp:
            jx = (rnd.random() - 0.5) * jitter * sp
            jy = (rnd.random() - 0.5) * jitter * sp
            d.ellipse([x + jx - r, y + jy - r, x + jx + r, y + jy + r], fill=color)
            x += sp
        y += sp * (0.866 if stagger else 1)
        row += 1
    img.alpha_composite(Image.composite(layer, Image.new("RGBA", img.size, (0, 0, 0, 0)), mask))


def mask_from(draw_fn, size):
    m = Image.new("L", size, 0)
    draw_fn(ImageDraw.Draw(m))
    return m


def leaf_shape(cx, cy, length, width, angle):
    """Points for a pointed leaf (Gond style) whose base is at (cx, cy)."""
    pts = []
    n = 18
    for i in range(n + 1):
        t = i / n
        x = t * length
        y = math.sin(t * math.pi) ** 0.8 * width * 0.5
        pts.append((x, -y))
    for i in range(n, -1, -1):
        t = i / n
        x = t * length
        y = math.sin(t * math.pi) ** 0.8 * width * 0.5
        pts.append((x, y))
    return [rotate_pt((cx + x, cy + y), (cx, cy), angle) for x, y in pts]


def draw_leaf(img, cx, cy, length, width, angle, fill, vein=IVORY, outline=BARK, ow=1.6, dotted=True, seed=0):
    d = ImageDraw.Draw(img)
    pts = leaf_shape(cx, cy, length, width, angle)
    poly(d, pts, rgba(fill), rgba(outline), ow)
    # central vein
    tip = rotate_pt((cx + length * 0.92, cy), (cx, cy), angle)
    line(d, [(cx, cy), tip], rgba(outline, 200), max(0.8, ow * 0.6))
    if dotted:
        # rows of dots either side of the vein (classic Gond infill)
        for side in (-1, 1):
            for i in range(1, 7):
                t = i / 7.5
                off = math.sin(t * math.pi) ** 0.8 * width * 0.22 * side
                p = rotate_pt((cx + length * t, cy + off), (cx, cy), angle)
                r = max(0.5, width * 0.045)
                circle(d, p[0], p[1], r, rgba(vein, 230))


def mahua_flower(img, cx, cy, r, glow=True):
    """Cream, fleshy Mahua corolla: a rounded bell with a dotted crown."""
    d = ImageDraw.Draw(img)
    if glow:
        g = Image.new("RGBA", img.size, (0, 0, 0, 0))
        gd = ImageDraw.Draw(g)
        circle(gd, cx, cy, r * 1.5, rgba(MUSTARD, 110))
        g = g.filter(ImageFilter.GaussianBlur(S(r * 0.4)))
        img.alpha_composite(g)
    # bell body
    pts = []
    for i in range(25):
        a = math.pi * i / 24
        pts.append((cx + math.cos(a) * r * 0.85, cy - r * 0.15 + math.sin(a) * r * 0.95))
    pts += [(cx - r * 0.7, cy - r * 0.55), (cx - r * 0.35, cy - r * 0.95), (cx, cy - r * 0.7),
            (cx + r * 0.35, cy - r * 0.95), (cx + r * 0.7, cy - r * 0.55)]
    poly(d, pts, rgba(CREAM), rgba(BARK), r * 0.09)
    # petal lines
    for k in (-0.4, 0.0, 0.4):
        line(d, [(cx + k * r, cy - r * 0.6), (cx + k * r * 1.2, cy + r * 0.6)], rgba(OCHRE, 200), r * 0.05)
    for k in (-0.55, -0.2, 0.2, 0.55):
        circle(d, cx + k * r, cy + r * 0.45, r * 0.06, rgba(TERRA))
    # stem
    line(d, [(cx, cy - r * 0.8), (cx + r * 0.1, cy - r * 1.25)], rgba(BARK), r * 0.12)


def wrap_draw(fn, width):
    """Call fn(dx) for dx in (-width, 0, width) so shapes wrap seamlessly horizontally."""
    for dx in (-width, 0, width):
        fn(dx)


def nine_slice_frame(w, h, border, inner=BARK, edge=MUSTARD, accent=TERRA, dots=True, radius=18):
    """Ornamental frame: dark fill, mustard double border, terracotta inner line, dot band."""
    img = new(w, h)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, S(w) - 1, S(h) - 1], radius=S(radius), fill=rgba(inner, 245), outline=rgba(edge), width=S(4))
    m = 9
    d.rounded_rectangle([S(m), S(m), S(w - m) - 1, S(h - m) - 1], radius=S(max(2, radius - 8)), outline=rgba(accent), width=S(2))
    if dots:
        step = 12
        x = border * 0.5
        # dot band along the inside edges (in the border region so slicing keeps it crisp)
        for xx in range(int(m + 9), int(w - m - 6), step):
            circle(d, xx, m + 6.5, 1.8, rgba(IVORY, 220))
            circle(d, xx, h - m - 6.5, 1.8, rgba(IVORY, 220))
        for yy in range(int(m + 9), int(h - m - 6), step):
            circle(d, m + 6.5, yy, 1.8, rgba(IVORY, 220))
            circle(d, w - m - 6.5, yy, 1.8, rgba(IVORY, 220))
    return finish(img, w, h)
