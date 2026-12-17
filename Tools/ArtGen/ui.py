"""UI sprites following the reference sheet's 'UI Reference' panel."""
import math
from PIL import Image, ImageDraw, ImageFilter
from gond import *


def heart(full=True, size=96):
    img = new(size, size)
    d = ImageDraw.Draw(img)
    cx, cy, r = size / 2, size / 2 + 4, size * 0.4
    pts = []
    for i in range(80):
        t = 2 * math.pi * i / 80
        x = 16 * math.sin(t) ** 3
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((cx + x * r / 17, cy + y * r / 17))
    if full:
        poly(d, pts, rgba(TERRA), rgba(BARK), 3)
        m = mask_from(lambda md: md.polygon([(S(x), S(y)) for x, y in pts], fill=255), img.size)
        dots_in_mask(img, m, 9, 1.5, rgba(IVORY, 210), offset=(3, 3), seed=4)
        # inner mustard contour (Gond double outline)
        inner = [(cx + (x - cx) * 0.72, cy + (y - cy) * 0.72 - 1) for x, y in pts]
        line(d, inner + [inner[0]], rgba(MUSTARD), 2.2)
        circle(d, cx - r * 0.35, cy - r * 0.3, r * 0.1, rgba(IVORY, 220))
    else:
        poly(d, pts, rgba(shade(BARK, 1.25), 220), rgba(shade(IVORY, 0.55)), 2.4)
        inner = [(cx + (x - cx) * 0.72, cy + (y - cy) * 0.72 - 1) for x, y in pts]
        line(d, inner + [inner[0]], rgba(shade(IVORY, 0.45), 160), 1.6)
    return finish(img, size, size)


def pause_icon(size=128):
    img = new(size, size)
    d = ImageDraw.Draw(img)
    c = size / 2
    circle(d, c, c, size * 0.44, rgba(BARK, 235), rgba(MUSTARD), 4)
    circle(d, c, c, size * 0.36, None, rgba(TERRA), 2)
    for k in range(24):
        a = 2 * math.pi * k / 24
        circle(d, c + size * 0.40 * math.cos(a), c + size * 0.40 * math.sin(a), 1.4, rgba(IVORY, 210))
    for dx in (-11, 11):
        d.rounded_rectangle([S(c + dx - 6), S(c - 20), S(c + dx + 6), S(c + 20)], radius=S(3), fill=rgba(IVORY))
    return finish(img, size, size)


def pill(w=256, h=96):
    img = new(w, h)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, S(w) - 1, S(h) - 1], radius=S(h / 2), fill=rgba(BARK, 235), outline=rgba(MUSTARD), width=S(4))
    d.rounded_rectangle([S(8), S(8), S(w - 8) - 1, S(h - 8) - 1], radius=S(h / 2 - 8), outline=rgba(TERRA), width=S(2))
    # dot ornaments at the rounded ends (kept inside the slice borders)
    for side in (1, -1):
        x = w / 2 + side * (w / 2 - 22)
        for k in range(5):
            a = math.pi / 2 + side * (-math.pi / 2) + (k - 2) * 0.42
            circle(d, x + 10 * math.cos(a) * side * -1, h / 2 + 22 * math.sin(a), 1.6, rgba(IVORY, 200))
    return finish(img, w, h)


def button(w=320, h=96):
    img = new(w, h)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, S(w) - 1, S(h) - 1], radius=S(18), fill=rgba(shade(BARK, 1.15), 240), outline=rgba(MUSTARD), width=S(4))
    d.rounded_rectangle([S(8), S(8), S(w - 8) - 1, S(h - 8) - 1], radius=S(12), outline=rgba(TERRA), width=S(2))
    for x in (20, w - 20):
        poly(d, [(x, h / 2 - 9), (x + 7, h / 2), (x, h / 2 + 9), (x - 7, h / 2)], rgba(MUSTARD), rgba(BARK), 1.2)
    for y in (15, h - 15):
        for x in range(34, w - 33, 14):
            circle(d, x, y, 1.5, rgba(IVORY, 160))
    return finish(img, w, h)


def slider_track(w=256, h=32):
    img = new(w, h)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, S(w) - 1, S(h) - 1], radius=S(h / 2), fill=rgba(DEEP_BARK, 240), outline=rgba(OCHRE), width=S(3))
    return finish(img, w, h)


def slider_fill(w=256, h=24):
    img = new(w, h)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, S(w) - 1, S(h) - 1], radius=S(h / 2), fill=rgba(MUSTARD))
    for x in range(10, w - 6, 12):
        circle(d, x, h / 2, 1.8, rgba(TERRA))
    return finish(img, w, h)


def knob(size=64):
    img = new(size, size)
    d = ImageDraw.Draw(img)
    c = size / 2
    circle(d, c, c, size * 0.42, rgba(IVORY), rgba(BARK), 3)
    circle(d, c, c, size * 0.18, rgba(TERRA))
    return finish(img, size, size)


def toggle_box(size=64):
    img = new(size, size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([S(4), S(4), S(size - 4), S(size - 4)], radius=S(10), fill=rgba(DEEP_BARK, 240), outline=rgba(MUSTARD), width=S(3))
    return finish(img, size, size)


def toggle_check(size=64):
    img = new(size, size)
    d = ImageDraw.Draw(img)
    c = size / 2
    mahua = Image.new("RGBA", img.size, (0, 0, 0, 0))
    for k in range(6):
        a = 2 * math.pi * k / 6
        circle(d, c + 11 * math.cos(a), c + 11 * math.sin(a), 6, rgba(MUSTARD), rgba(BARK), 1.2)
    circle(d, c, c, 7, rgba(TERRA), rgba(BARK), 1.2)
    return finish(img, size, size)


def divider(w=512, h=32):
    img = new(w, h)
    d = ImageDraw.Draw(img)
    line(d, [(20, h / 2), (w - 20, h / 2)], rgba(MUSTARD), 2)
    for x in range(30, w - 20, 16):
        circle(d, x, h / 2 - 7, 1.4, rgba(IVORY, 200))
        circle(d, x + 8, h / 2 + 7, 1.4, rgba(TERRA, 220))
    poly(d, [(w / 2, h / 2 - 10), (w / 2 + 10, h / 2), (w / 2, h / 2 + 10), (w / 2 - 10, h / 2)], rgba(TERRA), rgba(BARK), 1.5)
    return finish(img, w, h)


def panel():
    return nine_slice_frame(192, 192, 48)

