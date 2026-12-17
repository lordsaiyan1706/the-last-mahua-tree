"""
The Traveller: procedural puppet drawn in profile, facing right.

Design read from the reference sheet: young traveller, dark hair in a bun with a red tie,
warm brown skin, red-orange patterned tunic with ivory dots and an ochre hem band,
mustard scarf, woven basket backpack, tall wooden staff. Frames are 256x256 px,
pivot bottom-centre (feet at y=248), imported at 150 PPU => ~1.4 world units tall.
"""
import math
from PIL import Image, ImageDraw
from gond import *

W = H = 256
GROUND = 248

TUNIC = TERRA
TUNIC_DARK = TERRA_DARK
TROUSER = (0x7A, 0x2E, 0x1E)


def P(x, y):
    return (x, y)


def add(a, b, k=1.0):
    return (a[0] + b[0] * k, a[1] + b[1] * k)


class Pose:
    def __init__(self, **kw):
        self.bob = 0.0        # +down (px)
        self.lean = 0.0       # torso lean, deg, + forward
        self.thighF = 0.0
        self.kneeF = 0.0
        self.thighB = 0.0
        self.kneeB = 0.0
        self.armF = 10.0      # upper arm angle from down, + forward
        self.elbowF = 30.0
        self.armB = -10.0
        self.elbowB = 20.0
        self.staff = 4.0      # staff angle from vertical (deg), + leaning forward
        self.staffStowed = False
        self.staffGrip = 0.45 # 0 = top, 1 = bottom of staff at the hand
        self.scarf = 0.0      # wave phase
        self.scarfLift = 0.0  # 0 hanging .. 1 streaming back
        self.headTilt = 0.0
        self.eyesClosed = False
        self.mouth = "neutral"
        self.__dict__.update(kw)


def leg_points(hip, thigh, knee, length=40.0):
    k = add(hip, dir_from_down(thigh), length)
    f = add(k, dir_from_down(thigh - knee), length)
    return k, f


def arm_points(sh, upper, elbow, length=27.0):
    e = add(sh, dir_from_down(upper), length)
    h = add(e, dir_from_down(upper + elbow), length * 0.95)
    return e, h


def draw_leg(img, hip, thigh, knee, back=False):
    d = ImageDraw.Draw(img)
    k, f = leg_points(hip, thigh, knee)
    col = shade(TROUSER, 0.78) if back else TROUSER
    limb(d, hip, k, 13, col)
    limb(d, k, f, 11.5, col)
    # ivory ankle band (wrap) and dots on the shin
    band = add(f, (k[0] - f[0], k[1] - f[1]), 0.18)
    line(d, [add(band, (-1, 0)), add(band, (1, 0))], rgba(IVORY if not back else shade(IVORY, 0.8)), 10)
    mid = add(k, (f[0] - k[0], f[1] - k[1]), 0.45)
    circle(d, mid[0], mid[1], 1.6, rgba(MUSTARD if not back else OCHRE))
    # foot: a small sandal pointing forward along the ground direction
    sole = rgba(DEEP_BARK)
    foot_dir = dir_from_down(thigh - knee + 90)  # perpendicular, toward the toes
    toe = add(f, foot_dir, 12)
    heel = add(f, foot_dir, -3)
    limb(d, heel, toe, 7, shade(SKIN, 0.85) if back else SKIN, outline=BARK, ow=2.0)
    line(d, [add(heel, (0, 4)), add(toe, (0, 4))], sole, 3)
    return f


def draw_arm(img, sh, upper, elbow, back=False):
    d = ImageDraw.Draw(img)
    e, h = arm_points(sh, upper, elbow)
    sleeve = shade(TUNIC, 0.78) if back else TUNIC
    skin = SKIN_SHADE if back else SKIN
    limb(d, sh, e, 11, sleeve)
    limb(d, e, h, 9, skin)
    # sleeve cuff
    cuff = add(sh, (e[0] - sh[0], e[1] - sh[1]), 0.92)
    circle(d, cuff[0], cuff[1], 6.0, rgba(BARK))
    circle(d, cuff[0], cuff[1], 4.4, rgba(OCHRE if not back else shade(OCHRE, 0.8)))
    circle(d, h[0], h[1], 6.4, rgba(BARK))
    circle(d, h[0], h[1], 4.6, rgba(skin))
    return h


