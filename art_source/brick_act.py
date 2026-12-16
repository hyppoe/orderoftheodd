"""Brick's action frames. Every stone, the core, the flower and each loose chip is
posed separately in every frame, so the construct breaks apart and reassembles.

Rows: dodge, jab, cross, keystone, demolition, stone orbit, tremor line,
borrowed power, cathedral fall, hurt, recover. Six frames each:
gather, anticipation, strike, impact, follow-through, settle.

Positions are offsets in logical pixels from the parts' resting places, facing right.
"""
import importlib.util
from math import cos, sin, pi
from pathlib import Path

spec = importlib.util.spec_from_file_location("kit", Path(__file__).with_name("007b.py"))
kit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(kit)
path, line, group, closed, DEST = kit.path, kit.line, kit.group, kit.closed, kit.DEST

CELL = (192, 144)
INK, CLAY, DARK = kit.INK, kit.CLAY, kit.DARK_CLAY
EMBER, GLOW, PALE, DUST = "#e59a44", "#ffd477", "#fff0bd", "#cdb589"

# Matches brick_rig.gd so frames and the movement rig line up.
HOME = {"s4": (0, -24), "s0": (-11, -17), "s1": (11, -18), "s2": (-12, -4), "s3": (12, -3), "s5": (0, 6),
        "core": (0, -9), "flower": (0, -31), "p0": (-23, -20), "p1": (22, -24), "p2": (19, 8)}
CENTRE = {"core": (26, 26), "flower": (18, 16), "p0": (8, 8), "p1": (8, 8), "p2": (8, 8)}
ORDER = ["p0", "s4", "s0", "s1", "core", "s2", "s3", "s5", "flower", "p1", "p2"]


def art(name):
    text = (DEST / f"brick_{name}.svg").read_text(encoding="utf-8")
    return text[text.index(">") + 1:text.rindex("</svg>")]


def units(x, y):
    """Logical offset from the actor to cell units."""
    return 96 + 2 * x, 102 + 2 * y


def part(name, dx=0, dy=0, turn=0, sx=1.0, sy=1.0):
    hx, hy = HOME[name]
    x, y = units(hx + dx, hy + dy)
    cx, cy = CENTRE.get(name, (19, 19))
    return group([art(name)], f"translate({x:.1f} {y:.1f}) rotate({turn:.0f}) scale({sx:.2f} {sy:.2f}) translate({-cx} {-cy})")


def body(pose):
    """pose: {part: (dx, dy, turn, sx, sy)}; anything omitted rests at home."""
    return [part(name, *pose.get(name, ())) for name in ORDER]


# ---- drawn accents, all placed by hand ------------------------------------
def shape(points, fill, width=1.6, ink=INK, opacity=1):
    return path(closed(points), fill, width, ink, opacity)


def dust(x, y, s=1.0, flip=1):
    x, y = units(x, y)
    p = [(-14, 3), (-12, -4), (-5, -5), (-2, -11), (6, -10), (8, -4), (15, -3), (14, 4), (3, 6), (-6, 5)]
    return shape([(x + a * s * flip, y + b * s) for a, b in p], DUST, 1.4, "#8d7457", .85)


def crack(x, y, reach, rise=0):
    x, y = units(x, y)
    r = reach * 2
    return (line(f"M{x} {y} l{r*.22:.0f} {-4+rise} l{r*.13:.0f} {7} l{r*.3:.0f} {-6} l{r*.35:.0f} {3+rise}", INK, 2.6)
            + line(f"M{x+r*.35:.0f} {y+3} l{r*.08:.0f} {7} l{r*.14:.0f} {1}", INK, 1.6))


