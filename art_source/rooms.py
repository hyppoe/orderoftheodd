"""The five interiors: walls, floorboards, windows, shelves and a woven rug.

Furniture sits where it always has, so residents and interactions are unmoved.
    python art_source/rooms.py
"""
from math import cos, pi, sin
from pathlib import Path
from random import Random
import sys

sys.path.insert(0, str(Path(__file__).parent))
from world import (Art, spline, plank, leaf, INK, WOOD, WOOD_DARK, WOOD_LIT, BARK, BARK_DARK, RED, RED_DARK,  # noqa: E402
                   HONEY, HONEY_DARK, CREAM, CREAM_DARK, TEAL, TEAL_DARK, TEAL_LIT, GLOW, LEAF, LEAF_DARK)

W = 1.6
RUGS = {"library": ("#8a4a42", "#6d3734"), "shop": ("#7d5563", "#63404f"), "inn": ("#8e5140", "#70392f"),
        "workshop": ("#6f6a47", "#555235"), "kettle": ("#5f7b6d", "#476056")}


def blob(a, pts, colour, shade=None, weight=None, lift=(-.04, -.08), step=2.5):
    a.shape(spline(pts, step=step), colour, shade, lift, weight=weight)


def shell(a, r):
    """Wall panels, beams and the floor."""
    blob(a, [(34, 118, 1), (62, 17, 1), (190, 22), (330, 26), (520, 10, 1), (576, 17, 1), (606, 122, 1), (592, 336, 1), (470, 331), (356, 327), (200, 334), (52, 339, 1)], "#5e3b31", weight=2.2)
    x = 56.0
    while x < 582:
        width = r.uniform(27, 40)
        colour = r.choice(("#925c3d", "#885339", "#9a6342"))
        top = 28 + r.uniform(-2, 3)
        a.fill(spline([(x, top, 1), (x + width * .5, top + r.uniform(-1.5, 1.5)), (x + width - 1.5, top + r.uniform(-1, 2), 1),
                       (x + width - r.uniform(1, 3), 92), (x + width - 1, 158, 1), (x + 1.5, 158, 1), (x + r.uniform(0, 2), 88)]), colour)
        a.stroke([(x + width - .5, top + 4), (x + width - 2, 70 + r.uniform(-12, 12)), (x + width - .5, 122)], "#5f3b30", 1.5, .2, .2)
        if r.random() < .5:
            at = (x + width * r.uniform(.3, .6), r.uniform(46, 100))
            a.stroke([at, (at[0] + r.uniform(-1.5, 1.5), at[1] + r.uniform(9, 22))], "#754431", 1.3, .2, .2)
        x += width
    plank(a, 55, 26, 578, 18, 14, "#744235", "#573028")
    plank(a, 48, 129, 590, 126, 17, "#744235", "#573028")
    y = 137.0
    row = 0
    while y < 330:
        height = r.uniform(17, 26) + row * .4
        left, right = 52 - (y - 137) * .06, 588 + (y - 137) * .03
        x = left
        while x < right - 4:
            width = min(r.uniform(78, 190), right - x)
            if right - (x + width) < 34:
                width = right - x
            colour = r.choice(("#a76f47", "#9c6441", "#955d3e", "#aa7449"))
            lean = r.uniform(-1.6, 1.6)
            a.shape(spline([(x + 1, y + 1.5, 1), (x + width * .34, y + lean * .4), (x + width * .7, y + 1 - lean * .5), (x + width - 1, y + lean + 1, 1),
                            (x + width - .6, y + height * .55), (x + width - 1.6, y + height - .4 + lean, 1), (x + width * .52, y + height - 1.4),
                            (x + 2, y + height - .6, 1), (x + 1.4, y + height * .4)]), colour, weight=.75, ink="#5b372c")
            a.stroke([(x + 8, y + 3.4), (x + width * r.uniform(.3, .6), y + 2.6 + lean * .3)], "#bd8a5c", 1.2, .2, .2)
            if r.random() < .55:
                gx, gy = x + width * r.uniform(.15, .7), y + height * r.uniform(.45, .72)
                a.stroke([(gx, gy), (gx + 9, gy - 1.6), (gx + r.uniform(16, 30), gy + .4)], "#7d4a35", 1.3, .2, .2)
            x += width
        y += height
        row += 1