def draw_staff(img, hand, angle, grip, stowed_anchor=None):
    d = ImageDraw.Draw(img)
    length = 150.0
    up = dir_from_down(180 - angle)  # pointing up, leaning forward with +angle
    if stowed_anchor is not None:
        top = add(stowed_anchor, dir_from_down(180 - 35), 70)
        bottom = add(stowed_anchor, dir_from_down(-35), 60)
    else:
        top = add(hand, up, length * grip)
        bottom = add(hand, up, -length * (1 - grip))
    limb(d, bottom, top, 5.5, (0x5A, 0x3B, 0x26), outline=BARK, ow=1.8)
    # carved rings
    for t in (0.15, 0.2, 0.7):
        p = add(bottom, (top[0] - bottom[0], top[1] - bottom[1]), t)
        circle(d, p[0], p[1], 3.6, rgba(MUSTARD))
    # top ornament: small carved knob with a tuft of feathers
    circle(d, top[0], top[1], 6.5, rgba(BARK))
    circle(d, top[0], top[1], 5.0, rgba(OCHRE))
    circle(d, top[0], top[1], 1.6, rgba(TERRA))
    f1 = add(top, dir_from_down(180 - angle - 40), 12)
    line(d, [top, f1], rgba(TERRA), 3)


def torso_polygon(hip, neck, lean):
    # Tunic: shoulders (narrow) -> hem (flared) below the hip
    ax = dir_from_down(lean + 90)  # across-body unit vector
    up = (neck[0] - hip[0], neck[1] - hip[1])
    L = math.hypot(*up)
    u = (up[0] / L, up[1] / L)
    hem = add(hip, u, -24)
    sh = add(neck, u, -4)
    return [add(sh, ax, -15), add(sh, ax, 13), add(add(hip, u, -6), ax, 17), add(hem, ax, 20),
            add(hem, ax, 4), add(hem, ax, -6), add(hem, ax, -21), add(add(hip, u, -6), ax, -18)], hem, ax, u


def draw_body(img, pose, hip, neck):
    d = ImageDraw.Draw(img)
    pts, hem, ax, u = torso_polygon(hip, neck, pose.lean)
    poly(d, pts, rgba(TUNIC), rgba(BARK), 2.4)
    # dotted infill
    m = mask_from(lambda md: md.polygon([(S(x), S(y)) for x, y in pts], fill=255), img.size)
    dots_in_mask(img, m, 7.5, 1.25, rgba(IVORY, 235), offset=(hip[0], hip[1]), seed=3)
    # ochre hem band with terracotta triangles
    band_top = add(hem, u, 8)
    bpts = [add(band_top, ax, -20), add(band_top, ax, 19), add(hem, ax, 20), add(hem, ax, -21)]
    poly(d, bpts, rgba(OCHRE), rgba(BARK), 1.6)
    for i in range(-3, 4):
        c = add(add(hem, u, 4), ax, i * 5.6)
        tri = [add(c, u, 3.2), add(add(c, u, -2.4), ax, 2.4), add(add(c, u, -2.4), ax, -2.4)]
        poly(d, tri, rgba(TERRA_DARK))
    # belt
    belt = add(hip, u, 4)
    line(d, [add(belt, ax, -18), add(belt, ax, 17)], rgba(BARK), 5)
    line(d, [add(belt, ax, -17), add(belt, ax, 16)], rgba(MUSTARD), 2.4)
    # neckline
    circle(d, neck[0] + 2, neck[1] + 1, 6.5, rgba(BARK))
    circle(d, neck[0] + 2, neck[1] + 1, 4.8, rgba(SKIN))


