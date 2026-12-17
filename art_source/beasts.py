"""The monsters of the Discarded Woods, each animated pose by pose.

    python art_source/beasts.py [preview.svg]

A sheet holds twelve frames. The first seven keep the order the older residents used
(idle, walk, walk, wind, strike, hurt, fallen) so possession and summons still read;
then: breathing, two more steps, a deeper wind-up and the recovery.
Creatures face right; the game mirrors them.
"""
import sys
from math import cos, pi, sin
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from inkline import MARK  # noqa: E402
from nowhere_kit import Pen, spline, hew, oval, crown, INK, ROOT  # noqa: E402

OUT = ROOT / "assets" / "beasts"
FRAMES = 12
BONE = ("#ddd0b2", "#ac9d8a", "#6e5e5c")
BARK = ("#7a5456", "#563c46", "#36242f")
MOSS = ("#6f8050", "#506040", "#353f30")
ARMOR = ("#8a8490", "#625c6e", "#413c4c")
RUST = ("#a06446", "#75463a", "#4c2d2c")
FLESH = ("#96586a", "#6e3c52", "#48263a")
SKIN = ("#607a66", "#435a50", "#2b3c3a")
CHITIN = ("#6c5478", "#4c3a5c", "#32263f")
FUNGUS = ("#8a76a4", "#62527e", "#40345a")
PALE = ("#c9bcc4", "#9c8ca0", "#6c5c74")
CLAY = ("#b0705a", "#844c44", "#5a3032")
EYE = "#ffcf5e"
SICK = "#c8e07a"
SPORE = "#8ce8d8"
MAW = "#2a1220"

# idle, walk1, walk2, wind, strike, hurt, fallen, breathe, walk3, walk4, wind2, recover
POSES = [
    dict(step=-1), dict(step=0, bob=-2), dict(step=1), dict(coil=.6), dict(hit=1.0), dict(hurt=1), dict(dead=1),
    dict(step=-1, bob=1.6), dict(step=2, bob=-2), dict(step=3), dict(coil=1.0), dict(rec=1),
]


class Pose:
    def __init__(self, d):
        self.step = d.get("step", -1)
        self.coil = d.get("coil", 0.0)
        self.hit = d.get("hit", 0.0)
        self.hurt = d.get("hurt", 0)
        self.dead = d.get("dead", 0)
        self.rec = d.get("rec", 0)
        self.bob = d.get("bob", 0.0)
        # How far the body leans: back to gather, forward to strike.
        self.lean = -9 * self.coil + 12 * self.hit - 7 * self.hurt + 6 * self.rec

    def leg(self, pair):
        """(forward, lift) for one leg; legs of a pair move opposite."""
        if self.step < 0:
            return (self.hit * (5 if pair else -5) - self.coil * 3, 0)
        ph = self.step * pi / 2 + pair * pi
        return (cos(ph) * 6, max(0.0, sin(ph)) * 5)


def limb(a, pts, pal, w=5.0):
    a.stroke(pts, INK, w + 2.6, .95, .55)
    a.stroke(pts, pal[0], w, .95, .5)


def claw(a, x, y, turn, size=6.0, pal=BONE):
    for spread in (-.7, 0.0, .7):
        t = turn + spread
        a.shape([(x - sin(t) * 2, y + cos(t) * 2), (x + cos(t) * size, y + sin(t) * size), (x + sin(t) * 2, y - cos(t) * 2)], pal[0], w=.8)


def teeth(a, x0, x1, y, down, n=5, h=5.0):
    step = (x1 - x0) / n
    for i in range(n):
        x = x0 + i * step
        a.shape([(x, y), (x + step * .9, y - .3), (x + step * .45, y + h * (1 if i % 2 else .7) * down)], BONE[0], w=.7)


def eye(a, x, y, r=2.6, colour=EYE):
    a.glow(x, y, r * 2.8, r * 2.8, colour, .5, grow=False)
    a.shape(oval(x, y, r, r * .82), colour, w=1.0)
    a.fill(oval(x + r * .3, y, r * .28, r * .7), MAW)


# ------------------------------------------------------------------ rotten roots
def grub(a, p):
    """Root Crawler: a plated many-legged thing with pincers."""
    lift = p.coil * 9
    for i, x in enumerate((-20, -8, 5, 15)):
        f, up = p.leg(i % 2)
        for side, dy in ((-1, -3), (1, 2)):
            limb(a, [(x, -12 + dy - (lift if i == 3 else 0)), (x + side * 3 + f, -18 + dy - up), (x + side * 9 + f * 1.4, -1 + dy - up)], CHITIN, 3.2)
    for i, (x, y, rx, ry) in enumerate(((-23, -13, 10, 9), (-11, -17, 13, 12), (3, -18, 13, 13))):
        yy = y - lift * i * .3 + (p.bob if i % 2 else 0)
        a.shape(spline([(x - rx, yy + 3, 1), (x - rx * .5, yy - ry), (x + rx * .6, yy - ry * .9), (x + rx, yy + 2, 1), (x, yy + ry * .55)], step=2), CHITIN[0], CHITIN[1], (-.1, -.2), w=1.4)
        a.shape([(x - 3, yy - ry + 1), (x - 7, yy - ry - 9), (x + 3, yy - ry + 1)], BONE[1], w=.9)
    hx, hy = 17 + p.lean * .8, -17 - lift
    a.shape(spline([(hx - 8, hy + 7, 1), (hx - 7, hy - 8), (hx + 4, hy - 12), (hx + 12, hy - 3), (hx + 9, hy + 5, 1)], step=2), BONE[0], BONE[1], (-.1, -.18), w=1.4)
    eye(a, hx + 2, hy - 5, 2.4)
    eye(a, hx + 8, hy - 3, 1.7)
    gape = 3 + p.coil * 9 - p.hit * 4
    for s in (-1, 1):
        limb(a, [(hx + 7, hy + 4 * s + 3), (hx + 16, hy + 3 + gape * s), (hx + 18 + p.hit * 5, hy + 3 + s * max(1.0, gape - 6))], BONE, 3.0)
    limb(a, [(-30, -10), (-37, -15 - p.coil * 5), (-36, -23)], BARK, 2.4)