def smear(x0, y0, x1, y1, fat=7):
    """A tapered brick-red sweep from where a stone was to where it is."""
    a, b = units(x0, y0), units(x1, y1)
    mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    return path(f"M{a[0]:.0f} {a[1]:.0f} Q{mx:.0f} {my-fat*1.9:.0f} {b[0]:.0f} {b[1]-fat*.5:.0f} "
                f"Q{b[0]+3:.0f} {b[1]:.0f} {b[0]:.0f} {b[1]+fat*.6:.0f} Q{mx:.0f} {my-fat*.3:.0f} {a[0]:.0f} {a[1]:.0f}Z",
                "#d99a72", 0, opacity=.7)


def flare(x, y, s=1.0):
    x, y = units(x, y)
    p = [(0, -19), (4, -7), (15, -11), (9, -1), (20, 4), (7, 6), (8, 17), (-1, 9), (-12, 15), (-8, 4), (-19, 0), (-7, -4), (-11, -15), (-3, -8)]
    return (path("M" + " L".join(f"{x+a*s:.0f} {y+b*s:.0f}" for a, b in p) + "Z", GLOW, 0, opacity=.8)
            + shape([(x + a * s * .42, y + b * s * .4) for a, b in p[::2]], PALE, 0, opacity=.9))


def thread(a, b, sag=6, color=EMBER):
    """A strand of glowing mortar pulling two points together."""
    p, q = units(*a), units(*b)
    return line(f"M{p[0]:.0f} {p[1]:.0f} Q{(p[0]+q[0])/2+3:.0f} {(p[1]+q[1])/2+sag*2:.0f} {q[0]:.0f} {q[1]:.0f}", color, 2.2, .9)


def chip(x, y, turn=0, s=1.0):
    x, y = units(x, y)
    return group([shape([(-5, -2), (-1, -5), (6, -1), (3, 5), (-3, 3)], CLAY, 1.6)],
                 f"translate({x:.0f} {y:.0f}) rotate({turn}) scale({s})")


def shadow_rock(x, y, turn, s):
    """A block of old masonry called down from above."""
    x, y = units(x, y)
    face = [(-17, -10), (-4, -16), (15, -11), (17, 6), (6, 15), (-12, 12), (-19, 2)]
    return group([shape(face, DARK, 2.6), shape([(a * .68, b * .66 - 3) for a, b in face], CLAY, 0),
                  line("M-9 4 l7 3 l2 6", DARK, 1.8)], f"translate({x:.0f} {y:.0f}) rotate({turn}) scale({s})")


# ---- the actions -----------------------------------------------------------
def fists(which, reach, gather):
    """Jab, cross and keystone: one stone is drawn back, then thrown out and caught."""
    hx, hy = HOME[which]
    out = (reach - hx, -11 - hy)
    other = "s2" if which != "s2" else "s3"
    lead = 1.35 if which == "s4" else 1.18

    def pose(fist, lean, extra=None):
        p = {n: (lean * w, 0, lean * w * .9) for n, w in
             (("s4", 1.0), ("s0", .7), ("s1", .9), ("s2", .35), ("s3", .5), ("s5", .1), ("core", .6), ("flower", 1.3))}
        p["p0"], p["p1"], p["p2"] = (lean * 1.6, 2, lean * 20), (-lean, -3, lean * -25), (lean * .8, 1, lean * 30)
        p[which] = fist
        p.update(extra or {})
        return p

    frames = []
    frames.append(body(pose((-9 - hx * .4, -3, -30, 1.05, 1.0), -2, {other: (-2, -3, -8)})) + [thread((-9, hy - 3), (0, -9), -3)])
    frames.append(body(pose((-gather - hx, -7 - (4 if which == "s4" else 0), -70, lead, lead * .92), -4,
                            {"core": (-3, 1, 0, 1.15, 1.15), "s5": (-1, 1, 0, 1.08, .92)}))
                  + [flare(-3, -8, .55), thread((-gather, hy - 7), (-3, -8), -5)])
    frames.append([smear(-gather * .5, -13, reach - 6, -11, 9)]
                  + body(pose((out[0] * .72, out[1], 25, lead * 1.2, lead * .8), 4)) + [chip(-10, -20, 40, .8)])
    hit = [smear(2, -12, reach - 4, -11, 6)] + body(pose((out[0], out[1], 8, lead * .86, lead * 1.2), 5,
                                                         {"core": (4, 0, 0, 1.1, .95)}))
    hit += [dust(reach + 8, -8, .7), chip(reach + 9, -22, 70), chip(reach + 11, 0, 200, .8)]
    if which == "s4":
        hit += [crack(reach - 20, 12, 30), dust(reach - 6, 12, 1.1), flare(reach + 2, -11, .7)]
    frames.append(hit)
    frames.append(body(pose((out[0] * .55, out[1] + 3, -14, 1.04, .98), 2)) + [thread((reach * .5, -9), (0, -9), 5), dust(reach + 6, -6, .45)])
    frames.append(body(pose((out[0] * .14, out[1] * .1 - 1, -5), .5)) + [thread((hx + 4, hy), (0, -9), 2)])
    return frames