def draw_backpack(img, neck, lean):
    d = ImageDraw.Draw(img)
    c = add(neck, dir_from_down(lean), 30)
    c = add(c, dir_from_down(lean + 90), -21)
    w, h = 26, 42
    corners = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2 + 2, h / 2), (-w / 2 - 2, h / 2)]
    pts = [rotate_pt((c[0] + x, c[1] + y), c, -lean) for x, y in corners]
    poly(d, pts, rgba(OCHRE), rgba(BARK), 2.4)
    # weave: diagonal cross-hatching clipped to the basket
    m = mask_from(lambda md: md.polygon([(S(x), S(y)) for x, y in pts], fill=255), img.size)
    hatch = Image.new("RGBA", img.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(hatch)
    for k in range(-60, 60, 6):
        line(hd, [(c[0] + k - 30, c[1] - 30), (c[0] + k + 30, c[1] + 30)], rgba(shade(OCHRE, 0.62)), 1.4)
        line(hd, [(c[0] + k + 30, c[1] - 30), (c[0] + k - 30, c[1] + 30)], rgba(shade(OCHRE, 0.75)), 1.0)
    img.alpha_composite(Image.composite(hatch, Image.new("RGBA", img.size, (0, 0, 0, 0)), m))
    # rim + strap
    rim = [rotate_pt((c[0] + x, c[1] + y), c, -lean) for x, y in [(-w / 2 - 2, -h / 2), (w / 2 + 2, -h / 2)]]
    line(d, rim, rgba(BARK), 7)
    line(d, rim, rgba(TERRA), 4)
    strap_a = rotate_pt((c[0] + w / 2 - 2, c[1] - h / 2 + 4), c, -lean)
    line(d, [strap_a, add(neck, (4, 6))], rgba(DEEP_BARK), 3.2)


def draw_scarf_tail(img, neck, pose):
    d = ImageDraw.Draw(img)
    pts = [add(neck, (-4, 4))]
    lift = pose.scarfLift
    for i in range(1, 6):
        t = i / 5
        x = -t * 30 - lift * t * 10
        y = 4 + t * (24 * (1 - lift)) - lift * t * 8 + math.sin(pose.scarf + t * 3.0) * 4 * t
        pts.append(add(neck, (x, y)))
    line(d, pts, rgba(BARK), 10)
    line(d, pts, rgba(MUSTARD), 6.5)
    for p in pts[1:-1]:
        circle(d, p[0], p[1], 1.3, rgba(TERRA))


def draw_head(img, neck, pose):
    d = ImageDraw.Draw(img)
    c = add(neck, (5, -21))
    c = rotate_pt(c, neck, pose.lean * 0.5 + pose.headTilt)
    r = 20
    # neck
    limb(d, add(neck, (2, 2)), add(c, (-2, 10)), 9, SKIN)
    # hair back mass + bun
    circle(d, c[0] - 15, c[1] - 14, 11.5, rgba(BARK))
    circle(d, c[0] - 15, c[1] - 14, 9.5, rgba(HAIR))
    line(d, [(c[0] - 9, c[1] - 7), (c[0] - 12, c[1] - 9)], rgba(TERRA), 4)  # hair tie
    # face
    circle(d, c[0], c[1], r + 2.2, rgba(BARK))
    circle(d, c[0], c[1], r, rgba(SKIN))
    # nose bump
    ellipse(d, c[0] + r - 1, c[1] + 2, 4.2, 4.2, rgba(SKIN), rgba(BARK), 1.6)
    circle(d, c[0], c[1], r - 0.8, rgba(SKIN))
    # hair cap: covers back and top, fringe sweeping to the front
    cap = Image.new("RGBA", img.size, (0, 0, 0, 0))
    cd = ImageDraw.Draw(cap)
    circle(cd, c[0] - 3, c[1] - 4, r + 1.5, rgba(HAIR))
    m = mask_from(lambda md: md.polygon([(S(c[0] - 40), S(c[1] - 40)), (S(c[0] + 26), S(c[1] - 40)),
                                         (S(c[0] + 22), S(c[1] - 10)), (S(c[0] + 6), S(c[1] - 9)),
                                         (S(c[0] - 4), S(c[1] + 4)), (S(c[0] - 8), S(c[1] + 22)),
                                         (S(c[0] - 40), S(c[1] + 22))], fill=255), img.size)
    img.alpha_composite(Image.composite(cap, Image.new("RGBA", img.size, (0, 0, 0, 0)), m))
    # ear
    ellipse(d, c[0] - 3, c[1] + 3, 3.6, 4.8, rgba(SKIN_SHADE), rgba(BARK), 1.2)
    circle(d, c[0] - 3, c[1] + 9, 1.4, rgba(MUSTARD))  # small earring
    # eye
    if pose.eyesClosed:
        line(d, [(c[0] + 8, c[1] + 0.5), (c[0] + 14, c[1] + 0.5)], rgba(BARK), 1.6)
    else:
        ellipse(d, c[0] + 11, c[1] - 0.5, 3.6, 3.0, rgba(IVORY))
        circle(d, c[0] + 12, c[1] - 0.5, 2.1, rgba(HAIR))
        circle(d, c[0] + 12.6, c[1] - 1.3, 0.7, rgba(IVORY))
        line(d, [(c[0] + 7, c[1] - 5.5), (c[0] + 15, c[1] - 6.2)], rgba(HAIR), 1.6)  # brow
    # mouth
    if pose.mouth == "open":
        circle(d, c[0] + 14, c[1] + 10, 2.0, rgba(TERRA_DARK))
    elif pose.mouth == "smile":
        line(d, [(c[0] + 11, c[1] + 9.5), (c[0] + 14, c[1] + 11), (c[0] + 17, c[1] + 9.5)], rgba(TERRA_DARK), 1.4)
    else:
        line(d, [(c[0] + 12, c[1] + 10), (c[0] + 16, c[1] + 10)], rgba(TERRA_DARK), 1.4)
    # cheek dot pattern (subtle Gond-style marking on the cheek)
    circle(d, c[0] + 7, c[1] + 6, 1.0, rgba(TERRA, 200))


def draw_traveller(pose, rotate=0.0, center_y=None):
    img = new(W, H)
    hip = (124 + pose.lean * 0.15, 160 + pose.bob)
    neck = add(hip, dir_from_down(180 + pose.lean), 62)
    shF = add(neck, dir_from_down(pose.lean), 10)
    shB = add(shF, (-5, 0))

    draw_scarf_tail(img, neck, pose)
    if pose.staffStowed:
        draw_staff(img, None, 0, 0, stowed_anchor=add(neck, (-18, 24)))
    draw_arm(img, shB, pose.armB, pose.elbowB, back=True)
    draw_leg(img, add(hip, (-3, 0)), pose.thighB, pose.kneeB, back=True)
    draw_backpack(img, neck, pose.lean)
    draw_leg(img, add(hip, (3, 0)), pose.thighF, pose.kneeF)
    draw_body(img, pose, hip, neck)
    # scarf knot at the neck
    d = ImageDraw.Draw(img)
    circle(d, neck[0] - 1, neck[1] + 3, 7.5, rgba(BARK))
    circle(d, neck[0] - 1, neck[1] + 3, 5.8, rgba(MUSTARD))
    circle(d, neck[0] - 1, neck[1] + 3, 1.6, rgba(TERRA))
    draw_head(img, neck, pose)
    e, hand = arm_points(shF, pose.armF, pose.elbowF)
    if not pose.staffStowed:
        draw_staff(img, hand, pose.staff, pose.staffGrip)
    draw_arm(img, shF, pose.armF, pose.elbowF)

    if rotate:
        pivot = (S(hip[0]), S(hip[1] - 20))
        img = img.rotate(rotate, resample=Image.BICUBIC, center=pivot)
        if center_y is not None:
            shift = Image.new("RGBA", img.size, (0, 0, 0, 0))
            shift.alpha_composite(img, (0, int(S(center_y - (hip[1] - 20)))))
            img = shift
    return finish(img, W, H)


def ground_pose(pose):
    """Shift the pose vertically so the lowest foot touches GROUND."""
    hip = (0, 160 + pose.bob)
    lows = []
    for thigh, knee in ((pose.thighF, pose.kneeF), (pose.thighB, pose.kneeB)):
        _, f = leg_points(hip, thigh, knee)
        lows.append(f[1] + 8)  # foot + sole thickness
    pose.bob += GROUND - max(lows)
    return pose


# ---- Animation sets ---------------------------------------------------------------------

def idle(n=6):
    out = []
    for i in range(n):
        t = i / n * 2 * math.pi
        p = Pose(thighF=6, kneeF=4, thighB=-5, kneeB=3, armF=28, elbowF=-62, armB=-6, elbowB=16,
                 staff=3, staffGrip=0.42, scarf=t, scarfLift=0.0, headTilt=math.sin(t) * 1.2)
        p.bob = math.sin(t) * 1.2
        out.append(draw_traveller(ground_pose(p)))
    return out


def gait(n, amp, knee_amp, lean, arm_amp, bob_amp, staff, scarf_lift):
    out = []
    for i in range(n):
        ph = i / n * 2 * math.pi
        s = math.sin(ph)
        p = Pose(lean=lean, scarf=ph * 2, scarfLift=scarf_lift, staff=staff, staffGrip=0.5)
        p.thighF = amp * s
        p.thighB = -amp * s
        # knees bend most while the leg swings forward (recovery)
        p.kneeF = 8 + knee_amp * max(0.0, math.sin(ph + math.pi * 0.6))
        p.kneeB = 8 + knee_amp * max(0.0, math.sin(ph + math.pi * 1.6))
        p.armF = 20 - arm_amp * s
        p.elbowF = -55
        p.armB = arm_amp * s - 8
        p.elbowB = 35
        p.bob = -abs(math.cos(ph)) * bob_amp
        out.append(draw_traveller(ground_pose(p)))
    return out


def walk():
    return gait(8, 24, 32, 4, 14, 2.0, 8, 0.15)


def run():
    return gait(8, 40, 72, 12, 36, 5.0, 30, 0.7)


def jump():
    out = []
    for k in range(3):
        p = Pose(lean=6, thighF=55 - k * 6, kneeF=78, thighB=-18 + k * 4, kneeB=40, armF=120 - k * 10, elbowF=-40,
                 armB=-50, elbowB=30, staff=22, staffGrip=0.55, scarf=k, scarfLift=0.2 + k * 0.1, mouth="open")
        out.append(draw_traveller(ground_pose(p)))
    return out


def fall():
    out = []
    for k in range(3):
        p = Pose(lean=2, thighF=20, kneeF=30 + k * 4, thighB=-8, kneeB=46, armF=95, elbowF=-30 + k * 6, armB=-75,
                 elbowB=-20, staff=12, staffGrip=0.5, scarf=k * 1.5, scarfLift=-0.35)
        out.append(draw_traveller(ground_pose(p)))
    return out


def land():
    out = []
    for k, (t, kn, b) in enumerate(((48, 92, 0), (26, 50, 0))):
        p = Pose(lean=14 - k * 6, thighF=t, kneeF=kn, thighB=t - 22, kneeB=kn + 6, armF=60, elbowF=-50, armB=-20,
                 elbowB=40, staff=10, staffGrip=0.5)
        out.append(draw_traveller(ground_pose(p)))
    return out


def climb(n=6):
    out = []
    for i in range(n):
        ph = i / n * 2 * math.pi
        s = math.sin(ph)
        p = Pose(lean=-4, staffStowed=True, scarf=ph, scarfLift=0.0)
        p.armF = 165 + 15 * s
        p.elbowF = -25 - 20 * max(0, s)
        p.armB = 165 - 15 * s
        p.elbowB = -25 - 20 * max(0, -s)
        p.thighF = 40 + 25 * max(0, -s)
        p.kneeF = 70 + 20 * max(0, -s)
        p.thighB = 40 + 25 * max(0, s)
        p.kneeB = 70 + 20 * max(0, s)
        p.bob = -14
        out.append(draw_traveller(p))
    return out


def swim(n=6):
    out = []
    for i in range(n):
        ph = i / n * 2 * math.pi
        s = math.sin(ph)
        p = Pose(lean=0, staffStowed=True, scarf=ph, scarfLift=0.8, mouth="neutral")
        p.thighF = 8 + 16 * s
        p.thighB = 8 - 16 * s
        p.kneeF = 14 + 10 * max(0, s)
        p.kneeB = 14 + 10 * max(0, -s)
        p.armF = 160 - 70 * (0.5 + 0.5 * s)
        p.elbowF = 10
        p.armB = 160 - 70 * (0.5 - 0.5 * s)
        p.elbowB = 10
        out.append(draw_traveller(p, rotate=-78, center_y=150))
    return out


def interact():
    out = []
    for k in range(3):
        p = Pose(lean=10 + k * 4, thighF=12, kneeF=14, thighB=-10, kneeB=10, armF=60 + k * 15, elbowF=-10,
                 armB=-10, elbowB=20, staff=4, staffGrip=0.45)
        p.staffStowed = False
        out.append(draw_traveller(ground_pose(p)))
    return out


def hurt():
    out = []
    for k in range(2):
        p = Pose(lean=-14 - k * 4, thighF=18, kneeF=24, thighB=-12, kneeB=30, armF=110, elbowF=30, armB=-70,
                 elbowB=-10, staff=-14, staffGrip=0.5, eyesClosed=True, mouth="open", headTilt=-8)
        out.append(draw_traveller(ground_pose(p)))
    return out


def celebrate(n=4):
    out = []
    for i in range(n):
        lift = [0, 6, 10, 6][i]
        p = Pose(lean=-2, thighF=6, kneeF=4 + lift, thighB=-5, kneeB=4 + lift, armF=172, elbowF=-6, armB=-30,
                 elbowB=40, staff=-4, staffGrip=0.62, scarf=i, scarfLift=0.3, mouth="smile", eyesClosed=(i == 2))
        p = ground_pose(p)
        p.bob -= lift
        out.append(draw_traveller(p))
    return out


def push(n=6):
    """Leaning into a heavy block: arms straight ahead, short driving steps, staff on the back."""
    out = []
    for i in range(n):
        ph = i / n * 2 * math.pi
        s = math.sin(ph)
        p = Pose(lean=24, staffStowed=True, scarf=ph, scarfLift=0.1, mouth="neutral")
        p.thighF = 18 * s + 8
        p.thighB = -18 * s - 14
        p.kneeF = 16 + 26 * max(0.0, math.sin(ph + math.pi * 0.6))
        p.kneeB = 16 + 26 * max(0.0, math.sin(ph + math.pi * 1.6))
        p.armF = 92 + 4 * s
        p.elbowF = -8
        p.armB = 86 - 4 * s
        p.elbowB = -6
        p.bob = -abs(math.cos(ph)) * 1.2
        out.append(draw_traveller(ground_pose(p)))
    return out


ANIMATIONS = {
    "Idle": (idle, 8),
    "Walk": (walk, 10),
    "Run": (run, 14),
    "Jump": (jump, 10),
    "Fall": (fall, 8),
    "Land": (land, 14),
    "Climb": (climb, 9),
    "Swim": (swim, 8),
    "Interact": (interact, 10),
    "Hurt": (hurt, 10),
    "Celebrate": (celebrate, 8),
    "Push": (push, 7),
}