def window(a, kind):
    """One window per room, each with its own frame."""
    cx, cy = 318, 77
    outline = {
        "library": [(284, 118, 1), (282, 68), (291, 44), (317, 33), (344, 43), (355, 67), (354, 117, 1), (318, 121)],
        "shop": [(276, 63), (286, 44), (320, 37), (354, 45), (363, 68), (357, 101), (330, 115), (296, 113), (278, 95)],
        "inn": [(281, 50, 1), (318, 43), (356, 48, 1), (359, 85), (355, 115, 1), (317, 118), (280, 114, 1), (277, 82)],
        "kettle": [(280, 78), (288, 51), (316, 38), (347, 49), (357, 77), (346, 106), (318, 118), (290, 106)],
        "workshop": [(284, 58, 1), (303, 41, 1), (336, 40, 1), (356, 57, 1), (353, 103, 1), (334, 118, 1), (302, 117, 1), (283, 100, 1)],
    }[kind]
    outer = spline(outline)
    a.shape(outer, "#8a5139", "#663a2e", (-.07, -.08), weight=2.1)
    glass = [(cx + (x - cx) * .77, cy + 1 + (y - cy) * .77) for x, y in outer]
    a.shape(glass, GLOW, "#eeb45c", (-.16, -.18), weight=1.2)
    a.fill(spline([(299, 57), (309, 52), (303, 67), (296, 76), (295, 66)]), "#fff3bd")
    a.stroke([(316, cy - 31), (319.5, cy - 4), (317, cy + 33)], "#7a4634", 4.2, .9, .9)
    a.stroke([(cx - 31, cy + 1), (cx - 6, cy + 5), (cx + 31, cy + 1)], "#7a4634", 3.8, .9, .9)
    plank(a, 275, 118, 362, 116, 9, "#a5683f", "#76462f")
    if kind in ("inn", "shop"):
        for x, s in ((277, 1), (359, -1)):
            blob(a, [(x - 11 * s, 40, 1), (x + 9 * s, 45), (x + 6 * s, 72), (x - s, 88), (x + 9 * s, 109, 1), (x - 4 * s, 112), (x - 12 * s, 96), (x - 10 * s, 66)], RED, RED_DARK, weight=1.3)
            a.stroke([(x - 8 * s, 87), (x - s, 89.5), (x + 5 * s, 86)], HONEY, 2.6, .8, .8)
    if kind == "kettle":
        for x, y, turn in ((282, 46, 2.6), (287, 40, 3.6), (352, 101, .4), (356, 93, -.5)):
            leaf(a, x, y, 14, turn, LEAF, True)


def lamp(a, x, drop):
    a.stroke([(x, 30), (x + 2, drop * .6 + 12), (x - 1, drop)], INK, 2.0, .9, .9)
    blob(a, [(x - 9, drop + 3, 1), (x - 3, drop - 3), (x + 4, drop - 2.6), (x + 9, drop + 3, 1), (x, drop + 5)], "#6b4038", weight=1.1)
    blob(a, [(x - 7, drop + 5), (x, drop + 3.6), (x + 7.6, drop + 5.6), (x + 11, drop + 19), (x + 4, drop + 26), (x - 5, drop + 25), (x - 10.6, drop + 18)], "#ffc46a", "#e2933f", weight=1.3, step=1.5)
    a.fill(spline([(x - 6, drop + 10), (x - 3, drop + 8), (x - 4.4, drop + 17), (x - 7, drop + 17)], step=1), "#ffe6a8")