def dodge():
    """The stack bursts apart, the core shoots ahead and the stones chase it."""
    a = {"s4": (-2, 8, -12, 1.1, .85), "s0": (3, 5, 14), "s1": (-3, 6, -10), "s2": (2, -1, 8, 1.1, .9),
         "s3": (-2, 0, -8, 1.1, .9), "s5": (0, 1, 0, 1.18, .82), "flower": (-1, 9, -10), "core": (0, 4, 0, 1.2, .85)}
    b = {"s4": (-13, -1, -80), "s0": (-9, -9, -150), "s1": (6, -10, 95), "s2": (-18, 3, -120), "s3": (4, 5, 70),
         "s5": (-7, 2, -45), "flower": (-12, -5, -40), "core": (8, -1, 0, 1.3, .8), "p0": (-12, 3, 90), "p1": (-20, 2, -70), "p2": (-26, -5, 130)}
    c = {"s4": (-26, 3, -190), "s0": (-18, -11, -250), "s1": (-9, -13, 210), "s2": (-30, 2, -230), "s3": (-15, 9, 170),
         "s5": (-21, 4, -130), "flower": (-26, -2, -110), "core": (15, 0, 0, 1.45, .72), "p0": (-28, 7, 190), "p1": (-38, 5, -170), "p2": (-42, -8, 260)}
    d = {"s4": (-18, -6, -300), "s0": (-8, -5, -330), "s1": (-10, -2, 310), "s2": (-19, -2, -320), "s3": (-6, 3, 290),
         "s5": (-11, -1, -250), "flower": (-17, -9, -250), "core": (9, 0, 0, 1.15, .9), "p0": (-17, -6, 300), "p1": (-27, -4, -270)}
    e = {"s4": (3, -5, -365), "s0": (5, -1, -372), "s1": (2, -3, 366), "s2": (-6, 1, -370), "s3": (4, 0, 352),
         "s5": (-1, 2, -354), "flower": (-4, -10, -345), "core": (0, 1, 0, .9, 1.1)}
    f = {"s4": (0, 3, 3, 1.08, .9), "s0": (-1, 2, -4), "s1": (1, 2, 4), "s2": (-2, 0, 0, 1.06, .94),
         "s3": (2, 0, 0, 1.06, .94), "s5": (0, 1, 0, 1.12, .88), "flower": (0, 4, 8)}
    return [body(a) + [dust(-12, 12, .5, -1)],
            [smear(-8, -8, 10, -10, 8)] + body(b) + [dust(-18, 13, 1.0, -1)],
            [smear(-24, -10, 15, -9, 10), smear(-28, 2, 6, 0, 5)] + body(c) + [dust(-30, 13, .8, -1), chip(-36, -18, 120)],
            [smear(-14, -8, 9, -9, 6)] + body(d) + [thread((-18, -10), (9, -9), 6), thread((-19, -6), (9, -9), -4)],
            body(e) + [dust(10, 13, .7)],
            body(f) + [dust(-9, 13, .5, -1), dust(11, 13, .5)]]