def spore(a, p):
    """Seed Spitter: a thorned pod on root legs, split by its own mouth."""
    for i, (x, out) in enumerate(((-12, -16), (-3, -6), (8, 6), (14, 17))):
        f, up = p.leg(i % 2)
        limb(a, [(x * .6, -14), (x + out * .5 + f * .5, -15 - up), (x + out + f, -1 - up)], BARK, 4.4)
    cx, cy = -2 - p.coil * 5 + p.hit * 6, -33 + p.bob + p.coil * 3
    swell = 1.0 + .16 * p.coil - .06 * p.hit
    body = spline([(cx - 16 * swell, cy + 10), (cx - 19 * swell, cy - 8 * swell), (cx - 7, cy - 23 * swell, 1), (cx + 4, cy - 17), (cx + 16 * swell, cy - 7),
                   (cx + 15, cy + 10), (cx, cy + 18 * swell)], step=3)
    a.shape(body, FLESH[0], FLESH[1], (-.1, -.16), w=1.8)
    for x, y, tx, ty in ((-16, -6, -25, -14), (-10, -17, -14, -29), (2, -18, 7, -30), (-18, 6, -27, 5)):
        a.shape([(cx + x - 2, cy + y + 2), (cx + tx, cy + ty), (cx + x + 3, cy + y - 1)], BONE[0], w=.9)
    for u, v in ((-10, 4), (-6, -10), (-12, -3)):
        a.shape(oval(cx + u, cy + v, 2.6, 3.4), FLESH[2], w=0)
    wide = 4 + p.coil * 7 + p.hit * 9 - p.rec * 2
    mouth = spline([(cx + 4, cy - 12, 1), (cx + 15 + p.hit * 4, cy - wide * .7), (cx + 18 + p.hit * 6, cy + wide * .5), (cx + 6, cy + 13, 1), (cx + 9, cy + 1)], step=2)
    a.shape(mouth, MAW, w=1.5)
    if wide > 7:
        a.glow(cx + 12, cy, 10, 10, SICK, .7, grow=False)
    for y, d in ((-10, 1), (9, -1)):
        teeth(a, cx + 6, cx + 16, cy + y, d, 3, 5)
    eye(a, cx - 1, cy - 13, 2.2)
    limb(a, [(cx - 5, cy - 21), (cx - 12, cy - 33), (cx - 2, cy - 38 - p.coil * 4)], MOSS, 2.6)


def stump(a, p):
    """Rootbound: a dead trunk walking, with somebody's skull held inside."""
    for pair, x in ((0, -11), (1, 11)):
        f, up = p.leg(pair)
        limb(a, [(x * .7, -22), (x + f * .6, -12 - up), (x + f, -2 - up)], BARK, 10)
        claw(a, x + f + 2, -1 - up, .1, 8, BARK)
    cx, cy = p.lean * .7, -38 + p.bob + p.coil * 2
    # far arm
    limb(a, [(cx - 14, cy - 8), (cx - 27, cy + 2 - p.coil * 14), (cx - 24 - p.coil * 4, cy + 20 - p.coil * 34 + p.hit * 6)], BARK, 7)
    torso = spline([(cx - 16, cy + 18, 1), (cx - 21, cy - 6), (cx - 14, cy - 24, 1), (cx - 6, cy - 14), (cx + 3, cy - 28, 1), (cx + 9, cy - 15), (cx + 19, cy - 22, 1), (cx + 20, cy - 2), (cx + 15, cy + 18, 1), (cx, cy + 22)], step=3)
    a.shape(torso, BARK[0], BARK[1], (-.14, -.08), w=2.0)
    a.stroke([(cx - 12, cy + 12), (cx - 13, cy - 2), (cx - 8, cy - 12)], BARK[2], 2.0)
    hollow = spline([(cx - 4, cy - 12), (cx + 9, cy - 13), (cx + 15, cy), (cx + 8, cy + 12), (cx - 3, cy + 8)], step=2)
    a.shape(hollow, MAW, w=1.2)
    a.shape(spline([(cx - 1, cy - 4), (cx + 2, cy - 10), (cx + 9, cy - 10), (cx + 12, cy - 3), (cx + 9, cy + 1), (cx + 8, cy + 5), (cx + 2, cy + 4), (cx + 2, cy)], step=1.5), BONE[0], BONE[1], w=.9)
    for x in (3, 9):
        a.shape(oval(cx + x, cy - 4, 1.9, 2.3), MAW, w=0)
    if p.coil or p.hit:
        eye(a, cx + 3, cy - 4, 1.4)
        eye(a, cx + 9, cy - 4, 1.4)
    for y in (cy + 8, cy - 8):
        limb(a, [(cx - 7, y), (cx + 4, y + 3), (cx + 17, y - 2)], BARK, 2.6)
    for x, y, rx, ry in ((-13, -26, 9, 6), (12, -24, 7, 5)):
        a.shape(crown(cx + x, cy + y, rx, ry, [1, .7, 1.2, .8, 1.1, .75, 1], 3), MOSS[0], MOSS[1], w=1.0)
    # near arm: raised overhead to gather, driven down to strike
    hx = cx + 26 + p.hit * 9 - p.coil * 16
    hy = cy + 20 - p.coil * 48 + p.hit * 14
    limb(a, [(cx + 14, cy - 10), (cx + 26 - p.coil * 4, cy - 2 - p.coil * 22), (hx, hy)], BARK, 9)
    a.shape(spline([(hx - 8, hy - 7), (hx + 7, hy - 9), (hx + 11, hy + 3), (hx + 1, hy + 9), (hx - 9, hy + 4)], step=2), BARK[0], BARK[1], (-.1, -.16), w=1.6)
    for d in (-.2, .7, 1.6):
        claw(a, hx + cos(d) * 8, hy + sin(d) * 7, d, 6, BARK)