def shelf(a, x, y, width, rows, r, tilt):
    """A bookcase of spines, jars and small finds."""
    height = rows * 36
    blob(a, [(x - 4, y - height - 4, 1), (x + width * .5, y - height + tilt), (x + width + 5, y - height - 6, 1), (x + width - 1, y - height * .5), (x + width + 1, y + 3, 1), (x + 3, y + 4, 1), (x + 1, y - height * .46)], "#4a2d2c", weight=1.9)
    for row in range(rows):
        base = y - 36 * row - 7
        at = x + 6.0
        while at < x + width - 8:
            kind = r.random()
            if kind < .13:
                bw, bh = r.uniform(11, 15), r.uniform(13, 18)
                blob(a, [(at + 2, base - bh), (at + bw - 2, base - bh + .6), (at + bw, base - bh * .5), (at + bw - 1.6, base, 1), (at + 1.4, base, 1), (at, base - bh * .55)], r.choice((TEAL_LIT, "#c78a62", CREAM)), weight=.9, step=1.5)
                a.stroke([(at + 1.6, base - bh - 1.4), (at + bw - 1.6, base - bh - .8)], "#8a5a3c", 3, .9, .9)
            elif kind < .2:
                at += r.uniform(6, 11)
                continue
            else:
                bw, bh = r.uniform(6, 11.5), r.uniform(17, 27)
                slant = r.choice((0, 0, 0, 0, 3.6, -2.4))
                colour = r.choice(("#b4593d", "#a08b4d", "#5f7d74", "#885060", "#c28746", "#6c5a7d"))
                blob(a, [(at + slant, base - bh, 1), (at + bw * .5 + slant, base - bh - 1.3), (at + bw + slant, base - bh + .5, 1), (at + bw + .3, base, 1), (at, base + .4, 1)], colour, weight=.9, step=1.5)
                if r.random() < .6:
                    a.stroke([(at + 1.6 + slant * .8, base - bh + 5), (at + bw - 1.4 + slant * .8, base - bh + 5.6)], CREAM, 1.5, .7, .7)
                if r.random() < .3:
                    a.stroke([(at + 1.6, base - 5), (at + bw - 1.4, base - 5.4)], CREAM_DARK, 1.2, .7, .7)
            at += bw + 1.6
        plank(a, x - 6, base + 3 + tilt * .2, x + width + 6, base + 3 - tilt * .2, 8, "#9c6440", "#6e432f")
    plank(a, x - 9, y - height - 7 + tilt * .4, x + width + 9, y - height - 7 - tilt * .4, 10, "#c48a52", "#94613a")


def rug(a, kind, r):
    colour, dark = RUGS[kind]
    edge = []
    for i in range(14):
        t = i * 2 * pi / 14
        k = 1 + r.uniform(-.035, .035)
        edge.append((323 + cos(t) * 149 * k, 232 + sin(t) * 51 * k))
    outer = spline(edge)
    # Fringe at both ends, a few threads out of line.
    for side in (-1, 1):
        for i in range(9):
            y = 208 + i * 6
            x = 323 + side * (145 - abs(i - 4) * 2.4)
            a.stroke([(x, y), (x + side * 8, y + r.uniform(-1, 2)), (x + side * r.uniform(12, 17), y + r.uniform(-2, 3))], CREAM_DARK, 2.2, .7, .2)
    a.shape(outer, colour, dark, (-.02, -.07), weight=1.8)

    def ring(f, tint, width):
        pts = [(323 + (x - 323) * f, 232 + (y - 232) * f) for x, y in edge]
        a.stroke(pts + [pts[0]], tint, width, .8, .8)

    ring(.9, "#e3b474", 3.2)
    ring(.8, "#4f3438", 1.8)
    for i in range(11):
        t = i * 2 * pi / 11 + .2
        x, y = 323 + cos(t) * 101, 232 + sin(t) * 33
        a.fill(spline([(x - 6, y, 1), (x, y - 3.6, 1), (x + 6, y + .4, 1), (x + .4, y + 3.8, 1)], step=1), "#d9a866")
    for i in range(6):
        leaf(a, 323, 232, 30 if i % 2 else 24, i * pi / 3 + .3, "#c4906a" if i % 2 else CREAM_DARK)
    a.fill(spline([(315, 232), (322, 227), (332, 231.5), (323, 237)], step=1), dark)


def crate(a, x, y, w, h):
    blob(a, [(x, y + 3, 1), (x + w * .5, y), (x + w, y + 2, 1), (x + w - 1.6, y + h, 1), (x + w * .5, y + h + 2), (x + 2, y + h - 1, 1)], "#b07a46", "#855434", weight=1.5)
    plank(a, x + 3, y + h * .34, x + w - 3, y + h * .28, 6, "#c48a52", "#94613a", False)
    a.stroke([(x + 6, y + h - 5), (x + w * .5, y + h * .55), (x + w - 6, y + h * .42)], "#6e432f", 3.4, .8, .8)


def sack(a, x, y, s):
    blob(a, [(x - 17 * s, y, 1), (x - 19 * s, y - 17 * s), (x - 9 * s, y - 29 * s), (x - 5 * s, y - 33 * s), (x - 11 * s, y - 40 * s, 1), (x + 1 * s, y - 36 * s), (x + 10 * s, y - 41 * s, 1),
             (x + 6 * s, y - 32 * s), (x + 16 * s, y - 24 * s), (x + 19 * s, y - 9 * s), (x + 14 * s, y + 1, 1), (x, y + 3)], "#c3a074", "#9a7853", weight=1.4, step=1.5)
    a.stroke([(x - 7 * s, y - 32 * s), (x + s, y - 30 * s), (x + 7 * s, y - 33 * s)], "#7a4634", 3, .8, .8)