def demolition():
    """Every stone climbs into one hammer and drives it into the ground ahead."""
    low = {"s4": (0, 9, 0, 1.1, .85), "s0": (-2, 6, -18), "s1": (2, 6, 18), "s2": (-5, 1, 10, 1.1, .9),
           "s3": (5, 1, -10, 1.1, .9), "s5": (0, 2, 0, 1.25, .75), "core": (0, 5, 0, 1.15, .85), "flower": (0, 10, -12)}
    high = {"s4": (-6, -11, -40, 1.15, 1.1), "s0": (1, -18, -65), "s1": (-18, -16, -20), "s2": (4, -11, 30),
            "s3": (-24, -26, -50), "s5": (-1, 0, -4, 1.1, .95), "core": (-4, -3, 0, 1.45, 1.45), "flower": (8, -2, 20),
            "p0": (10, -18, 80), "p1": (-34, -12, -80), "p2": (-35, -30, 30)}
    swing = {"s4": (20, -9, 70, 1.3, 1.2), "s0": (27, -8, 85), "s1": (8, -12, 55), "s2": (33, -17, 100),
             "s3": (6, -15, 40), "s5": (6, 0, 14), "core": (6, -1, 0, 1.2, 1.1), "flower": (6, 5, 60),
             "p0": (6, -16, 190), "p1": (-12, -14, 90), "p2": (-6, -30, 200)}
    slam = {"s4": (30, 30, 92, 1.45, .95), "s0": (42, 23, 130, 1.1, .9), "s1": (13, 27, 60), "s2": (43, 11, 170),
            "s3": (17, 10, 120), "s5": (5, 3, 8, 1.2, .8), "core": (8, 6, 0, 1.25, .8), "flower": (10, 20, 110),
            "p0": (52, 6, 260), "p1": (26, -12, 190), "p2": (-30, -14, 310)}
    rest = {"s4": (22, 26, 100), "s0": (30, 18, 140), "s1": (10, 17, 40), "s2": (32, 10, 190),
            "s3": (12, 6, 96), "s5": (3, 3, 4, 1.1, .9), "core": (3, 4, 0, .95, 1.0), "flower": (8, 17, 120),
            "p0": (44, 11, 300), "p1": (20, 2, 220), "p2": (-34, 1, 360)}
    back = {"s4": (6, 4, 14), "s0": (8, -2, 30), "s1": (3, 2, 12), "s2": (10, 2, 40), "s3": (3, 2, 18),
            "core": (1, 1), "flower": (2, 2, 20), "p0": (15, -6, 340), "p1": (4, -8, 340), "p2": (-10, -5, 380)}
    return [body(low) + [thread((-10, -10), (0, -4), 3), thread((10, -10), (0, -4), -3), dust(-16, 13, .45, -1)],
            body(high) + [flare(-4, -12, 1.0), thread((-10, -35), (-4, -12), -4), thread((-20, -30), (-4, -12), 5), thread((2, -36), (-4, -12), 2)],
            [smear(-14, -38, 26, -8, 14), smear(-22, -24, 14, -2, 7)] + body(swing),
            [smear(12, -26, 32, 8, 12)] + body(slam) + [flare(30, 8, 1.3), crack(20, 15, 32), crack(30, 14, -30, 4), dust(48, 13, 1.5), dust(10, 14, 1.2, -1), chip(50, -10, 30, 1.3), chip(16, -20, 140)],
            body(rest) + [crack(22, 15, 28), dust(46, 9, 1.0), dust(8, 13, .8, -1), chip(52, -2, 90)],
            body(back) + [thread((24, 6), (1, -8), 5), thread((14, -4), (1, -8), -3), crack(26, 15, 18)]]