# ------------------------------------------------------------------ open woods
def stalker(a, p, horns=1.0):
    """A tall starved thing wearing a deer's skull."""
    crouch = p.coil * 12
    for pair, x in ((0, -8), (1, 6)):
        f, up = p.leg(pair)
        limb(a, [(x, -30 + crouch * .5), (x - 8 + f * .5, -18 - up), (x + f + 1, -2 - up)], SKIN, 4.6)
        claw(a, x + f + 2, -2 - up, .2, 5)
    cx, cy = p.lean, -42 + crouch + p.bob
    limb(a, [(cx - 3, cy), (cx - 17 - p.hit * 4, cy + 4), (cx - 14 + p.hit * 24, cy + 20 - p.coil * 14)], SKIN, 3.6)
    a.shape(spline([(cx - 8, cy + 14, 1), (cx - 16, cy - 2), (cx - 9, cy - 14), (cx + 4, cy - 12), (cx + 7, cy + 2), (cx + 1, cy + 15, 1)], step=2), SKIN[0], SKIN[1], (-.12, -.12), w=1.6)
    for k in range(3):
        a.stroke([(cx - 9, cy - 5 + k * 6), (cx - 2, cy - 2 + k * 6), (cx + 5, cy - 6 + k * 6)], BONE[0], 2.0)
    a.shape(spline([(cx - 14, cy - 8, 1), (cx - 27, cy + 6), (cx - 22, cy + 4), (cx - 25, cy + 18, 1), (cx - 12, cy + 6)], step=2), MOSS[1], w=1.0)
    # skull
    hx, hy = cx + 9 + p.hit * 4, cy - 17 + p.coil * 5
    for s, pts in ((-1, [(-2, -6), (-13, -15), (-11, -26), (-17, -30)]), (1, [(3, -7), (7, -18), (17, -20), (19, -28)])):
        pts = [(hx + u * horns, hy + v * horns) for u, v in pts]
        limb(a, pts, BONE, 2.6 * horns)
        limb(a, [pts[1], (pts[1][0] + s * 7 * horns, pts[1][1] - 3 * horns)], BONE, 1.8 * horns)
    jaw = p.coil * 4 + p.hit * 7
    a.shape(spline([(hx - 7, hy - 3), (hx - 1, hy - 10), (hx + 8, hy - 7), (hx + 18, hy + 3, 1), (hx + 12, hy + 6), (hx + 1, hy + 4), (hx - 6, hy + 5)], step=2), BONE[0], BONE[1], (-.08, -.2), w=1.4)
    a.shape(spline([(hx - 3, hy + 5 + jaw * .3), (hx + 13, hy + 7 + jaw), (hx + 10, hy + 10 + jaw), (hx - 2, hy + 9 + jaw * .5)], step=2), BONE[1], w=1.0)
    teeth(a, hx + 3, hx + 14, hy + 5, 1, 4, 3.4)
    a.shape(oval(hx + 2, hy - 3, 3.6, 3.2), MAW, w=0)
    eye(a, hx + 2.6, hy - 3, 1.7, "#ff8a5c")
    # near arm, long claws
    ex = cx + 14 + p.hit * 16 - p.coil * 22
    ey = cy + 8 - p.coil * 18
    wx = cx + 16 + p.hit * 24 - p.coil * 26
    wy = cy + 24 - p.coil * 34 - p.hit * 8
    limb(a, [(cx + 2, cy - 7), (ex, ey), (wx, wy)], SKIN, 4.4)
    claw(a, wx, wy, .7 - p.coil * 1.6 - p.hit * .7, 11)


def thornback(a, p):
    """A low armoured beast grown over with thorn."""
    head_low = p.coil * 6
    for i, (x, pair) in enumerate(((-22, 0), (-11, 1), (10, 1), (21, 0))):
        f, up = p.leg(pair)
        limb(a, [(x, -18), (x - 3 + f * .5, -11 - up), (x + f, -2 - up)], BARK, 7 if i % 2 else 6)
        claw(a, x + f + 2, -2 - up, .2, 5)
    cx, cy = p.lean * .7 - p.coil * 3, -27 + p.bob + p.coil * 3
    a.shape(spline([(cx - 30, cy + 8), (cx - 27, cy - 9), (cx - 10, cy - 19), (cx + 10, cy - 16), (cx + 24, cy - 6), (cx + 18, cy + 11), (cx - 6, cy + 14), (cx - 22, cy + 14)], step=3), FLESH[1], FLESH[2], (-.08, -.14), w=1.8)
    for x, y, rx, ry, tip in ((-22, -5, 11, 11, -8), (-6, -12, 13, 12, -2), (11, -9, 12, 11, 6)):
        a.shape(spline([(cx + x - rx, cy + y + 7, 1), (cx + x - rx * .4, cy + y - ry * .7), (cx + x + rx * .7, cy + y - ry * .5), (cx + x + rx, cy + y + 8, 1), (cx + x, cy + y + 4)], step=2), BARK[0], BARK[1], (-.1, -.2), w=1.4)
        a.shape([(cx + x - 5, cy + y - ry * .5), (cx + x + tip - 7, cy + y - ry - 14 - p.coil * 5), (cx + x + 4, cy + y - ry * .5)], BONE[0], BONE[1], w=1.0)
    hx, hy = cx + 27 + p.hit * 6, cy + 2 + head_low
    a.shape(spline([(hx - 9, hy - 9), (hx + 5, hy - 10), (hx + 16, hy + 1), (hx + 12, hy + 9), (hx - 2, hy + 8), (hx - 11, hy + 4)], step=2), BONE[0], BONE[1], (-.08, -.2), w=1.6)
    eye(a, hx + 1, hy - 3, 2.2, "#ff7a5c")
    for s, (tx, ty) in enumerate(((20, -12), (15, -17))):
        limb(a, [(hx + 9 - s * 7, hy + 7), (hx + 19 - s * 6, hy + 5), (hx + tx - s * 5, hy + ty + 6 + p.coil * 2)], BONE, 3.4 - s)
    teeth(a, hx + 1, hx + 12, hy + 8, 1, 4, 4)
    limb(a, [(cx - 28, cy), (cx - 36, cy - 6 - p.coil * 6), (cx - 34, cy - 16)], BARK, 3.0)


def husk(a, p):
    """An empty harness that the roots have decided to wear."""
    for pair, x in ((0, -9), (1, 9)):
        f, up = p.leg(pair)
        limb(a, [(x * .6, -22), (x + f * .5, -13 - up), (x + f, -4 - up)], BARK, 4.4)
        a.shape(hew([(x + f - 6, -9 - up), (x + f + 4, -10 - up), (x + f + 9, -1 - up), (x + f - 6, -up)], .8, 4), ARMOR[1], ARMOR[2], w=1.3)
    cx, cy = p.lean * .6, -36 + p.bob + p.coil * 2
    limb(a, [(cx - 12, cy - 8), (cx - 23, cy + 2), (cx - 19, cy + 15)], BARK, 4.0)
    plate = spline([(cx - 15, cy - 13, 1), (cx - 1, cy - 18), (cx + 16, cy - 12, 1), (cx + 12, cy + 8), (cx + 3, cy + 17, 1), (cx - 11, cy + 9)], step=3)
    a.shape(plate, ARMOR[0], ARMOR[1], (-.12, -.12), w=1.8)
    a.shape(spline([(cx - 2, cy - 8, 1), (cx + 6, cy - 2), (cx + 2, cy + 7, 1), (cx - 5, cy)], step=2), MAW, w=1.0)
    for pts in ([(cx - 1, cy + 4), (cx + 3, cy - 4), (cx + 12, cy - 9)], [(cx, cy - 3), (cx - 9, cy + 3), (cx - 10, cy + 14)]):
        limb(a, pts, MOSS, 2.4)
    for x, y in ((-10, -9), (11, -8), (-5, 9)):
        a.shape(oval(cx + x, cy + y, 1.6, 1.6), ARMOR[2], w=0)
    a.stroke([(cx + 7, cy - 12), (cx + 10, cy - 4), (cx + 7, cy + 4)], RUST[0], 2.4)
    for x, s in ((-16, -1), (17, 1)):
        a.shape(spline([(cx + x - 7, cy - 9, 1), (cx + x - 3, cy - 19), (cx + x + 5, cy - 18), (cx + x + 8 + s, cy - 8, 1)], step=2), ARMOR[0], ARMOR[1], w=1.4)
    # helmet, empty but for one coal of an eye
    hx, hy = cx + 2 + p.hit * 3, cy - 26 - p.coil * 2 + p.hurt * 2
    a.shape(spline([(hx - 9, hy + 7, 1), (hx - 10, hy - 6), (hx - 1, hy - 13), (hx + 10, hy - 6), (hx + 10, hy + 8, 1), (hx + 1, hy + 5)], step=2), ARMOR[0], ARMOR[1], (-.1, -.16), w=1.6)
    a.shape(spline([(hx - 3, hy - 3, 1), (hx + 10, hy - 2), (hx + 9, hy + 2), (hx - 2, hy + 2, 1)], step=2), MAW, w=.9)
    eye(a, hx + 4, hy - .5, 1.6, "#ff8a5c")
    limb(a, [(hx - 2, hy - 12), (hx - 8, hy - 19), (hx - 3, hy - 24)], BARK, 2.4)
    # shield on the far side, a root-bound blade near
    gx = cx + 20 - p.coil * 26 + p.hit * 8
    gy = cy + 8 - p.coil * 22 + p.hit * 10
    limb(a, [(cx + 14, cy - 8), (cx + 23 - p.coil * 12, cy + 1 - p.coil * 10), (gx, gy)], BARK, 5.0)
    t = -1.9 - p.coil * .9 + p.hit * 2.2 + p.rec * 1.8
    tipx, tipy = gx + cos(t) * 30, gy + sin(t) * 30
    a.shape([(gx - sin(t) * 4, gy + cos(t) * 4), (tipx - sin(t) * 2, tipy + cos(t) * 2), (tipx + cos(t) * 6, tipy + sin(t) * 6), (gx + sin(t) * 4, gy - cos(t) * 4)], "#9a949c", "#6c6676", w=1.3)
    a.stroke([(gx + cos(t) * 8, gy + sin(t) * 8), (gx + cos(t) * 22, gy + sin(t) * 22)], RUST[0], 2.2, straight=True)
    limb(a, [(gx - sin(t) * 8, gy + cos(t) * 8), (gx + sin(t) * 8, gy - cos(t) * 8)], RUST, 2.6)