def room(kind, seed):
    r = Random(seed)
    a = Art(640, 360, W, 2)
    a.parts.append('<rect width="640" height="360" fill="#30232b"/>')
    shell(a, r)
    window(a, kind)
    lamp(a, 223, 68)
    lamp(a, 395, 66 if kind != "workshop" else 74)
    rug(a, kind, r)
    if kind == "library":
        shelf(a, 79, 143, 116, 3, r, -2)
        shelf(a, 451, 140, 110, 3, r, 2)
        for x in (86, 471):
            for i, colour in enumerate(("#a74538", "#829070", "#d9a04c", "#946348")):
                y = 303 - i * 11
                w = 52 - i * 3
                lean = r.uniform(-5, 5)
                blob(a, [(x + lean, y - 9, 1), (x + lean + w * .5, y - 10.4), (x + lean + w, y - 8.6, 1), (x + lean + w + 1, y, 1), (x + lean + w * .4, y + 1.2), (x + lean - 1, y - .4, 1)], colour, weight=1.2, step=1.5)
                a.stroke([(x + lean + 5, y - 4.4), (x + lean + w - 4, y - 4)], CREAM, 3.4, .8, .8)
    else:
        shelf(a, 78, 140, 110, 2, r, -2)
        if kind in ("shop", "workshop"):
            shelf(a, 454, 138, 106, 2, r, 2)
        else:
            for x, tint in ((451, "#d4a464"), (511, "#b9805a")):
                blob(a, [(x, 52, 1), (x + 22, 48), (x + 43, 50, 1), (x + 42, 76), (x + 44, 104, 1), (x + 20, 106), (x + 1, 103, 1)], "#76462f", weight=1.6)
                blob(a, [(x + 6, 57, 1), (x + 37, 56, 1), (x + 37, 98, 1), (x + 7, 97, 1)], tint, weight=.9)
                blob(a, [(x + 11, 95, 1), (x + 16, 78), (x + 22, 72), (x + 27, 80), (x + 33, 95, 1)], TEAL_DARK if x < 500 else LEAF_DARK, weight=0)
    if kind == "shop":
        crate(a, 76, 268, 52, 40)
        crate(a, 90, 240, 38, 30)
        sack(a, 540, 306, 1.0)
        sack(a, 505, 316, .72)
    elif kind == "workshop":
        crate(a, 505, 272, 58, 40)
        sack(a, 92, 310, .9)
        for x, y, turn in ((120, 300, -.4), (137, 312, .7)):
            plank(a, x, y, x + 36 * cos(turn), y + 36 * sin(turn), 6, "#a5683f", "#76462f", False)
            blob(a, [(x + 36 * cos(turn) - 7, y + 36 * sin(turn) - 6, 1), (x + 36 * cos(turn) + 8, y + 36 * sin(turn) - 3, 1), (x + 36 * cos(turn) + 6, y + 36 * sin(turn) + 6, 1), (x + 36 * cos(turn) - 8, y + 36 * sin(turn) + 3, 1)], "#8b8a80", "#66686a", weight=1.2)
    elif kind in ("inn", "kettle"):
        for x, y, s in ((92, 308, 1.0), (548, 304, .9)):
            blob(a, [(x - 17 * s, y - 20 * s, 1), (x, y - 18 * s), (x + 17 * s, y - 21 * s, 1), (x + 13 * s, y, 1), (x, y + 3 * s), (x - 13 * s, y - 1, 1)], "#b5664a", "#8d4838", weight=1.4)
            for dx, turn in ((-9, -2.3), (-3, -1.9), (4, -1.3), (10, -.8), (0, -1.57)):
                leaf(a, x + dx * s * .5, y - 20 * s, 24 * s, turn, LEAF if dx % 2 else "#96a055", True)
    a.save(f"illustrated/room_{kind}")


def main():
    for i, kind in enumerate(("library", "shop", "inn", "kettle", "workshop")):
        room(kind, 70 + i)
    print("room art written")


if __name__ == "__main__":
    main()