RING = ["s4", "s1", "s3", "s5", "s2", "s0"]


def circle(turn, rx, ry, lift=0, spin=0, core=1.0):
    """Stones at hand-set stations of a tilted ring around the core."""
    stations = [(-1.57, 1.0), (-.46, 1.08), (.52, .96), (1.6, 1.0), (2.66, 1.05), (3.62, .94)]
    pose = {}
    for name, (angle, k) in zip(RING, stations):
        at = angle + turn
        x, y = cos(at) * rx * k, -9 + sin(at) * ry * k - lift
        size = 1.0 + sin(at) * .14
        pose[name] = (x - HOME[name][0], y - HOME[name][1], spin + at * 40, size, size)
    pose["core"] = (0, -lift * .4, 0, core, core)
    pose["flower"] = (0, -lift, spin * .1)
    for i, name in enumerate(("p0", "p1", "p2")):
        at = -turn * 1.4 + i * 2.2
        x, y = cos(at) * (rx + 8), -9 + sin(at) * (ry + 5) - lift
        pose[name] = (x - HOME[name][0], y - HOME[name][1], -spin)
    return pose


def orbit():
    """Stones peel off one after another and wheel around the body."""
    opening = circle(-.5, 16, 10, 0, 20, 1.15)
    frames = [body({"s4": (0, 4), "s0": (2, 3, 12), "s1": (-2, 3, -12), "core": (0, 1, 0, 1.2, 1.2), "s5": (0, 1, 0, 1.1, .9)}) + [flare(0, -8, .5)],
              body(opening) + [flare(0, -10, .7)]]
    for turn, rx, ry, fat in [(.6, 27, 14, 7), (1.9, 36, 18, 9), (3.3, 31, 16, 6)]:
        trail = [smear(cos(turn + a - 1.1) * rx, -9 + sin(turn + a - 1.1) * ry, cos(turn + a) * rx, -9 + sin(turn + a) * ry, fat)
                 for a in (-1.57, 1.6)]
        frames.append(trail + body(circle(turn, rx, ry, 1, turn * 60, 1.1)) + [thread((0, -9), (cos(turn) * rx * .7, -9 + sin(turn) * ry * .7), 4)])
    frames.append(body(circle(4.4, 13, 8, 0, 360, 1.0)) + [dust(0, 13, .5)])
    return frames


def tremor():
    """A two-fisted stamp that sends a crack along the ground."""
    up = {"s2": (-1, -20, -35, 1.15, 1.1), "s3": (3, -22, 35, 1.15, 1.1), "s0": (-3, -9, -20), "s1": (3, -10, 20),
          "s4": (0, -10), "s5": (0, -3, 0, .94, 1.08), "core": (0, -6, 0, 1.2, 1.2), "flower": (0, -9, 10),
          "p0": (2, -12, 60), "p1": (-2, -13, -60), "p2": (0, -24, 100)}
    drop = {"s2": (8, -5, -5), "s3": (16, -6, 8), "s0": (5, -2, 8), "s1": (8, -3, 22), "s4": (6, 0, 14),
            "s5": (2, 1), "core": (3, 0, 0, 1.1, .95), "flower": (8, 2, 30)}
    hit = {"s2": (14, 10, 40, 1.2, .8), "s3": (18, 9, -35, 1.2, .8), "s0": (4, 9, -24), "s1": (11, 10, 35),
           "s4": (8, 13, 24, 1.1, .85), "s5": (1, 3, 0, 1.3, .72), "core": (4, 7, 0, 1.25, .8), "flower": (11, 15, 50),
           "p0": (-10, -6, 200), "p1": (14, -10, -220), "p2": (20, -14, 340)}
    ride = {"s2": (12, 9, 28, 1.08, .92), "s3": (15, 8, -24, 1.08, .92), "s0": (3, 7, -16), "s1": (8, 8, 24),
            "s4": (5, 10, 16), "s5": (0, 2, 0, 1.15, .85), "core": (2, 5), "flower": (7, 12, 36),
            "p0": (-6, 8, 260), "p1": (22, 6, -300)}
    lift = {"s2": (3, 1, 8), "s3": (5, 0, -8), "s0": (0, 3, -6), "s1": (2, 3, 8), "s4": (1, 3, 6), "core": (0, 2), "flower": (2, 4, 14)}
    return [body({"s4": (0, 5), "s0": (0, 4, -8), "s1": (0, 4, 8), "s5": (0, 1, 0, 1.15, .85), "core": (0, 3), "flower": (0, 6)}) + [thread((-12, 1), (12, 1), 5)],
            body(up) + [flare(0, -15, .8), thread((-13, -24), (0, -15), 4), thread((15, -25), (0, -15), -4)],
            [smear(-4, -28, 24, -6, 10)] + body(drop),
            body(hit) + [flare(24, 14, .9), crack(16, 15, 34), crack(18, 16, 24, 8), crack(-6, 16, -20), dust(36, 12, 1.3), dust(-18, 13, .9, -1), chip(36, -8, 60), chip(46, 0, 150, .8)],
            body(ride) + [crack(16, 15, 42), crack(52, 14, 12, -6), dust(54, 12, .9), dust(34, 13, .6, -1), chip(58, -2, 200, .8)],
            body(lift) + [crack(26, 15, 26), dust(48, 13, .45)]]