def mire(a, p):
    """A flat wide ambusher, all jaw."""
    if p.step < 0 and not (p.coil or p.hit or p.hurt):
        pass
    up = p.hit * 10
    for pair, x in ((0, -20), (1, 17)):
        f, l = p.leg(pair)
        limb(a, [(x * .7, -13 - up), (x - 7 + f, -12 - l - up * .4), (x + f - 2, -2 - l)], SKIN, 6)
        claw(a, x + f, -2 - l, .15, 6, SKIN)
    cx, cy = p.lean * .7, -20 - up + p.bob + p.coil * 4
    a.shape(spline([(cx - 28, cy + 8), (cx - 22, cy - 9), (cx - 4, cy - 17), (cx + 14, cy - 14), (cx + 28, cy - 4), (cx + 24, cy + 9), (cx + 2, cy + 15), (cx - 18, cy + 15)], step=3), SKIN[0], SKIN[1], (-.08, -.16), w=2.0)
    for x, y, r in ((-18, -5, 3.6), (-8, -11, 4.6), (-12, 3, 2.6), (2, -12, 2.8)):
        a.shape(oval(cx + x, cy + y, r, r * .8), SKIN[1], SKIN[2], w=.9)
    for x, h in ((-22, 9), (-14, 13), (-4, 15), (5, 10)):
        a.shape([(cx + x - 3, cy - 10), (cx + x - 6, cy - 11 - h), (cx + x + 4, cy - 13)], FLESH[0], FLESH[1], w=.9)
    gape = 3 + p.coil * 8 + p.hit * 17 - p.rec * 2
    mouth = spline([(cx - 4, cy + 1, 1), (cx + 12, cy - 2 - gape * .5), (cx + 31, cy - 4 - gape * .45, 1), (cx + 27, cy + 5 + gape * .5), (cx + 10, cy + 8 + gape * .45)], step=2)
    a.shape(mouth, MAW, w=1.6)
    if gape > 8:
        a.stroke([(cx + 4, cy + 4), (cx + 16, cy + 5 + gape * .1), (cx + 28 + p.hit * 9, cy + gape * .1)], "#c2566a", 4.0, .9, .3)
    teeth(a, cx + 6, cx + 30, cy - 3 - gape * .45, 1, 6, 5)
    teeth(a, cx + 7, cx + 27, cy + 6 + gape * .45, -1, 5, 4.6)
    for x, y, r in ((2, -15, 4.2), (13, -12, 3.4)):
        a.shape(oval(cx + x, cy + y - p.coil * 3, r + 1.6, r + 1.4), SKIN[0], SKIN[1], w=1.2)
        eye(a, cx + x + 1, cy + y - p.coil * 3, r * .75, SICK)


def mantis(a, p):
    """A sickle-armed insect as tall as a gatepost."""
    for i, (x, pair) in enumerate(((-18, 0), (-8, 1), (2, 0))):
        f, up = p.leg(pair)
        limb(a, [(x * .5 - 3, -22), (x - 9 + i * 2 + f * .6, -26 - up), (x - 8 + i * 4 + f, -1 - up)], CHITIN, 3.0)
    cx, cy = p.lean * .7, -26 + p.bob
    a.shape(spline([(cx - 32, cy - 12, 1), (cx - 20, cy - 13), (cx - 4, cy - 4), (cx + 1, cy + 5), (cx - 14, cy + 6), (cx - 28, cy - 2)], step=2), CHITIN[0], CHITIN[1], (-.08, -.18), w=1.6)
    for k in range(3):
        a.stroke([(cx - 24 + k * 8, cy - 11 + k * 3), (cx - 23 + k * 8, cy - 2 + k * 3), (cx - 18 + k * 8, cy + 3 + k)], CHITIN[2], 1.6)
    wing = -6 - p.coil * 12 - p.hit * 8
    a.shape(spline([(cx - 4, cy - 9, 1), (cx - 24, cy - 24 + wing * .5), (cx - 36, cy - 17 + wing), (cx - 22, cy - 12), (cx - 8, cy - 4, 1)], step=3), "#a89ac0", "#8474a0", w=1.0)
    limb(a, [(cx - 3, cy), (cx + 6, cy - 14 - p.coil * 4), (cx + 9 + p.hit * 3, cy - 24 - p.coil * 4)], CHITIN, 7)
    hx, hy = cx + 12 + p.hit * 8 - p.coil * 3, cy - 29 - p.coil * 4
    a.shape(spline([(hx - 9, hy - 5, 1), (hx + 2, hy - 7), (hx + 10, hy - 4, 1), (hx + 4, hy + 5), (hx + 1, hy + 9, 1), (hx - 3, hy + 4)], step=2), PALE[0], PALE[1], (-.1, -.18), w=1.4)
    eye(a, hx - 5, hy - 3, 2.8, "#ff8a5c")
    eye(a, hx + 6, hy - 2, 2.4, "#ff8a5c")
    for s in (-1, 1):
        limb(a, [(hx + s * 2, hy - 6), (hx + s * 9, hy - 16), (hx + s * 17, hy - 18)], CHITIN, 1.6)
    for off in (-4, 6):
        ex = cx + 17 + off - p.coil * 14 + p.hit * 6
        ey = cy - 14 - p.coil * 22 + p.hit * 6
        limb(a, [(cx + 7, cy - 17), (ex, ey)], CHITIN, 4.2)
        tx = ex + 9 + p.hit * 14 - p.coil * 4
        ty = ey + 14 + p.hit * 2 - p.coil * 22
        a.shape(spline([(ex - 3, ey - 2, 1), (ex + 9 + p.hit * 6, ey - 5 - p.coil * 8), (tx, ty, 1), (ex + 6 + p.hit * 4, ey + 2 - p.coil * 4), (ex + 1, ey + 3, 1)], step=2), BONE[0], BONE[1], (-.1, -.14), w=1.2)


