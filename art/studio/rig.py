"""
Cut-out puppet: joints, poses, and drawing order.

A part is drawn once, in the bind pose. A pose only turns joints, so the design cannot drift.
Parts in one GROUP share an ink line: all silhouettes are inked first, then all fills go on top,
so a bent knee has a clean outer contour and no circle drawn across the joint.
"""
import math
import skia
from kit import Art, keyline


class Rig:
    def __init__(self, joints, groups, soles, feet, size, origin):
        self.joints = joints      # name: (parent or None, (x, y))
        self.groups = groups      # back to front; each is a list of (joint, draw(art, pose))
        self.soles, self.feet, self.size, self.origin = soles, feet, size, origin

    def matrix(self, name, pose):
        parent, (x, y) = self.joints[name]
        m = self.matrix(parent, pose) if parent else skia.Matrix()
        v = pose.get(name, 0)
        turn, dx, dy = v if isinstance(v, tuple) else (v, 0, 0)
        return m.preTranslate(dx, dy).preRotate(turn, x, y)

    def point(self, name, p, pose):
        q = self.matrix(name, pose).mapXY(*p)
        return q.x(), q.y()

    def drop(self, pose):
        """Vertical shift that puts the lowest sole on the ground (minus any height the pose asks for)."""
        low = max(self.point(j, p, pose)[1] for j, p in self.soles)
        return self.feet - low - pose.get("air", 0)

    def draw(self, pose=None, outline=5):
        pose = pose or {}
        a = Art(*self.size)
        a.c.translate(self.origin[0], self.origin[1] + self.drop(pose))
        for group in self.groups:
            for mode in ("ink", "fill"):
                a.mode = mode
                for joint, fn in group:
                    a.c.save(); a.c.concat(self.matrix(joint, pose)); fn(a, pose); a.c.restore()
        a.mode = None
        return keyline(a, outline) if outline else a