def borrowed():
    """A power that is not masonry: the core is offered forward through a parted stack."""
    part_ = lambda k, fwd: {"s4": (-2 * k, -10 * k, -18 * k), "s0": (-11 * k, -7 * k, -40 * k), "s1": (4 * k, -13 * k, 30 * k),
                            "s2": (-12 * k, 2 * k, -25 * k), "s3": (6 * k, 7 * k, 25 * k), "s5": (-3 * k, 2 * k, -6 * k),
                            "flower": (-3 * k, -12 * k, -20 * k), "core": (fwd, -3 * k, 0, 1 + .35 * k, 1 + .35 * k),
                            "p0": (-6 * k, -8 * k, 90 * k), "p1": (5 * k, -7 * k, -90 * k), "p2": (6 * k, 4 * k, 120 * k)}
    return [body(part_(.25, -3)) + [flare(-3, -9, .45)],
            body(part_(.6, -6)) + [flare(-6, -11, .9), thread((-20, -24), (-6, -11), 4), thread((14, -30), (-6, -11), -3)],
            body(part_(1.0, 9)) + [flare(10, -12, 1.2), thread((-14, -12), (10, -12), -5)],
            body(part_(.95, 15)) + [flare(20, -12, 1.5), thread((-14, -4), (16, -12), 6), chip(30, -26, 40), chip(32, 2, 220, .8)],
            body(part_(.55, 7)) + [flare(7, -10, .7)],
            body(part_(.14, 1)) + [thread((-8, -14), (1, -9), 3)]]