# ------------------------------------------------------------------ conservatory
def biter(a, p):
    """A snapping trap on a long neck, dragging its roots."""
    for i, (x, out) in enumerate(((-8, -20), (-4, -9), (4, 11), (8, 19))):
        f, up = p.leg(i % 2)
        limb(a, [(x * .5, -10), (out * .7 + f * .5, -10 - up), (out + f, -1 - up)], MOSS, 4.0)
    a.shape(spline([(-13, -3), (-14, -16), (-2, -21), (12, -16), (12, -4), (0, 1)], step=2), MOSS[0], MOSS[1], (-.1, -.16), w=1.6)
    for x, s in ((-12, -1), (10, 1)):
        a.shape(spline([(x, -12, 1), (x + s * 17, -25), (x + s * 23, -14, 1), (x + s * 11, -10)], step=2), MOSS[0], MOSS[1], w=1.1)
    hx = 6 - p.coil * 18 + p.hit * 20 - p.hurt * 6
    hy = -40 - p.coil * 7 + p.hit * 17 + p.bob + p.rec * 8
    limb(a, [(0, -16), (-10 - p.coil * 4 + p.hit * 6, -30), (hx - 9, hy + 3)], MOSS, 7)
    open_ = 6 + p.coil * 9 + p.hit * 2 - p.rec * 5
    for s in (-1, 1):
        lobe = spline([(hx - 10, hy + s * 2, 1), (hx - 3, hy + s * (open_ + 11)), (hx + 12, hy + s * (open_ + 8)), (hx + 21, hy + s * open_ * .7, 1), (hx + 6, hy + s * 3)], step=2)
        a.shape(lobe, FLESH[0] if s < 0 else FLESH[1], FLESH[1] if s < 0 else FLESH[2], (-.08, -.18), w=1.6)
        for k in range(5):
            x = hx + 1 + k * 4.4
            y = hy + s * (3 + open_ * .1 * k)
            a.shape([(x - 1.6, y + s * 2), (x + 2.6, y - s * 5), (x + 2.2, y + s * 2)], BONE[0], w=.6)
    a.shape(spline([(hx - 8, hy, 1), (hx + 6, hy - open_ * .5), (hx + 16, hy, 1), (hx + 4, hy + open_ * .5)], step=2), MAW, w=0)
    for x, y in ((-2, -1), (7, 0)):
        a.shape(oval(hx + x, hy - open_ - 6 + y, 1.8, 1.8), SICK, w=.6)


def wisp(a, p):
    """A drifting husk with a skull of seed, shedding poison."""
    cy = -36 + p.bob * 2 + (sin(p.step * pi / 2) * 3 if p.step >= 0 else 0) - p.coil * 7 + p.hit * 6
    cx = p.lean * .6
    a.glow(cx, cy, 27 + p.coil * 9, 27 + p.coil * 9, SICK, .34, grow=False)
    for i, x in enumerate((-11, -3, 6, 12)):
        sway = sin((p.step if p.step >= 0 else 0) * pi / 2 + i) * 4
        limb(a, [(cx + x * .6, cy + 9), (cx + x + sway - p.hit * 6, cy + 20), (cx + x * 1.2 - sway - p.hit * 10, cy + 29 + (i % 2) * 3)], MOSS, 2.2)
    for turn, size in ((-2.7, 22), (-1.9, 26), (-1.1, 23), (-.35, 18), (2.9, 19)):
        t = turn + (p.coil * .2 if turn < -1.5 else -p.coil * .2)
        r = size * (1 + p.coil * .15)
        a.shape(spline([(cx, cy, 1), (cx + cos(t - .3) * r * .7, cy + sin(t - .3) * r * .7), (cx + cos(t) * r, cy + sin(t) * r, 1), (cx + cos(t + .3) * r * .6, cy + sin(t + .3) * r * .6)], step=2), "#b7a35c", "#84743e", w=1.1)
    a.shape(spline([(cx - 11, cy - 3), (cx - 5, cy - 12), (cx + 8, cy - 11), (cx + 13, cy - 1), (cx + 7, cy + 7), (cx + 4, cy + 13), (cx - 4, cy + 9)], step=2), PALE[0], PALE[1], (-.1, -.16), w=1.5)
    for x in (-2, 7):
        a.shape(oval(cx + x, cy - 2, 3.0, 3.8), MAW, w=0)
        eye(a, cx + x + .5, cy - 2, 1.5, SICK)
    a.stroke([(cx - 1, cy + 7), (cx + 2, cy + 5 + p.hit * 4), (cx + 6, cy + 7)], MAW, 2.6 + p.hit * 3)
    if p.hit:
        for x, y, r in ((18, -2, 4), (25, 5, 3), (22, -9, 2.4)):
            a.shape(oval(cx + x, cy + y, r, r), SICK, w=.6)