def cathedral():
    """The old building answers: blocks gather overhead and fall in ranks."""
    brace = {"s4": (0, 7, 0, 1.1, .9), "s0": (-4, 3, -16), "s1": (4, 3, 16), "s2": (-7, 2, 8, 1.15, .9),
             "s3": (7, 2, -8, 1.15, .9), "s5": (0, 1, 0, 1.3, .8), "core": (0, 3, 0, 1.25, 1.1), "flower": (0, 8)}
    raise_ = {"s4": (0, -17, 0, 1.1, 1.1), "s0": (-13, -14, -45), "s1": (13, -13, 45), "s2": (-17, -8, -70, 1.1, 1.1),
              "s3": (17, -9, 70, 1.1, 1.1), "s5": (0, -1, 0, .95, 1.06), "core": (0, -8, 0, 1.55, 1.55), "flower": (0, -16, -10),
              "p0": (6, -20, 100), "p1": (-6, -18, -100), "p2": (-6, -30, 220)}
    wide = {k: (v[0] * 1.3, v[1] - 2, v[2] * 1.4) + v[3:] for k, v in raise_.items() if k not in ("core", "s5")}
    wide.update({"core": (0, -9, 0, 1.75, 1.75), "s5": (0, -1)})
    slam = {"s4": (0, 14, 0, 1.3, .75), "s0": (-24, 14, -88), "s1": (24, 13, 92), "s2": (-31, 4, -175),
            "s3": (31, 3, 180), "s5": (0, 4, 0, 1.4, .68), "core": (0, 6, 0, 1.5, .85), "flower": (-4, 17, -40),
            "p0": (-16, 6, -260), "p1": (18, 9, 240), "p2": (30, -14, 400)}
    hold = {"s4": (0, 9, 0, 1.12, .9), "s0": (-20, 17, -112), "s1": (20, 16, 116), "s2": (-27, 7, -200),
            "s3": (27, 6, 205), "s5": (0, 2, 0, 1.15, .85), "core": (0, 3, 0, 1.15, 1.0), "flower": (-5, 12, -55),
            "p0": (-20, 18, -300), "p1": (16, 20, 290)}
    rise = {"s4": (0, 1, 0), "s0": (-6, 2, -30), "s1": (6, 2, 34), "s2": (-8, 0, -60), "s3": (8, 0, 62), "core": (0, -1), "flower": (-1, 1, -12)}
    return [body(brace) + [flare(0, -8, .8), crack(-10, 16, -18), crack(10, 16, 18), dust(-18, 13, .5, -1), dust(18, 13, .5)],
            body(raise_) + [flare(0, -17, 1.2)] + [thread((x, y), (0, -17), 4) for x, y in [(-20, -26), (20, -27), (0, -40)]],
            [shadow_rock(-31, -35, -24, .75), shadow_rock(29, -38, 31, .9)] + body(wide) + [flare(0, -18, 1.5), shadow_rock(4, -44, 8, .6)],
            [smear(-36, -38, -34, 6, 9), smear(34, -40, 36, 8, 9)] + body(slam)
            + [shadow_rock(-37, 5, -62, 1.0), shadow_rock(38, 7, 58, 1.15), flare(0, -3, 1.4), crack(8, 16, 36), crack(-8, 16, -36), dust(-38, 13, 1.6, -1), dust(39, 13, 1.7), chip(-30, -18, 300, 1.3), chip(26, -22, 60)],
            body(hold) + [shadow_rock(-38, 9, -70, .8), shadow_rock(39, 11, 66, .9), dust(-41, 8, 1.2, -1), dust(42, 9, 1.3), crack(8, 16, 28), crack(-8, 16, -28)],
            body(rise) + [dust(-30, 13, .7, -1), dust(31, 13, .7), thread((-20, -2), (0, -10), 5), thread((20, -3), (0, -10), 5)]]


def hurt():
    """Knocked loose: the top stones snap back and the core shows through."""
    hit = {"s4": (-12, -5, -34), "s0": (-7, -2, -26), "s1": (-2, -7, 40), "s2": (-4, 1, -10), "s3": (6, 2, 22),
           "s5": (1, 0, 5), "core": (-2, -1, 0, .78, .78), "flower": (-18, -3, -52), "p0": (-10, -9, -80), "p1": (-19, 2, 110), "p2": (6, -6, 60)}
    far = {"s4": (-18, -3, -52), "s0": (-12, 1, -40), "s1": (1, -10, 66), "s2": (-8, 2, -18), "s3": (10, 3, 34),
           "s5": (1, 1, 7), "core": (-3, 0, 0, .7, .7), "flower": (-26, 6, -90), "p0": (-17, -5, -150), "p1": (-27, 11, 200), "p2": (10, -2, 110)}
    sag = {"s4": (-11, 6, -26), "s0": (-8, 7, -22), "s1": (3, 1, 30), "s2": (-5, 4, -8, 1.08, .92), "s3": (6, 5, 16, 1.08, .92),
           "s5": (0, 2, 2, 1.15, .86), "core": (-2, 2, 0, .9, .9), "flower": (-16, 18, -110), "p0": (-12, 9, -200), "p1": (-18, 24, 260), "p2": (8, 2, 150)}
    catch = {"s4": (-4, 2, -8), "s0": (-3, 3, -8), "s1": (1, 0, 9), "s2": (-2, 1), "s3": (2, 1, 4), "core": (0, 1, 0, 1.12, 1.12),
             "flower": (-6, 7, -40), "p0": (-5, 2, -240), "p1": (-7, 9, 300)}
    return [body(hit) + [flare(6, -14, .9), crack(-2, -14, 16, -4), chip(10, -26, 60), chip(16, -6, 190, .8)],
            body(far) + [chip(19, -30, 130), chip(24, 0, 260, .8), thread((-12, -12), (-3, -9), 4)],
            body(sag) + [thread((-10, -18), (-2, -7), 5), dust(-18, 13, .6, -1), chip(24, 12, 330, .8)],
            body(catch) + [thread((-9, -20), (0, -8), -3), thread((12, -18), (0, -8), 3), flare(0, -8, .4)]]


def recover():
    """The loose stones are reeled back into place."""
    spread = {"s4": (-6, 7, -18), "s0": (-7, 6, -26), "s1": (7, 5, 22), "s2": (-7, 3, -12), "s3": (7, 3, 12),
              "s5": (0, 2, 0, 1.12, .88), "core": (0, 2, 0, .85, .85), "flower": (-9, 15, -60), "p0": (-4, 14, -40), "p1": (4, 20, 80), "p2": (3, 2, 40)}
    pull = {"s4": (-3, 0, -8), "s0": (-3, 0, -10), "s1": (3, -1, 9), "s2": (-3, 0, -5), "s3": (3, 0, 5),
            "core": (0, -1, 0, 1.3, 1.3), "flower": (-4, 4, -24), "p0": (-2, 4, -10), "p1": (2, 6, 20)}
    snap = {"s4": (0, 2, 0, 1.12, .9), "s0": (1, 0, 3), "s1": (-1, 0, -3), "s2": (1, -1, 0, .95, 1.05), "s3": (-1, -1, 0, .95, 1.05),
            "s5": (0, -1), "core": (0, 0, 0, 1.05, 1.05), "flower": (0, -3, 12)}
    done = {"s4": (0, -1), "s0": (0, -.5), "s1": (0, -.5), "flower": (0, 0, -3)}
    return [body(spread) + [thread((-14, -12), (0, -7), 6), thread((14, -12), (0, -7), 6)],
            body(pull) + [flare(0, -10, .7), thread((-12, -16), (0, -10), 2), thread((13, -17), (0, -10), 2), thread((0, 4), (0, -10), 1)],
            body(snap) + [chip(-22, 8, 40, .7), chip(21, -24, 210, .7), dust(0, 13, .6)],
            body(done)]


def rows():
    out = [dodge(), fists("s3", 36, 14), fists("s2", 38, 19), fists("s4", 40, 17), demolition(), orbit(), tremor(), borrowed(), cathedral()]
    for short in (hurt(), recover()):
        out.append(short + [short[-1]] * (6 - len(short)))
    return out


if __name__ == "__main__":
    kit.brick_pieces()
    frames = [frame for row in rows() for frame in row]
    # Ease anything that would cross into its neighbour back inside the cell.
    eased = [[group(f, "translate(96 102) scale(.93) translate(-96 -102)")] for f in frames]
    kit.sheet("act_brick", eased, *CELL, cols=6)
    print("Brick action frames written")