def pot(a, p):
    """A broken pot that got up, with something hungry planted in it."""
    for i, (x, out) in enumerate(((-9, -18), (-4, -7), (4, 8), (9, 19))):
        f, up = p.leg(i % 2)
        limb(a, [(x, -18), (out * .9 + f * .5, -15 - up), (out + f, -1 - up)], BARK, 4.6)
        claw(a, out + f, -1 - up, .2, 4, BARK)
    tilt = -p.coil * 6 + p.hit * 9
    cx, cy = p.lean * .7, -25 + p.bob + p.coil * 4
    body = hew([(cx - 16 + tilt, cy - 14), (cx + 17 + tilt, cy - 16), (cx + 11, cy + 12), (cx - 11, cy + 13)], 1.6, 8)
    a.shape(body, CLAY[0], CLAY[1], (-.14, -.08), w=1.8)
    a.shape(hew([(cx - 19 + tilt, cy - 20), (cx + 20 + tilt, cy - 23), (cx + 19 + tilt, cy - 13), (cx - 18 + tilt, cy - 11)], 1.2, 8), CLAY[0], CLAY[1], (-.04, -.2), w=1.6)
    a.stroke([(cx + 4 + tilt, cy - 12), (cx - 1, cy - 4), (cx + 6, cy + 1), (cx + 2, cy + 11)], CLAY[2], 2.0, straight=True)
    a.shape(spline([(cx - 8, cy - 5, 1), (cx - 3, cy - 9), (cx, cy - 2, 1)], step=2), MAW, w=.6)
    for x in (-9, 8):
        eye(a, cx + x, cy - 2 + abs(x) * .2, 1.8, "#ff8a5c")
    open_ = 4 + p.coil * 8 + p.hit * 8
    mx, my = cx + tilt * 1.3, cy - 22
    for s in (-1, 1):
        for x, h in ((5, 17), (11, 13), (15, 8)):
            a.shape([(mx + s * x - 3, my + 1), (mx + s * (x + open_ * .5), my - h - open_ * .4), (mx + s * x + 4, my)], MOSS[0], MOSS[1], w=1.0)
    a.shape(spline([(mx - 12, my), (mx - 8, my - 8 - open_), (mx + 9, my - 9 - open_), (mx + 13, my), (mx, my + 3)], step=2), FLESH[0], FLESH[1], (-.1, -.16), w=1.5)
    a.shape(spline([(mx - 8, my - 4), (mx, my - 6 - open_ * .7), (mx + 9, my - 4), (mx, my - 1)], step=2), MAW, w=.9)
    teeth(a, mx - 7, mx + 8, my - 5 - open_ * .55, 1, 5, 4)
    teeth(a, mx - 6, mx + 7, my - 2, -1, 4, 3.6)


def strangler(a, p):
    """A walking knot of vine around a single wet eye."""
    for pair, x in ((0, -9), (1, 9)):
        f, up = p.leg(pair)
        for d in (-4, 3):
            limb(a, [(x * .5 + d, -24), (x + d + f * .6, -13 - up), (x + d * 2 + f, -1 - up)], MOSS, 4.0)
    cx, cy = p.lean * .6, -37 + p.bob + p.coil * 3
    a.shape(spline([(cx - 10, cy + 16), (cx - 14, cy), (cx - 9, cy - 16), (cx + 4, cy - 21), (cx + 13, cy - 8), (cx + 11, cy + 10), (cx, cy + 18)], step=3), MOSS[1], MOSS[2], (-.1, -.12), w=1.8)
    for k, (y, lean) in enumerate(((10, 5), (1, -6), (-8, 6), (-14, -4))):
        limb(a, [(cx - 12, cy + y + lean * .5), (cx, cy + y + 2), (cx + 12, cy + y - lean * .5)], MOSS, 3.4)
    a.shape(oval(cx + 3, cy - 8, 8.5, 7.5), PALE[0], PALE[1], w=1.4)
    eye(a, cx + 5 + p.hit * 2, cy - 8, 4.2 - p.coil * 1.4, "#ff9a5c")
    for x, y, s in ((-9, -20, -1), (8, -22, 1)):
        a.shape(spline([(cx + x, cy + y, 1), (cx + x + s * 9, cy + y - 13), (cx + x + s * 5, cy + y - 2)], step=2), FLESH[0], FLESH[1], w=.9)
    # two lashes: coiled to gather, flung straight to strike
    for off, amp in ((-6, -1), (4, 1)):
        if p.hit:
            pts = [(cx + 8, cy + off), (cx + 22, cy + off - 5 * amp), (cx + 39, cy + off + amp * 3)]
        else:
            r = 10 + p.coil * 6
            pts = [(cx + 9, cy + off), (cx + 18 - p.coil * 16, cy + off - r), (cx + 27 - p.coil * 30, cy + off + 2 - p.coil * 10), (cx + 21 - p.coil * 20, cy + off + 8)]
        limb(a, pts, MOSS, 3.8)
        claw(a, pts[-1][0], pts[-1][1], .2 if p.hit else 1.6, 5)


# ------------------------------------------------------------------ fungal deep
def sporeling(a, p):
    """A small grey-skinned ghoul grown from a corpse of fungus."""
    for pair, x in ((0, -6), (1, 6)):
        f, up = p.leg(pair)
        limb(a, [(x * .5, -16), (x + f * .5 + 2, -9 - up), (x + f, -1 - up)], PALE, 3.6)
        claw(a, x + f + 1, -1 - up, .2, 4, PALE)
    cx, cy = p.lean, -22 + p.bob + p.coil * 6
    limb(a, [(cx - 4, cy - 2), (cx - 14, cy + 4), (cx - 12 + p.hit * 18, cy + 13 - p.coil * 16)], PALE, 3.0)
    a.shape(spline([(cx - 8, cy + 8), (cx - 9, cy - 5), (cx, cy - 10), (cx + 8, cy - 3), (cx + 6, cy + 8)], step=2), PALE[0], PALE[1], (-.1, -.16), w=1.4)
    hx, hy = cx + 4 + p.hit * 5, cy - 14
    a.shape(spline([(hx - 7, hy + 7), (hx - 6, hy - 3), (hx + 8, hy - 2), (hx + 9, hy + 6), (hx + 1, hy + 10)], step=2), PALE[1], PALE[2], w=1.3)
    eye(a, hx, hy + 2, 1.9, SPORE)
    eye(a, hx + 6, hy + 2, 1.5, SPORE)
    teeth(a, hx - 2, hx + 7, hy + 6, 1, 4, 3.0 + p.coil * 2 + p.hit * 3)
    cap = spline([(hx - 19, hy + 2, 1), (hx - 11, hy - 11), (hx + 1, hy - 15), (hx + 13, hy - 9), (hx + 18, hy + 3, 1), (hx + 9, hy - 3), (hx + 3, hy + 1, 1), (hx - 4, hy - 4), (hx - 10, hy + 3, 1)], step=2)
    a.shape(cap, FUNGUS[0], FUNGUS[1], (-.1, -.2), w=1.6)
    for x, y, r in ((-8, -7, 2.2), (4, -10, 2.8), (10, -5, 1.8)):
        a.shape(oval(hx + x, hy + y, r, r * .8), SPORE, w=.5)
    for x, run in ((-14, 9), (14, 7)):
        a.stroke([(hx + x, hy + 1), (hx + x - 1, hy + 1 + run)], FUNGUS[2], 2.4, .9, .1)
    ex, ey = cx + 13 + p.hit * 14 - p.coil * 16, cy + 10 - p.coil * 22
    limb(a, [(cx + 4, cy - 3), (cx + 12 - p.coil * 8, cy + 1 - p.coil * 8), (ex, ey)], PALE, 3.4)
    claw(a, ex, ey, .6 - p.coil * 1.4, 8)


def knight(a, p):
    """A hulking fungal guard behind a shelf of hard growth."""
    for pair, x in ((0, -11), (1, 9)):
        f, up = p.leg(pair)
        limb(a, [(x * .6, -20), (x + f * .5, -11 - up), (x + f, -3 - up)], PALE, 8)
        a.shape(spline([(x + f - 8, -up, 1), (x + f - 5, -7 - up), (x + f + 7, -7 - up), (x + f + 11, -up, 1)], step=2), FUNGUS[1], FUNGUS[2], w=1.2)
    cx, cy = p.lean * .6 - 3, -34 + p.bob + p.coil * 2
    a.shape(spline([(cx - 14, cy + 16), (cx - 18, cy - 4), (cx - 8, cy - 17), (cx + 10, cy - 14), (cx + 15, cy + 2), (cx + 9, cy + 17), (cx - 3, cy + 20)], step=3), PALE[0], PALE[1], (-.14, -.1), w=2.0)
    for k in range(3):
        a.stroke([(cx - 13, cy - 2 + k * 7), (cx - 3, cy + 2 + k * 7), (cx + 11, cy - 4 + k * 7)], PALE[2], 2.2)
    gx = cx - 18 - p.coil * 4 + p.hit * 40
    gy = cy + 2 - p.coil * 32 + p.hit * 18
    limb(a, [(cx - 12, cy - 6), (cx - 24 + p.hit * 24, cy - 4 - p.coil * 16), (gx, gy)], PALE, 6)
    t = -2.2 - p.coil * .4 + p.hit * 2.4
    limb(a, [(gx, gy), (gx + cos(t) * 14, gy + sin(t) * 14)], BARK, 4)
    bx, by = gx + cos(t) * 22, gy + sin(t) * 22
    a.shape(spline([(bx - 10, by + 4, 1), (bx - 7, by - 9), (bx + 5, by - 11), (bx + 12, by + 1, 1), (bx + 1, by + 6)], step=2), BONE[0], BONE[1], (-.1, -.18), w=1.5)
    hx, hy = cx + 5, cy - 19
    a.shape(spline([(hx - 8, hy + 6), (hx - 6, hy - 4), (hx + 8, hy - 3), (hx + 9, hy + 8), (hx, hy + 9)], step=2), FUNGUS[2], w=1.2)
    eye(a, hx + 2, hy + 2, 1.7, SPORE)
    eye(a, hx + 7, hy + 2, 1.4, SPORE)
    helm = spline([(hx - 17, hy + 1, 1), (hx - 13, hy - 14), (hx - 1, hy - 21), (hx + 14, hy - 15), (hx + 19, hy - 1, 1), (hx + 6, hy - 5), (hx - 5, hy - 3)], step=2)
    a.shape(helm, FUNGUS[0], FUNGUS[1], (-.1, -.2), w=1.8)
    a.shape([(hx - 1, hy - 19), (hx + 4, hy - 30), (hx + 7, hy - 18)], BONE[0], w=1.0)
    for x, y, r in ((-8, -11, 2.4), (8, -12, 2.0), (-1, -15, 1.6)):
        a.shape(oval(hx + x, hy + y, r, r * .8), SPORE, w=.5)
    sx, sy = cx + 17 + p.lean * .5 - p.coil * 3, cy + 4 - p.hit * 10
    shield = spline([(sx - 9, sy - 19, 1), (sx + 7, sy - 22), (sx + 15, sy - 5), (sx + 12, sy + 14), (sx + 1, sy + 22, 1), (sx - 8, sy + 10), (sx - 11, sy - 6)], step=2)
    a.shape(shield, "#9c7a62", "#74564e", (-.12, -.1), w=1.8)
    for r in (.62, .3):
        a.stroke([(sx - 6 * r, sy - 14 * r), (sx + 10 * r, sy - 6 * r), (sx + 8 * r, sy + 12 * r), (sx - 4 * r, sy + 8 * r), (sx - 6 * r, sy - 14 * r)], "#4e3a3c", 1.6)


def mimic(a, p):
    """It was a clump of glowing caps a moment ago."""
    sleeping = p.step < 0 and not (p.coil or p.hit or p.hurt or p.rec or p.bob)
    open_ = 0 if sleeping else 5 + p.coil * 8 + p.hit * 14 - p.rec * 3
    cx, cy = p.lean * .6, -13 + p.bob - (0 if sleeping else 6) - p.hit * 5
    if not sleeping:
        for i, (x, out) in enumerate(((-12, -24), (-6, -10), (6, 12), (12, 25))):
            f, up = p.leg(i % 2)
            limb(a, [(x, cy + 5), (out * .8 + f * .5, cy - 2 - up), (out + f, -1 - up)], PALE, 3.6)
    a.shape(spline([(cx - 20, cy + 8), (cx - 17, cy - 3), (cx, cy - 1), (cx + 18, cy - 4), (cx + 21, cy + 8), (cx, cy + 13)], step=3), FUNGUS[1], FUNGUS[2], (-.08, -.2), w=1.6)
    if open_:
        a.shape(spline([(cx - 17, cy - 3, 1), (cx, cy - 6 - open_), (cx + 18, cy - 5, 1), (cx, cy + 3)], step=2), MAW, w=1.3)
        teeth(a, cx - 15, cx + 16, cy - 3, -1, 7, 6 + open_ * .15)
        a.stroke([(cx - 6, cy - 2), (cx + 6 + p.hit * 8, cy - open_ * .6), (cx + 18 + p.hit * 18, cy - open_ * .4)], "#c2566a", 4.0, .9, .3)
    lid = -open_
    for x, y, rx, h in ((-13, -5, 10, 13), (9, -7, 12, 17), (-2, -9, 9, 22)):
        a.glow(cx + x, cy + y - h + lid, rx * 1.9, rx * 1.6, SPORE, .42, grow=False)
        limb(a, [(cx + x, cy + y + lid * .7), (cx + x - 1, cy + y - h + 4 + lid)], PALE, 4.0)
        a.shape(spline([(cx + x - rx, cy + y - h + 5 + lid, 1), (cx + x - rx * .4, cy + y - h - 6 + lid), (cx + x + rx * .6, cy + y - h - 4 + lid), (cx + x + rx, cy + y - h + 6 + lid, 1), (cx + x, cy + y - h + 3 + lid)], step=2), "#4aa0a4", "#2e6478", (-.1, -.2), w=1.4)
        a.shape(oval(cx + x - 2, cy + y - h - 1 + lid, 1.8, 1.4), "#d8fff4", w=0)
    if open_:
        teeth(a, cx - 14, cx + 14, cy - 7 - open_ * .7, 1, 6, 5)
        eye(a, cx - 9, cy + 5, 2.0, EYE)
        eye(a, cx + 10, cy + 5, 2.4, EYE)


def puffball(a, p):
    """A swollen sac that wants to be near you when it goes."""
    swell = 1.0 + p.coil * .32 + p.hit * .5 - p.rec * .2
    for pair, x in ((0, -9), (1, 9)):
        f, up = p.leg(pair)
        limb(a, [(x * .6, -10), (x + f * .6, -5 - up), (x + f, -1 - up)], PALE, 5)
    cx, cy = p.lean * .4, -26 + p.bob * 1.4
    r = 19 * swell
    a.glow(cx, cy, r * 1.5, r * 1.4, SPORE, .2 + p.coil * .3, grow=False)
    body = spline([(cx - r, cy + 3), (cx - r * .8, cy - r * .7), (cx - r * .1, cy - r), (cx + r * .72, cy - r * .74), (cx + r, cy), (cx + r * .62, cy + r * .76), (cx - r * .12, cy + r * .84), (cx - r * .76, cy + r * .62)], step=3)
    a.shape(body, "#b0a0b8", "#806c92", (-.12, -.16), w=1.8)
    for pts in ([(-.8, -.2), (-.45, -.05), (-.3, -.4)], [(.1, -.9), (.2, -.5), (.55, -.35)], [(-.5, .55), (-.2, .3), (-.25, .05)], [(.8, .25), (.5, .35), (.45, .65)]):
        a.stroke([(cx + u * r, cy + v * r) for u, v in pts], "#6a3e68", 1.8 + p.coil * 1.4)
    for u, v, s in ((-.45, -.55, 4.4), (.45, -.3, 3.4), (-.1, .5, 3.0)):
        a.shape(oval(cx + u * r, cy + v * r, s * swell, s * .8 * swell), SPORE if p.coil or p.hit else "#8a76a0", w=.9)
    # A torn mouth that splits the sac, and three eyes that do not match.
    gape = .14 + p.coil * .2 + p.hit * .24
    maw = spline([(cx - r * .1, cy + r * .14, 1), (cx + r * .3, cy + r * (.1 - gape * .4)), (cx + r * .96, cy + r * .02, 1), (cx + r * .6, cy + r * (.22 + gape)), (cx + r * .2, cy + r * (.16 + gape * .8))], step=2)
    a.shape(maw, MAW, w=1.3)
    teeth(a, cx, cx + r * .86, cy + r * (.12 - gape * .3), 1, 6, 5)
    teeth(a, cx + r * .14, cx + r * .72, cy + r * (.18 + gape * .7), -1, 4, 4)
    eye(a, cx + r * .34, cy - r * .3, 3.2, "#ff8a5c")
    eye(a, cx + r * .68, cy - r * .34, 1.4)
    eye(a, cx - r * .06, cy - r * .18, 1.2)


def seedpod(a, p):
    """A feeding pod: it only swells and waits to be eaten."""
    s = 1.0 + (0 if p.step < 0 else p.step * .03) + p.hit * .1
    a.glow(0, -20, 26, 26, SICK, .4, grow=False)
    for pts in ([(-6, -2), (-20, -1), (-25, 2)], [(6, -2), (18, -4), (25, 1)], [(0, -3), (3, 2), (-4, 4)]):
        limb(a, pts, MOSS, 4)
    a.shape(spline([(-12 * s, -6), (-14 * s, -23), (-3, -37 * s, 1), (12 * s, -24), (12 * s, -7), (0, 0)], step=3), "#9a8c48", "#6e6438", (-.12, -.14), w=1.7)
    for pts in ([(-3, -35), (-8, -20), (-3, -3)], [(-1, -34), (7, -20), (4, -3)]):
        a.stroke(pts, "#4e4628", 1.8)
    for x, y in ((-6, -15), (5, -23), (3, -10)):
        a.shape(oval(x, y, 2.8, 3.2), SICK, w=.6)
    for x, k in ((-10, -1), (10, 1)):
        a.shape(spline([(x, -7, 1), (x + k * 12, -19), (x + k * 14, -6, 1), (x + k * 6, -4)], step=2), MOSS[0], MOSS[1], w=1.0)


SHEETS = {"grub": grub, "spore": spore, "stump": stump, "stalker": stalker, "thornback": thornback, "husk": husk, "mire": mire, "mantis": mantis,
          "biter": biter, "wisp": wisp, "pot": pot, "strangler": strangler, "sporeling": sporeling, "knight": knight, "mimic": mimic, "puffball": puffball,
          "seedpod": seedpod}


def fallen(pen, draw):
    """The body comes apart: tipped over, flattened and greyed."""
    pen.parts.append('<g transform="translate(-4 -2) rotate(-24) scale(1.1 .55)" opacity=".92">')
    draw(pen, Pose(dict(hurt=1)))
    pen.parts.append("</g>")


def sheet(draw, size=96, scale=1.0, foot=78):
    parts, defs = [], []
    for i, data in enumerate(POSES):
        pen = Pen()
        if data.get("dead"):
            fallen(pen, draw)
        else:
            draw(pen, Pose(data))
        lift = f" scale({scale})" if scale != 1.0 else ""
        defs += pen.defs
        parts.append(f'<g transform="translate({i * size + size // 2} {foot}){lift}">{"".join(pen.parts)}</g>')
    return (f'<svg {MARK} xmlns="http://www.w3.org/2000/svg" width="{size * FRAMES}" height="{size}" viewBox="0 0 {size * FRAMES} {size}">'
            f'<defs>{"".join(defs)}</defs>{"".join(parts)}</svg>\n')


def build(preview=None):
    OUT.mkdir(parents=True, exist_ok=True)
    made = {name: sheet(draw) for name, draw in SHEETS.items()}
    # The Hollow Stag: the oldest stalker, far larger, with a crown of horn.
    made["hollow"] = sheet(lambda a, p: stalker(a, p, 1.75), 160, 1.75, 142)
    for name, text in made.items():
        (OUT / f"{name}.svg").write_text(text, encoding="utf-8", newline="\n")
    if preview:
        rows = []
        for i, (name, text) in enumerate(made.items()):
            if name == "hollow":
                continue
            body = text[text.index(">") + 1:text.rindex("</svg>")]
            rows.append(f'<g transform="translate(0 {i * 96})">{body}</g>')
        h = (len(made) - 1) * 96
        preview.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="1152" height="{h}" viewBox="0 0 1152 {h}"><rect width="1152" height="{h}" fill="#545843"/>{"".join(rows)}</svg>\n', encoding="utf-8")
    print(f"{len(made)} creature sheets")


if __name__ == "__main__":
    build(Path(sys.argv[1]) if len(sys.argv) > 1 else None)
