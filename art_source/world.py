"""The world's trees, plants, props and buildings, drawn contour by contour.

Every silhouette here is authored: points are placed by hand so that no two
sides of a thing match, then inked with a weighted brush (inkline.py) and shaded
on the side away from the light. Canvas sizes and footprints match the art they
replace, so placement and collision are unchanged.
    python art_source/world.py
"""
from math import atan2, cos, hypot, pi, sin
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from inkline import MARK, bez, d_of, num, outline, taper  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
INK = "#48303a"
BARK, BARK_DARK, BARK_LIT = "#7d5036", "#573426", "#a9703f"
WOOD, WOOD_DARK, WOOD_LIT = "#8f5c40", "#6a4030", "#b47d52"
STONE, STONE_DARK, STONE_LIT = "#8b8a80", "#66686a", "#aaa894"
CREAM, CREAM_DARK = "#f6e2ad", "#d9bd85"
RED, RED_DARK = "#ad4636", "#7f3131"
HONEY, HONEY_DARK = "#e0a244", "#b0722f"
TEAL, TEAL_DARK, TEAL_LIT = "#5f8f89", "#416a6a", "#8fbcac"
LEAF, LEAF_DARK, LEAF_LIT = "#6d7a3c", "#4d5a33", "#96a055"
GLOW = "#ffdd8a"


# ------------------------------------------------------------------ drawing
def spline(points, closed=True, step=2.5):
    """A smooth line through hand-placed points. (x, y, 1) marks a sharp corner."""
    n = len(points)
    out = [points[0][:2]]
    spans = n if closed else n - 1
    for i in range(spans):
        p1, p2 = points[i], points[(i + 1) % n]
        p0 = points[(i - 1) % n] if closed or i > 0 else p1
        p3 = points[(i + 2) % n] if closed or i + 2 < n else p2
        c1 = p1[:2] if len(p1) > 2 else (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = p2[:2] if len(p2) > 2 else (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        chain = [p1[:2], c1, c2, p2[:2]]
        reach = hypot(p2[0] - p1[0], p2[1] - p1[1])
        out += bez(chain, max(2, min(24, int(reach / step) + 2)))
    if closed:
        out.pop()
    return out


def scallop(anchors, step=2.5):
    """A leafy contour: each anchor (x, y, bulge) swells outward to the next one (clockwise)."""
    out = []
    n = len(anchors)
    for i, (x, y, b) in enumerate(anchors):
        nx, ny, _ = anchors[(i + 1) % n]
        dx, dy = nx - x, ny - y
        size = hypot(dx, dy) or 1.0
        ux, uy = dy / size, -dx / size
        chain = [(x, y), (x + dx * .14 + ux * b, y + dy * .14 + uy * b), (x + dx * .8 + ux * b * 1.16, y + dy * .8 + uy * b * 1.16), (nx, ny)]
        out += bez(chain, max(3, min(24, int(size / step) + 2)))
    return out


def crown(cx, cy, rx, ry, radii, puff):
    """A clump of foliage: hand-picked radius for each lobe, so no side repeats."""
    n = len(radii)
    anchors = []
    for i, r in enumerate(radii):
        a = -pi + i * 2 * pi / n + (.13 if i % 3 == 0 else -.07 if i % 3 == 1 else .02)
        anchors.append((cx + cos(a) * rx * r, cy + sin(a) * ry * r, puff * (.75 + .5 * ((i * 5) % 7) / 6)))
    return scallop(anchors)


class Art:
    def __init__(self, width, height, weight, scale=1):
        self.w, self.h, self.weight, self.scale = width, height, weight, scale
        self.parts, self.clips = [], 0

    def fill(self, pts, colour, opacity=1.0):
        extra = f' fill-opacity="{opacity}"' if opacity < 1 else ""
        self.parts.append(f'<path d="{d_of(pts)}" fill="{colour}"{extra}/>')

    def shape(self, pts, colour, shade=None, lift=(-.1, -.14), ink=INK, weight=None):
        """An inked form. With a shade colour, the lit face slides up and left inside it."""
        w = self.weight if weight is None else weight
        if w:
            self.parts.append(f'<path d="{d_of(outline(pts, w, len(self.parts) * 1.7))}" fill="{ink}" stroke="{ink}" stroke-width="{num(w*.42)}" stroke-linejoin="round"/>')
        if not shade:
            self.fill(pts, colour)
            return
        self.fill(pts, shade)
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        dx, dy = (max(xs) - min(xs)) * lift[0], (max(ys) - min(ys)) * lift[1]
        self.clips += 1
        name = f"c{self.clips}"
        self.parts.append(f'<clipPath id="{name}"><path d="{d_of(pts)}"/></clipPath>')
        self.parts.append(f'<path d="{d_of([(x+dx, y+dy) for x, y in pts])}" fill="{colour}" clip-path="url(#{name})"/>')

    def stroke(self, points, colour=INK, width=None, start=.25, end=.12, straight=False):
        pts = spline(points, False) if not straight else points
        self.parts.append(f'<path d="{taper(pts, width or self.weight, start, end)}" fill="{colour}"/>')

    def save(self, name):
        body = "".join(self.parts)
        w, h = self.w * self.scale, self.h * self.scale
        (ROOT / "assets" / f"{name}.svg").write_text(
            f'<svg {MARK} xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {self.w} {self.h}">{body}</svg>\n',
            encoding="utf-8", newline="\n")


# ------------------------------------------------------------------- pieces
def leaf(a, x, y, length, angle, colour, ink=False):
    c, s = cos(angle), sin(angle)
    def at(u, v):
        return (x + c * u * length - s * v * length, y + s * u * length + c * v * length)
    pts = spline([at(0, 0) + (1,), at(.34, -.3), at(.74, -.2), at(1.04, .04) + (1,), at(.66, .27), at(.24, .2)], step=1.5)
    if ink:
        a.shape(pts, colour, weight=a.weight * .6)
    else:
        a.fill(pts, colour)


def tick(a, x, y, size, colour, turn=0.0):
    """The little bent mark that reads as a leaf edge inside foliage."""
    c, s = cos(turn), sin(turn)
    pts = [(x + c * u - s * v, y + s * u + c * v) for u, v in ((-size, -size * .5), (-size * .1, size * .34), (size * 1.1, -size * .7))]
    a.stroke([pts[0], pts[1] + (1,), pts[2]], colour, a.weight * .8)


def tuft(a, x, y, size, colour=LEAF):
    pts = [(x - size, y, 1), (x - size * .9, y - size * .5), (x - size * 1.15, y - size * .95, 1), (x - size * .38, y - size * .46, 1),
           (x - size * .2, y - size * 1.5, 1), (x + size * .2, y - size * .6, 1), (x + size * 1.0, y - size * 1.2, 1),
           (x + size * .66, y - size * .4), (x + size * .9, y + size * .04, 1), (x, y + size * .16)]
    a.shape(spline(pts, step=1.5), colour, weight=a.weight * .55)


def pebble(a, x, y, rx, ry):
    pts = spline([(x - rx, y + ry * .2), (x - rx * .6, y - ry * .8), (x + rx * .15, y - ry), (x + rx * .9, y - ry * .35), (x + rx * .75, y + ry * .7), (x - rx * .4, y + ry * .85)], step=1.5)
    a.shape(pts, STONE_LIT, STONE, weight=a.weight * .55)


def plank(a, x1, y1, x2, y2, thick, colour=WOOD, dark=WOOD_DARK, grain=True):
    """A hewn board from (x1,y1) to (x2,y2): bowed edges and chipped ends."""
    dx, dy = x2 - x1, y2 - y1
    size = hypot(dx, dy) or 1.0
    ux, uy, nx, ny = dx / size, dy / size, -dy / size, dx / size
    def at(u, v):
        return (x1 + ux * u * size + nx * v * thick, y1 + uy * u * size + ny * v * thick)
    pts = [at(0, -.46) + (1,), at(.3, -.56), at(.68, -.45), at(1.0, -.52) + (1,), at(.975, -.06) + (1,), at(1.015, .46) + (1,),
           at(.62, .54), at(.33, .43), at(.01, .52) + (1,), at(.03, .02) + (1,)]
    a.shape(spline(pts), colour, dark, (-.02, -.2 if abs(dx) > abs(dy) else -.04))
    if grain and size > thick * 2:
        for u, v, run in ((.12, -.1, .24), (.55, .14, .3), (.4, -.22, .12)):
            a.stroke([at(u, v), at(u + run * .5, v + .06), at(u + run, v - .02)], dark, a.weight * .75)


def window(a, x, y, rx, ry, lean=0.0, arched=True):
    """A crooked hand-fitted window: uneven frame, warm panes, bent bars and a sill."""
    def p(u, v):
        return (x + u * rx + v * lean * ry, y + v * ry)
    frame = [p(-1.0, .9), p(-1.06, -.1), p(-.74, -.82), p(.04, -1.12 if arched else -.9), p(.8, -.76), p(1.0, -.02), p(.94, .94), p(.02, 1.04)]
    a.shape(spline(frame, step=1.5), WOOD, WOOD_DARK)
    glass = [p(-.68, .62), p(-.72, -.08), p(-.48, -.56), p(.02, -.76), p(.55, -.52), p(.68, .02), p(.64, .66), p(0, .7)]
    a.shape(spline(glass, step=1.5), "#ffeaa6", GLOW, (-.2, -.2), weight=a.weight * .45)
    a.stroke([p(-.04, -.76), p(.06, -.02), p(-.02, .7)], WOOD_DARK, a.weight * 1.3, .7, .7)
    a.stroke([p(-.72, .06), p(.02, -.04), p(.68, .1)], WOOD_DARK, a.weight * 1.3, .7, .7)
    a.stroke([p(-.46, -.24), p(-.26, -.5)], "#fffbe0", a.weight * 1.1)
    plank(a, p(-1.14, 1.06)[0], p(-1.14, 1.06)[1], p(1.1, 1.0)[0], p(1.1, 1.0)[1], ry * .26, WOOD_LIT, WOOD, False)


def door(a, x, y, width, height):
    def p(u, v):
        return (x + u * width, y - v * height)
    frame = [p(-.62, 0) + (1,), p(-.6, .55), p(-.42, .92), p(.04, 1.08), p(.46, .9), p(.58, .5), p(.6, 0) + (1,)]
    a.shape(spline(frame), WOOD_DARK, "#4e2d28")
    leaf_ = [p(-.46, 0) + (1,), p(-.45, .52), p(-.3, .8), p(.03, .92), p(.34, .78), p(.43, .46), p(.45, 0) + (1,)]
    a.shape(spline(leaf_), WOOD, "#714534", (-.16, -.05), weight=a.weight * .6)
    for u, lean in ((-.17, .02), (.13, -.025)):
        a.stroke([p(u, .04), p(u + lean, .44), p(u - lean * .4, .82)], "#5b362b", a.weight * .8)
    a.shape(spline([p(.2, .4), p(.27, .45), p(.33, .39), p(.27, .34)], step=1), HONEY, weight=a.weight * .5)
    a.shape(spline([p(-.7, 0), p(-.3, .07), p(.34, .06), p(.72, .01), p(.6, -.07), p(-.6, -.08)]), STONE_LIT, STONE)


# -------------------------------------------------------------------- trees
TREES = [
    # lit, mid, shade, highlight
    ("#8a8a46", "#6f7137", "#4f5232", "#a9a357"),
    ("#b4853f", "#976a35", "#6d4c31", "#cfa256"),
    ("#b9643c", "#9c4f35", "#723b32", "#d5824d"),
    ("#5b7050", "#465b45", "#34473c", "#74865a"),
]
CROWNS = [
    # back clumps then front clumps: cx, cy, rx, ry, radii, puff
    [(112, 262, 92, 78, [1.0, .9, 1.08, .86, .96, 1.1, .9, 1.0], 20), (348, 250, 96, 84, [.92, 1.06, .9, 1.1, .94, .88, 1.04, .98], 21),
     (226, 176, 150, 132, [.96, 1.08, .92, 1.04, .9, 1.1, .94, 1.0, .9, 1.06, .95], 26),
     (146, 318, 96, 72, [1.04, .9, .98, 1.1, .9, 1.0, .92, 1.06], 18), (310, 322, 88, 70, [.9, 1.04, 1.1, .92, 1.0, .88, 1.02, .96], 17)],
    [(140, 290, 86, 80, [.96, 1.08, .9, 1.0, .94, 1.04, .9, 1.02], 18), (362, 276, 84, 76, [1.06, .9, 1.02, .94, 1.1, .9, .96, 1.0], 18),
     (262, 156, 126, 138, [1.02, .9, 1.06, .96, .9, 1.04, 1.08, .92, 1.0, .94, 1.05], 26),
     (186, 250, 104, 84, [.94, 1.06, .9, 1.02, 1.08, .9, 1.0, .96], 20), (318, 316, 92, 72, [1.0, .92, 1.08, .9, 1.04, .96, .9, 1.06], 17)],
    [(112, 236, 90, 92, [1.08, .9, 1.0, .94, 1.06, .9, 1.02, .96], 20), (340, 214, 100, 96, [.9, 1.02, 1.08, .92, 1.0, .9, 1.1, .94], 22),
     (208, 172, 134, 112, [1.06, .92, 1.0, 1.1, .9, .96, 1.04, .9, 1.02, .94, 1.08], 24),
     (156, 304, 104, 78, [.9, 1.08, .94, 1.02, .9, 1.06, .96, 1.0], 18), (316, 300, 108, 84, [1.02, .9, 1.06, .96, 1.1, .92, .9, 1.04], 20)],
    [(128, 300, 90, 68, [1.0, .92, 1.08, .9, 1.04, .96, .9, 1.06], 17), (312, 282, 92, 74, [.94, 1.08, .9, 1.02, .9, 1.06, .98, 1.0], 18),
     (222, 108, 92, 82, [1.04, .9, 1.08, .94, 1.0, .9, 1.06, .96], 21),
     (208, 204, 140, 100, [.92, 1.06, .96, 1.1, .9, 1.0, .94, 1.08, .9, 1.02, .96], 22), (254, 330, 104, 62, [1.02, .94, .9, 1.08, .96, 1.04, .9, 1.0], 16)],
]


def oak(i):
    a = Art(480, 552, 4.6)
    lit, mid, dark, high = TREES[i]
    lean = [-6, 8, -10, 4][i]
    trunk = [(150, 540, 1), (184, 522), (200, 488), (202, 430), (190 + lean, 372), (160 + lean, 322), (148 + lean, 292, 1), (178 + lean, 298),
             (210 + lean, 338), (222 + lean, 300), (214 + lean, 246, 1), (244 + lean, 262), (250 + lean, 334), (282 + lean, 300), (330 + lean, 270, 1),
             (326 + lean, 296), (282 + lean, 352), (264, 414), (262, 476), (276, 512), (316, 536, 1), (270, 534), (252, 522), (238, 542, 1), (214, 526), (190, 534)]
    a.shape(spline(trunk), BARK, BARK_DARK, (-.12, -.03))
    a.stroke([(214, 500), (218, 462), (212, 420), (206, 388)], BARK_LIT, 14)
    a.stroke([(244, 506), (236, 470), (240, 430)], BARK_DARK, 8)
    a.stroke([(226, 448), (223, 414), (231, 378)], BARK_DARK, 6)
    a.stroke([(196, 522), (214, 510), (222, 490)], BARK_DARK, 6)
    clumps = CROWNS[i]
    for k, (cx, cy, rx, ry, radii, puff) in enumerate(clumps):
        back = k < 2
        shape_ = crown(cx + (lean if not back else 0), cy, rx, ry, radii, puff)
        a.shape(shape_, mid if back else (lit if k == 2 else mid), dark, (-.09, -.15), "#453038")
        if k >= 2:
            # Sprigs of leaves catch the light along each clump's upper left.
            for n, (u, v, turn) in enumerate(((-.56, -.34, -2.6), (-.3, -.6, -2.0), (-.04, -.66, -1.35), (-.42, -.1, 3.0), (.22, -.48, -.9))):
                if (n + k + i) % 4 == 0:
                    continue
                leaf(a, cx + u * rx, cy + v * ry, 26 + (n * 7 + k * 3) % 11, turn + (.18 if n % 2 else -.2), high)
        for n, (u, v) in enumerate(((.36, .1), (-.14, .34), (.08, -.14), (.5, -.26))):
            if (n * 3 + k + i) % 5 < 3:
                tick(a, cx + u * rx, cy + v * ry, 9 + (n + k) % 3 * 2, dark, -.2 + .14 * n)
    # A few stray leaves break the outline.
    for x, y, t in [[(52, 208, 3.4), (424, 302, .2), (196, 36, -1.8)], [(404, 156, -.5), (84, 340, 2.6), (210, 22, -2.2)],
                    [(36, 268, 2.9), (436, 176, -.4), (282, 56, -1.2)], [(58, 326, 2.7), (398, 246, -.2), (168, 58, -2.4)]][i]:
        leaf(a, x, y, 30, t, mid, True)
    for x, y, s in ((182, 540, 17), (290, 538, 12)):
        tuft(a, x + i * 4, y, s)
    a.save(f"illustrated/oak{i}")


# ----------------------------------------------------------------- plants
def mushroom(a, x, y, size, tip, cap=RED, cap_dark=RED_DARK):
    s = size
    stem = [(x - s * .26, y, 1), (x - s * .2 + tip * .3, y - s * .5), (x - s * .17 + tip, y - s * .9, 1), (x + s * .16 + tip, y - s * .92, 1),
            (x + s * .14 + tip * .4, y - s * .5), (x + s * .3, y - s * .02, 1), (x, y + s * .1)]
    a.shape(spline(stem, step=1.5), CREAM, CREAM_DARK, (-.2, -.04))
    cx, cy = x + tip * 1.4, y - s * .92
    hat = [(cx - s * .86, cy + s * .08), (cx - s * .66, cy - s * .42), (cx - s * .14, cy - s * .74), (cx + s * .44, cy - s * .6),
           (cx + s * .8, cy - s * .18), (cx + s * .9, cy + s * .14), (cx + s * .34, cy + s * .04), (cx - s * .28, cy + s * .2)]
    a.shape(spline(hat, step=1.5), cap, cap_dark, (-.1, -.16))
    for u, v, r in ((-.4, -.26, .16), (.18, -.44, .11), (.45, -.14, .08)):
        px, py, q = cx + u * s, cy + v * s, r * s
        a.fill(spline([(px - q, py), (px - q * .3, py - q * .75), (px + q * .9, py - q * .2), (px + q * .2, py + q * .7)], step=1), CREAM)


def flower(a, x, y, height, bend, colour, dark):
    a.stroke([(x, y), (x + bend * .2, y - height * .5), (x + bend, y - height)], LEAF_DARK, a.weight * 1.3, .6, .5)
    hx, hy = x + bend, y - height
    for turn, size in ((-2.7, 13), (-1.75, 15), (-.7, 13), (.5, 9), (2.6, 10)):
        leaf(a, hx, hy, size * height / 56, turn, colour if turn < 0 else dark, True)
    a.shape(spline([(hx - 4, hy + 1), (hx - 1, hy - 4), (hx + 4, hy - 1), (hx + 1, hy + 3)], step=1), HONEY, weight=a.weight * .4)
    leaf(a, x + bend * .1, y - height * .3, 15, -.5 if bend < 0 else -2.6, LEAF)


def patches():
    a = Art(240, 144, 3.0)
    tuft(a, 62, 128, 16, LEAF_DARK)
    mushroom(a, 92, 126, 58, -6)
    mushroom(a, 146, 132, 40, 8, "#bd6a3c", "#8c4632")
    tuft(a, 122, 133, 14)
    pebble(a, 178, 130, 10, 6)
    a.save("illustrated/patch0")
    a = Art(240, 144, 3.0)
    flower(a, 88, 122, 72, -18, "#b9807c", "#8d5a68")
    flower(a, 116, 126, 98, 14, "#c49188", "#96646f")
    flower(a, 132, 126, 52, 22, "#d9b36a", "#a9814a")
    tuft(a, 142, 126, 20)
    tuft(a, 88, 125, 13, LEAF_DARK)
    a.save("illustrated/patch1")
    a = Art(240, 144, 3.2)
    log = [(24, 70), (52, 52), (110, 42), (168, 24), (194, 30, 1), (210, 64), (208, 96), (192, 106, 1), (138, 108), (82, 118), (38, 112, 1), (26, 94)]
    a.shape(spline(log), WOOD, WOOD_DARK, (-.02, -.2))
    for line in ([(46, 70), (86, 62), (128, 58)], [(60, 98), (102, 92), (150, 86)], [(110, 76), (142, 68), (172, 56)]):
        a.stroke(line, BARK_DARK, 5)
    end = [(172, 32), (190, 23), (208, 40), (218, 68), (210, 96), (192, 108), (176, 94), (168, 62)]
    a.shape(spline(end), "#d29d62", "#b4804c", (-.14, -.08))
    a.stroke([(191, 66), (198, 62), (202, 72), (194, 80), (184, 70), (188, 52), (202, 52), (208, 74), (198, 96)], BARK, 4.4, .5, .2)
    stub = [(92, 50, 1), (88, 28), (104, 22), (110, 30), (112, 46, 1)]
    a.shape(spline(stub), WOOD_LIT, WOOD)
    tuft(a, 54, 122, 17)
    mushroom(a, 144, 118, 22, -3)
    a.save("illustrated/patch2")
    a = Art(240, 144, 3.0)
    tuft(a, 120, 119, 20)
    pebble(a, 140, 118, 8, 5)
    a.save("illustrated/patch3")


def bush(name, w, h, scale, base):
    a = Art(160, 156, 1.6, scale)
    a.shape(crown(56, 120, 36, 29, [1.0, .9, 1.08, .92, 1.04, .9, 1.02], 8), "#64703a", LEAF_DARK)
    a.shape(crown(108, 126, 36, 24, [.92, 1.06, .9, 1.02, 1.1, .94, .98], 7), "#5f6a38", "#465231")
    a.shape(crown(83, 114, 41, 32, [1.04, .9, 1.02, 1.1, .92, .96, 1.06, .9, 1.0], 9), "#74803f", LEAF_DARK)
    for x, y, t in ((60, 102, -2.5), (74, 90, -1.9), (90, 92, -1.2), (52, 124, 3.0), (108, 116, -.7)):
        leaf(a, x, y, 12, t, LEAF_LIT)
    for x, y in ((92, 110), (68, 126), (116, 132)):
        tick(a, x, y, 4.4, "#414b2c")
    for x, y, r in ((99, 100, 4.2), (106, 106, 3.2), (48, 112, 3.6)):
        a.shape(spline([(x - r, y), (x - r * .2, y - r), (x + r, y - r * .1), (x + r * .1, y + r * .9)], step=1), RED, RED_DARK)
    tuft(a, 34, 146, 8)
    tuft(a, 134, 148, 7, LEAF_DARK)
    a.save(name)


def reed():
    a = Art(160, 156, 1.5)
    for x, y, tip, bend in ((66, 150, 92, -18), (80, 152, 58, -4), (91, 150, 86, 14), (102, 149, 108, 17), (58, 148, 112, -22)):
        a.stroke([(x, y), (x + bend * .25, (y + tip) / 2), (x + bend, tip)], LEAF_DARK, 4.2, .9, .3)
    for x, y, t in ((62, 92, -.3), (77, 60, -.06), (105, 88, .28)):
        c, s = cos(t), sin(t)
        pts = [(x + c * u - s * v, y + s * u + c * v) for u, v in ((-3, 16), (-6, 4), (-3.6, -8), (1, -11), (5, -4), (4.6, 10), (1, 18))]
        a.shape(spline(pts, step=1.5), "#8a5a3c", "#66402f", (-.2, -.1))
    for x, y, t in ((76, 148, -2.4), (86, 150, -.8), (70, 150, -2.9), (96, 148, -.4)):
        leaf(a, x, y, 34, t, "#7f8c45", True)
    a.save("region/reed")


# ------------------------------------------------------------------- props
def rock():
    a = Art(240, 240, 4.6)
    body = [(20, 196), (30, 150), (52, 104), (86, 76), (124, 70), (160, 82), (190, 112), (204, 150), (219, 192), (196, 212), (130, 216), (62, 212)]
    a.shape(spline(body), STONE, STONE_DARK, (-.07, -.12))
    a.shape(spline([(56, 108), (86, 80), (122, 74), (158, 86), (170, 104), (146, 112), (126, 100), (112, 116), (92, 104), (72, 118)]), "#8f9a58", "#6b7743", (-.04, -.2))
    for x, y in ((86, 92), (118, 86), (146, 98)):
        tick(a, x, y, 6, "#545f37")
    a.stroke([(182, 134), (170, 150), (176, 162), (166, 180)], "#4f5054", 4)
    a.stroke([(44, 166), (56, 174), (60, 190)], "#4f5054", 3.4)
    a.stroke([(76, 146), (90, 154), (102, 156)], INK, 6.5)
    a.stroke([(138, 154), (150, 150), (162, 140)], INK, 6.5)
    a.stroke([(108, 182), (120, 178), (132, 182)], INK, 4)
    for x, y, s in ((30, 212, 14), (204, 214, 17)):
        tuft(a, x, y, s)
    a.save("illustrated/rock")


def clock():
    a = Art(240, 240, 4.4)
    for foot in ([(70, 188), (58, 214), (50, 222), (70, 224), (84, 200)], [(160, 190), (174, 218), (194, 218), (184, 208), (176, 184)]):
        a.shape(spline(foot), "#5a3a34", "#432a2a")
    a.shape(spline([(36, 100), (28, 74), (40, 52), (66, 44), (90, 54, 1), (66, 72), (52, 94)]), "#bd5a3c", RED_DARK)
    a.shape(spline([(152, 56, 1), (174, 42), (200, 52), (214, 78), (204, 102), (188, 82)]), "#bd5a3c", RED_DARK)
    a.shape(spline([(114, 56), (110, 40), (124, 36), (130, 52)]), HONEY, HONEY_DARK)
    a.shape(spline([(38, 130), (50, 82), (90, 56), (140, 54), (184, 80), (202, 130), (188, 180), (146, 206), (94, 208), (54, 180)]), "#b4513a", RED_DARK, (-.08, -.1))
    a.shape(spline([(57, 130), (68, 94), (99, 72), (141, 74), (172, 96), (182, 132), (170, 170), (138, 190), (98, 190), (68, 168)]), "#fbeab2", "#e3c888", (-.1, -.1))
    for x, y, u, v in ((120, 84, 119, 92), (168, 132, 160, 132), (122, 180, 122, 172), (72, 130, 80, 131), (152, 93, 147, 100), (86, 168, 91, 162)):
        a.stroke([(x, y), (u, v)], "#8b6a4c", 4.4, .8, .8, True)
    a.stroke([(118, 132), (104, 120), (86, 108)], INK, 8, .9, .3)
    a.stroke([(118, 132), (127, 112), (134, 88)], INK, 6.6, .9, .3)
    a.shape(spline([(112, 130), (118, 124), (125, 131), (119, 138)], step=1), RED, weight=2)
    a.stroke([(140, 84), (130, 102), (148, 118), (138, 138), (150, 152), (146, 164)], "#8b5a40", 3.6, .4, .2, True)
    a.stroke([(66, 112), (76, 96), (92, 86)], "#fff8d8", 6)
    tuft(a, 46, 224, 13)
    a.save("illustrated/clock")


def sign():
    a = Art(240, 240, 4.6)
    post = [(104, 216, 1), (110, 160), (108, 100), (101, 26, 1), (116, 32), (130, 22, 1), (136, 110), (140, 168), (146, 214, 1), (124, 209)]
    a.shape(spline(post), WOOD, WOOD_DARK, (-.14, -.02))
    a.stroke([(122, 204), (118, 176), (123, 150)], WOOD_DARK, 4.4)
    board = [(22, 60, 1), (68, 52), (108, 54), (150, 41, 1), (146, 22, 1), (182, 50), (222, 78, 1), (190, 100), (158, 128, 1), (154, 108, 1), (112, 108), (64, 118), (30, 116, 1), (40, 98, 1), (25, 84, 1)]
    a.shape(spline(board, step=2), "#c8894c", "#a86b3d", (-.03, -.16))
    a.stroke([(36, 70), (78, 64), (112, 68)], "#a86b3d", 4)
    a.stroke([(52, 106), (96, 98), (140, 98)], "#a86b3d", 4)
    a.stroke([(68, 90), (108, 82), (166, 77)], INK, 10, .7, .7)
    a.stroke([(140, 58), (160, 68), (174, 78)], INK, 9, .5, .8)
    a.stroke([(174, 77), (160, 88), (146, 101)], INK, 9, .8, .4)
    for x, y in ((40, 76), (132, 62)):
        a.shape(spline([(x - 5, y), (x, y - 5), (x + 5, y + 1), (x - 1, y + 5)], step=1), "#5a4038", weight=1.6)
    for x, y, s in ((96, 216, 14), (150, 216, 11)):
        tuft(a, x, y, s)
    a.save("illustrated/sign")


def book(name):
    a = Art(240, 240, 4.4)
    stump = [(68, 218, 1), (82, 200), (84, 160), (96, 148), (146, 146), (160, 162), (160, 198), (178, 216, 1), (148, 214), (126, 220), (104, 214)]
    a.shape(spline(stump), WOOD, WOOD_DARK, (-.12, -.04))
    cover = [(10, 140), (40, 100), (76, 94), (118, 116), (158, 92), (196, 100), (230, 138), (188, 136), (148, 140), (119, 156), (88, 140), (48, 134)]
    a.shape(spline(cover, step=2), "#8c4238", "#6c3232")
    left = [(18, 132, 1), (42, 100), (78, 94), (116, 112, 1), (118, 148, 1), (82, 132), (48, 126)]
    right = [(120, 112, 1), (156, 92), (192, 98), (220, 130, 1), (186, 126), (152, 132), (120, 148, 1)]
    a.shape(spline(left, step=2), "#f8e8b8", "#e0c893", (-.05, -.1))
    a.shape(spline(right, step=2), "#f3e0ac", "#d6bb86", (-.08, -.08))
    for k in range(3):
        a.stroke([(46 - k, 108 + k * 8), (72, 106 + k * 9), (102 - k * 2, 119 + k * 8)], "#a97a55", 3.2)
        a.stroke([(136 + k, 118 + k * 8), (162, 104 + k * 9), (192 + k * 3, 108 + k * 8)], "#a97a55", 3.2)
    a.stroke([(119, 140), (116, 162), (126, 176), (120, 192)], RED, 8, .9, .2)
    leaf(a, 160, 190, 30, -.6, LEAF, True)
    tuft(a, 72, 218, 15)
    a.save(name)


def portal():
    a = Art(240, 240, 4.6)
    stone = [(24, 216, 1), (32, 150), (38, 80), (66, 34), (116, 14), (170, 30), (200, 72), (206, 140), (214, 214, 1), (174, 216, 1), (168, 140), (158, 80), (118, 56), (82, 76), (70, 130), (68, 216, 1)]
    a.shape(spline(stone), "#948a9c", "#6e667c", (-.06, -.04))
    for line in ([(34, 156), (52, 150), (69, 154)], [(42, 94), (60, 100), (76, 106)], [(98, 22), (102, 40), (108, 58)], [(176, 46), (164, 60), (148, 68)], [(166, 130), (186, 126), (204, 134)]):
        a.stroke(line, "#544d62", 4.6)
    gap = [(70, 214, 1), (73, 132), (86, 82), (118, 62), (152, 82), (164, 134), (170, 214, 1), (140, 200), (120, 210), (96, 198)]
    a.shape(spline(gap), "#cfe3cf", "#8fb6ad", (-.18, -.12))
    a.stroke([(110, 92), (96, 130), (116, 152), (104, 196)], "#f4fff2", 8)
    a.stroke([(138, 110), (148, 138), (134, 166)], "#f4fff2", 5)
    for x, y, s in ((40, 218, 16), (192, 218, 13)):
        tuft(a, x, y, s)
    a.shape(spline([(48, 56), (60, 40), (76, 44), (68, 60), (54, 68)]), "#8f9a58", "#6b7743")
    a.save("illustrated/door")


def spoon():
    # Half sunk in the earth and leaning: still a giant's spoon, no longer a mast.
    a = Art(160, 156, 1.7)
    handle = [(76, 142), (73, 122), (80, 102), (91, 84), (94, 74, 1), (103, 77, 1), (99, 90), (89, 106), (84, 123), (87, 142, 1)]
    a.shape(spline(handle), "#c3bba6", "#96907f", (-.16, -.04))
    bowl = [(94, 77), (85, 66), (84, 50), (93, 36), (107, 30), (118, 38), (119, 54), (112, 70), (102, 79)]
    a.shape(spline(bowl), "#d2cab4", "#a49d8a")
    hollow = [(94, 68), (90, 54), (96, 43), (108, 38), (113, 47), (110, 62), (102, 70)]
    a.shape(spline(hollow), "#948d7e", "#7b756a", (.14, .12), weight=.6)
    a.stroke([(91, 50), (96, 41), (106, 35)], "#f4efdc", 2.6)
    a.stroke([(81, 130), (80, 118), (87, 104)], "#eae4d0", 1.8)
    mound = [(46, 150), (58, 138), (72, 134), (84, 140), (96, 135), (110, 143), (118, 151), (90, 155), (62, 154)]
    a.shape(spline(mound), "#8c6844", "#6e4f37", (-.04, -.2))
    pebble(a, 106, 148, 6, 4)
    tuft(a, 54, 149, 8)
    tuft(a, 100, 143, 6, LEAF_DARK)
    a.save("region/spoon")


def stopper():
    a = Art(96, 88, 1.3)
    a.shape(spline([(30, 74), (34, 48), (38, 40), (58, 39), (64, 47), (68, 73), (54, 82), (40, 81)]), "#c79a62", "#9c7248", (-.14, -.06))
    a.shape(spline([(37, 44), (41, 38), (52, 37), (60, 42), (52, 48), (41, 48)]), "#ddb57c", "#c79a62")
    for x, y in ((40, 60), (52, 66), (58, 56), (46, 72), (37, 68)):
        a.stroke([(x, y), (x + 4, y - 1)], "#86603f", 1.6)
    tuft(a, 30, 82, 6)
    a.save("region/stopper")


def lamp():
    a = Art(96, 88, 1.3)
    post = [(42, 84, 1), (46, 70), (45, 46), (40, 30), (44, 22), (54, 22, 1), (52, 28), (47, 32), (51, 48), (52, 70), (58, 84, 1), (50, 82)]
    a.shape(spline(post), WOOD_DARK, "#4c2e2a")
    a.stroke([(48, 76), (48, 58), (46, 44)], WOOD_LIT, 1.6)
    box_ = [(49, 26), (60, 24), (62, 40), (56, 44), (50, 41)]
    a.shape(spline([(48, 27, 1), (60, 24, 1), (61, 39, 1), (56, 44), (50, 40, 1)], step=1.5), "#ffeaa0", "#f0b552", (-.14, -.1))
    a.shape(spline([(43, 27, 1), (49, 21), (56, 15), (63, 20), (67, 25, 1), (55, 27)], step=1.5), "#6d3c34", "#4c2e2a")
    a.stroke([(54, 27), (56, 34), (55, 42)], "#7a4a30", 1.2)
    tuft(a, 44, 85, 5)
    a.save("region/lamp")


def benches():
    a = Art(160, 156, 1.6)
    for x, y, u in ((42, 114, 37), (112, 116, 118), (46, 92, 47), (108, 90, 107)):
        plank(a, x, y, u, 149 if y > 100 else 124, 9, WOOD_DARK, "#4c2e2a", False)
    plank(a, 24, 96, 132, 92, 13, WOOD_LIT, WOOD)
    plank(a, 29, 108, 126, 110, 9)
    plank(a, 20, 127, 138, 123, 15, WOOD_LIT, WOOD)
    tuft(a, 34, 151, 8)
    tuft(a, 122, 151, 7, LEAF_DARK)
    a.save("region/bench")
    a = Art(96, 88, 1.4)
    for x, u in ((33, 27), (62, 70)):
        plank(a, x, 62, u, 84, 7, WOOD_DARK, "#4c2e2a", False)
    top = [(19, 62), (26, 52), (46, 48), (68, 51), (78, 60), (66, 68), (42, 70), (24, 68)]
    a.shape(spline([(20, 61, 1), (22, 70), (44, 76), (68, 73), (77, 63, 1), (66, 66), (40, 68)]), WOOD, WOOD_DARK)
    a.shape(spline(top), "#d29d62", "#b4804c")
    a.stroke([(46, 60), (52, 58), (56, 62), (48, 65), (38, 60), (48, 54), (66, 57)], BARK, 1.5, .5, .2)
    tuft(a, 24, 84, 5)
    a.save("region/seat")


def roofed_posts(a):
    plank(a, 41, 142, 37, 44, 10)
    plank(a, 122, 140, 126, 42, 10)
    roof = [(10, 55, 1), (34, 36), (62, 24), (76, 9, 1), (96, 24), (124, 33), (150, 48, 1), (138, 62, 1), (108, 49), (78, 41), (48, 51), (22, 66, 1)]
    a.shape(spline(roof), "#b4503a", "#85342f", (-.03, -.18))
    for x, y in ((34, 50), (56, 39), (80, 34), (103, 40), (126, 49)):
        a.stroke([(x - 7, y - 1), (x, y + 5), (x + 8, y - 2)], "#85342f", 1.8)
    a.stroke([(20, 50), (44, 34), (70, 20)], "#d5764c", 2.6)


def well():
    a = Art(160, 156, 1.7)
    roofed_posts(a)
    a.stroke([(80, 46), (81, 80), (79, 116)], "#c9a15c", 2.2, .8, .8)
    wall = [(27, 112), (44, 104), (82, 100), (120, 104), (137, 113), (134, 140), (112, 150), (80, 154), (48, 149), (28, 138)]
    a.shape(spline(wall), STONE, STONE_DARK, (-.06, -.1))
    a.shape(spline([(29, 112), (48, 101), (82, 97), (118, 102), (136, 112), (116, 123), (80, 128), (46, 122)]), STONE_LIT, STONE)
    a.shape(spline([(43, 112), (58, 106), (82, 104), (106, 107), (120, 113), (104, 119), (80, 121), (56, 118)]), "#3a2c38", "#241d2a")
    for x, y, u, v in ((46, 124, 49, 148), (68, 129, 66, 152), (92, 129, 95, 152), (116, 123, 114, 148)):
        a.stroke([(x, y), ((x + u) / 2 + 3, (y + v) / 2), (u, v)], "#4f5054", 1.8)
    a.stroke([(30, 136), (56, 141), (80, 139), (108, 142), (133, 134)], "#4f5054", 1.6)
    tuft(a, 32, 152, 9)
    tuft(a, 126, 153, 8, LEAF_DARK)
    a.save("region/well")


def bell(name, w=160, h=156):
    a = Art(160, 156, 1.7)
    roofed_posts(a)
    base = [(28, 130), (50, 119), (84, 117), (116, 121), (134, 132), (112, 146), (80, 150), (46, 144)]
    a.shape(spline(base), "#c98a45", "#99602f", (-.05, -.18))
    a.stroke([(80, 42), (81, 58)], "#4c2e2a", 3.4, .9, .9)
    body = [(45, 101, 1), (55, 90), (58, 68), (68, 56), (84, 54), (99, 62), (104, 82), (107, 92), (119, 99, 1), (100, 103), (80, 100), (62, 106)]
    a.shape(spline(body), "#eab04e", "#b7772f", (-.14, -.08))
    a.shape(spline([(72, 103), (86, 102), (90, 112), (80, 118), (71, 112)]), "#a84435", "#7f3131")
    a.stroke([(63, 90), (65, 72), (75, 62)], "#ffe9ac", 4)
    a.stroke([(97, 61), (86, 74), (95, 83), (87, 99)], "#5a3a30", 2.2, .5, .2, True)
    a.stroke([(52, 96), (80, 92), (108, 94)], "#b7772f", 2.2)
    tuft(a, 40, 150, 9)
    tuft(a, 122, 150, 7)
    a.save(name)


def arch():
    a = Art(160, 156, 1.7)
    roofed_posts(a)
    rope = [(34, 56), (58, 70), (82, 72), (104, 66), (128, 52)]
    a.stroke(rope, "#5a3a34", 1.8, .7, .7)
    for x, y, t, colour in ((47, 64, .2, "#527c78"), (66, 71, .06, "#527c78"), (87, 72, -.08, "#b14a39"), (107, 66, -.26, "#efca79")):
        c, s = cos(t), sin(t)
        pts = [(x + c * u - s * v, y + s * u + c * v) for u, v in ((-7, -1), (0, 1), (8, -2), (4, 8), (1, 17), (-3, 9))]
        a.shape(spline([pts[0] + (1,), pts[1], pts[2] + (1,), pts[3], pts[4] + (1,), pts[5]], step=1.5), colour, weight=.9)
    tuft(a, 36, 146, 9)
    tuft(a, 128, 144, 8, LEAF_DARK)
    a.save("region/arch")


def big_cap(name, scale, base=0):
    a = Art(160, 156, 1.8, scale)
    stem = [(52, 148, 1), (66, 126), (70, 96), (66, 60), (96, 56), (94, 98), (98, 128), (112, 147, 1), (92, 150), (74, 146)]
    a.shape(spline(stem), "#f7e3ac", "#d3b47e", (-.16, -.04))
    a.stroke([(84, 136), (82, 116), (84, 98)], "#d3b47e", 2.6)
    gills = [(16, 66), (40, 58), (84, 54), (126, 58), (148, 68), (122, 80), (84, 86), (44, 81)]
    a.shape(spline(gills), "#8f5445", "#6c3b38")
    for x, y in ((30, 70), (46, 79), (64, 84), (84, 86), (104, 83), (122, 77), (136, 70)):
        a.stroke([(82, 58), ((x + 82) / 2, (y + 58) / 2 + 4), (x, y)], "#5c3032", 1.7, .2, .8)
    cap = [(6, 68), (14, 42), (40, 20), (74, 10), (108, 14), (136, 32), (154, 60), (150, 72), (126, 62), (100, 60), (76, 64), (48, 61), (22, 74)]
    a.shape(spline(cap), "#b4503a", "#85342f", (-.07, -.16))
    for x, y, rx, ry, t in ((36, 46, 12, 7, -.5), (78, 27, 10, 6, -.05), (112, 40, 13, 8, .35), (63, 49, 6, 4, 0), (139, 58, 6, 4, .6), (24, 63, 5, 3, -.5)):
        c, s = cos(t), sin(t)
        a.fill(spline([(x + c * u - s * v, y + s * u + c * v) for u, v in ((-rx, 1), (-rx * .4, -ry), (rx * .6, -ry * .7), (rx, ry * .2), (rx * .2, ry), (-rx * .7, ry * .7))], step=1), CREAM)
    a.stroke([(22, 46), (40, 28), (66, 17)], "#dc8a5a", 3)
    tuft(a, 48, 150, 9)
    tuft(a, 112, 151, 8, LEAF_DARK)
    a.save(name)


def small_caps():
    for name, size, tip, colour, dark in (("smallcap", 34, -3, "#bd6a3c", "#8c4632"), ("bellcap", 40, 3, "#c98a45", "#99602f")):
        a = Art(96, 88, 1.3)
        mushroom(a, 47, 80, size, tip, colour, dark)
        tuft(a, 36, 82, 5)
        tuft(a, 61, 82, 4, LEAF_DARK)
        a.save("region/" + name)
    a = Art(96, 88, 1.3)
    mushroom(a, 45, 80, 44, -4, "#8e5a72", "#69405a")
    mushroom(a, 67, 82, 22, 3, "#8e5a72", "#69405a")
    for x, y in ((35, 67), (55, 68)):
        a.shape(spline([(x - 2.6, y), (x, y - 3), (x + 2.6, y), (x, y + 3)], step=.8), INK, weight=0)
    a.stroke([(39, 75), (45, 77), (52, 74)], INK, 1.6)
    tuft(a, 26, 82, 6)
    a.save("region/toad")


def notice():
    a = Art(160, 156, 1.6)
    plank(a, 46, 148, 43, 84, 9)
    plank(a, 114, 149, 119, 80, 9)
    board = [(25, 70, 1), (54, 64), (94, 68), (134, 63, 1), (132, 96), (135, 127, 1), (100, 123), (62, 129), (27, 125, 1), (29, 98)]
    a.shape(spline(board), WOOD, WOOD_DARK, (-.02, -.1))
    for y in (86, 106):
        a.stroke([(29, y), (62, y - 2), (96, y + 2), (131, y - 1)], WOOD_DARK, 2)
    for x, y, w, h, t in ((36, 78, 23, 30, -.09), (64, 74, 24, 28, .05), (94, 86, 26, 30, -.04), (56, 101, 20, 23, .11)):
        c, s = cos(t), sin(t)
        def at(u, v):
            return (x + c * u - s * v, y + s * u + c * v)
        a.shape(spline([at(0, 0) + (1,), at(w * .5, 1.4), at(w, -.6) + (1,), at(w - .6, h * .5), at(w + .6, h - 3) + (1,), at(w - 4, h) + (1,), at(w * .4, h - 1.4), at(.6, h + .6) + (1,)], step=2), CREAM, CREAM_DARK, (-.06, -.07), weight=1.0)
        for j in (.36, .55, .74):
            a.stroke([at(4, h * j), at(w * .5, h * j + .8), at(w - 5 - (j > .6) * 6, h * j - .4)], "#8a5a44", 1.3)
        a.shape(spline([at(w * .5 - 2.6, 3), at(w * .5, .6), at(w * .5 + 2.6, 3), at(w * .5, 5.4)], step=.8), RED, weight=.6)
    plank(a, 20, 66, 140, 60, 8, "#b4503a", "#85342f", False)
    tuft(a, 46, 151, 8)
    tuft(a, 116, 151, 7)
    a.save("region/notice")


def cross():
    a = Art(160, 156, 1.6)
    post = [(72, 150, 1), (76, 120), (70, 78), (80, 34), (86, 12, 1), (96, 16, 1), (90, 42), (83, 80), (88, 118), (90, 148, 1), (80, 146)]
    a.shape(spline(post), WOOD, WOOD_DARK, (-.14, -.02))
    for pts, colour, dark in (
            ([(27, 28, 1), (56, 24), (92, 27), (123, 22, 1), (146, 33, 1), (126, 48, 1), (92, 45), (56, 50), (31, 46, 1), (40, 37, 1)], HONEY, HONEY_DARK),
            ([(11, 68, 1), (33, 54, 1), (64, 58), (100, 53), (129, 56, 1), (122, 66, 1), (131, 77, 1), (98, 74), (64, 80), (34, 79, 1)], "#c06f4b", "#94492f"),
            ([(31, 88, 1), (62, 84), (102, 89), (125, 85, 1), (148, 96, 1), (128, 111, 1), (100, 105), (64, 110), (33, 106, 1), (41, 98, 1)], TEAL, TEAL_DARK)):
        a.shape(spline(pts), colour, dark, (-.03, -.2))
        x0 = min(p[0] for p in pts) + 26
        y0 = sum(p[1] for p in pts) / len(pts)
        a.stroke([(x0, y0 - 3), (x0 + 24, y0 - 5), (x0 + 48, y0 - 2)], INK, 1.6)
        a.stroke([(x0 + 10, y0 + 5), (x0 + 32, y0 + 4), (x0 + 56, y0 + 5)], INK, 1.4)
    a.shape(spline([(80, 14), (83, 6), (92, 5), (98, 12), (91, 19), (83, 19)]), "#ffeaa0", "#e0a244")
    tuft(a, 70, 151, 9)
    tuft(a, 96, 152, 7, LEAF_DARK)
    a.save("region/cross")


def branch():
    a = Art(160, 156, 1.6)
    main = [(10, 137), (30, 128), (58, 127), (82, 115), (96, 96), (108, 91, 1), (107, 101), (94, 119), (98, 128), (124, 134), (137, 141, 1), (116, 143), (90, 134), (66, 141), (38, 141), (14, 146, 1)]
    a.shape(spline(main), WOOD, WOOD_DARK, (-.02, -.14))
    a.shape(spline([(46, 130, 1), (36, 112), (28, 100), (36, 97, 1), (46, 111), (58, 127, 1)]), WOOD, WOOD_DARK)
    a.stroke([(22, 140), (44, 134), (66, 134)], WOOD_LIT, 2.2)
    a.stroke([(78, 130), (94, 112), (102, 100)], WOOD_LIT, 1.8)
    for x, y, t in ((31, 99, -2.3), (107, 93, -.7), (134, 140, .2), (34, 101, -1.0)):
        leaf(a, x, y, 14, t, "#8f8a42", True)
    tuft(a, 68, 148, 8)
    a.save("region/branch")


def cave():
    a = Art(160, 156, 1.8)
    rockface = [(6, 148), (10, 112), (22, 82), (46, 60), (78, 46), (108, 54), (136, 74), (146, 106), (154, 148, 1), (108, 151), (60, 150)]
    a.shape(spline(rockface), "#7d7270", "#5c5458", (-.08, -.12))
    mouth = [(46, 148, 1), (50, 116), (62, 94), (82, 88), (101, 96), (112, 118), (116, 149, 1), (84, 144)]
    a.shape(spline(mouth), "#3a2c38", "#221b28", (.14, .1))
    for line in ([(24, 84), (40, 92), (50, 108)], [(112, 62), (104, 76), (110, 90)], [(128, 108), (138, 122), (134, 140)], [(14, 124), (28, 130), (32, 146)], [(64, 52), (72, 68), (68, 84)]):
        a.stroke(line, "#453e46", 2.2)
    a.shape(spline([(34, 70), (56, 54), (80, 48), (106, 56), (112, 68), (94, 62), (84, 72), (72, 62), (56, 74), (46, 66)]), "#848f4d", "#606c3c")
    a.stroke([(94, 62), (98, 78), (93, 92)], "#606c3c", 2.6, .8, .2)
    pebble(a, 34, 146, 12, 8)
    pebble(a, 128, 148, 9, 6)
    tuft(a, 16, 150, 9)
    tuft(a, 140, 151, 8, LEAF_DARK)
    a.save("region/cave")


def small_finds():
    a = Art(96, 88, 1.3)
    ring = [(17, 52), (22, 38), (34, 33), (45, 39), (47, 52), (40, 63), (27, 65), (19, 61)]
    a.shape(spline([(40, 50), (60, 59), (74, 66), (79, 70, 1), (73, 76, 1), (68, 71), (64, 80, 1), (56, 76), (60, 69), (52, 66), (38, 60)]), "#eab04e", "#b7772f")
    a.shape(spline(ring), "#f0bc55", "#b7772f")
    a.shape(spline([(27, 50), (31, 43), (39, 45), (39, 53), (32, 57)]), "#4c2e2a", weight=.8)
    a.stroke([(22, 48), (26, 40), (34, 37)], "#fff0b4", 2)
    tuft(a, 30, 84, 7)
    tuft(a, 66, 84, 5, LEAF_DARK)
    a.save("region/key")
    a = Art(96, 88, 1.3)
    a.shape(spline([(8, 62), (22, 45), (38, 48), (49, 55), (62, 45), (78, 48), (88, 68), (70, 74), (50, 84), (30, 76)]), "#8c4238", "#6c3232")
    a.shape(spline([(13, 60, 1), (24, 46), (38, 47), (49, 55, 1), (49, 78, 1), (32, 70), (18, 70)]), "#f8e8b8", "#e0c893")
    a.shape(spline([(49, 55, 1), (61, 45), (76, 47), (84, 66, 1), (66, 68), (49, 78, 1)]), "#f3e0ac", "#d6bb86")
    for k in range(3):
        a.stroke([(22 - k, 55 + k * 5), (33, 54 + k * 5), (43, 60 + k * 5)], "#a97a55", 1.3)
        a.stroke([(55, 60 + k * 5), (65, 53 + k * 5), (77, 55 + k * 5)], "#a97a55", 1.3)
    a.save("region/journal")
    a = Art(96, 88, 1.4)
    plank(a, 8, 84, 6, 10, 8, WOOD_DARK, "#4c2e2a", False)
    plank(a, 88, 85, 90, 8, 8, WOOD_DARK, "#4c2e2a", False)
    colours = [("#a84435", "#7f3131"), ("#7f8c5a", "#5c6844"), ("#527c78", "#3d5f62"), ("#c98a45", "#99602f"), ("#875b70", "#65425a")]
    for shelf_y in (32, 56, 80):
        x = 13
        for k, (width, height) in enumerate(((9, 18), (7, 15), (11, 20), (8, 17), (6, 13), (10, 19), (8, 16), (9, 18))):
            if x + width > 82:
                break
            lean = -3.4 if (k + shelf_y) % 7 == 3 else (k % 3 - 1) * .5
            c, d = colours[(k + shelf_y // 8) % 5]
            a.shape(spline([(x + lean, shelf_y - height, 1), (x + width * .5 + lean, shelf_y - height - 1.4), (x + width + lean, shelf_y - height + .6, 1), (x + width, shelf_y, 1), (x, shelf_y + .6, 1)], step=2), c, d, (-.24, 0), weight=.9)
            a.stroke([(x + 2 + lean * .6, shelf_y - height + 5), (x + width - 1.6 + lean * .6, shelf_y - height + 4.6)], CREAM, 1.1)
            x += width + 1.2
        plank(a, 4, shelf_y + 3, 92, shelf_y + (1 if shelf_y == 56 else 4), 6, WOOD_LIT, WOOD, False)
    plank(a, 2, 9, 94, 7, 8, WOOD_LIT, WOOD)
    a.save("region/shelf")


# ---------------------------------------------------------------- buildings
def walls(a, colour, dark, tall=108):
    wall = [(27, 174, 1), (30, 138), (24, tall - 22), (32, tall - 36, 1), (100, tall - 42), (176, tall - 38, 1), (184, tall - 18), (178, 140), (183, 173, 1), (136, 176), (104, 172), (66, 176)]
    a.shape(spline(wall), colour, dark, (-.04, -.1))
    for y, x0, x1 in ((tall - 4, 34, 72), (tall + 18, 140, 178), (tall + 38, 30, 62), (tall + 50, 128, 172), (tall + 8, 92, 122)):
        a.stroke([(x0, y), ((x0 + x1) / 2, y + 2), (x1, y - 1)], dark, 1.9)
    plank(a, 29, 174, 27, tall - 36, 8, WOOD_DARK, "#4c2e2a", False)
    plank(a, 182, 173, 178, tall - 38, 8, WOOD_DARK, "#4c2e2a", False)


def footing(a):
    for x, y, rx, ry in ((36, 172, 11, 6), (58, 174, 9, 5), (152, 173, 12, 6), (174, 172, 8, 5)):
        pebble(a, x, y, rx, ry)
    tuft(a, 19, 176, 9)
    tuft(a, 192, 176, 8, LEAF_DARK)
    tuft(a, 141, 178, 6)


def chimney(a, x):
    a.shape(spline([(x, 62, 1), (x + 3, 22, 1), (x + 24, 20, 1), (x + 22, 62, 1)]), "#8a5a48", "#66403a", (-.18, 0))
    a.shape(spline([(x - 3, 24, 1), (x - 1, 13, 1), (x + 28, 11, 1), (x + 27, 21, 1), (x + 12, 24)]), "#6d4640", "#4c2e2a")
    a.stroke([(x + 5, 36), (x + 13, 37)], "#4c2e2a", 1.6)
    a.stroke([(x + 11, 48), (x + 20, 47)], "#4c2e2a", 1.6)


def pitched_roof(a, colour, dark, lit):
    roof = [(8, 86, 1), (34, 66), (62, 44), (94, 9, 1), (112, 30), (148, 52), (178, 64), (205, 82, 1), (190, 92, 1), (150, 76), (108, 70), (62, 76), (20, 96, 1)]
    a.shape(spline(roof), colour, dark, (-.03, -.16))
    for row, (y, xs) in enumerate(((52, (80, 100, 122)), (66, (52, 74, 98, 120, 144, 164)), (78, (34, 52, 164, 182)))):
        for x in xs:
            a.stroke([(x - 8, y - 3 + row), (x, y + 4), (x + 9, y - 2)], dark, 1.9)
    a.stroke([(20, 80), (52, 54), (90, 18)], lit, 3.4)
    a.stroke([(100, 20), (140, 52), (192, 78)], lit, 2.2)


def house(name, kind, scale=1):
    a = Art(212, 182, 1.8, scale)
    if kind in ("shop", "inn"):
        chimney(a, 148)
    if kind == "workshop":
        walls(a, "#8f5a40", "#6b4032")
    else:
        walls(a, "#c58a4e", "#a06a3e")
    if kind == "shop":
        pitched_roof(a, "#b4503a", "#85342f", "#d5764c")
        # A striped awning that sags between its ties.
        xs = [14, 36, 57, 78, 100, 122, 143, 165, 186, 201]
        sag = [96, 92, 89, 87, 88, 87, 90, 92, 96, 98]
        for k in range(len(xs) - 1):
            x0, x1, y0, y1 = xs[k], xs[k + 1], sag[k], sag[k + 1]
            stripe = [(x0 + 7, y0 - 14, 1), ((x0 + x1) / 2 + 6, (y0 + y1) / 2 - 15), (x1 + 4, y1 - 14, 1), (x1, y1 + 8, 1), ((x0 + x1) / 2, (y0 + y1) / 2 + 16), (x0, y0 + 8, 1)]
            a.shape(spline(stripe, step=2), *(("#f7e2ae", "#d9bd85") if k % 2 else ("#b4503a", "#85342f")), (-.1, -.1), weight=1.1)
    elif kind == "inn":
        pitched_roof(a, "#914838", "#6b3033", "#b96a4a")
        window(a, 104, 52, 15, 17, .05)
        a.stroke([(30, 98), (70, 110), (106, 106), (146, 112), (184, 94)], "#5a3a34", 1.6, .7, .7)
        for i, (x, y) in enumerate(((46, 103), (66, 109), (88, 108), (112, 107), (134, 110), (157, 107), (174, 99))):
            a.shape(spline([(x - 7, y, 1), (x, y + 2), (x + 7, y - 1, 1), (x + 2, y + 8), (x - 1, y + 14, 1), (x - 3, y + 7)], step=1.5), ("#527c78", "#b14a39", "#efca79")[i % 3], weight=.9)
    elif kind == "library":
        for k, (x, y, w_, h_, t, colour, dark) in enumerate(((20, 62, 176, 24, -.015, "#527c78", "#3d5f62"), (32, 39, 150, 23, .035, "#a84435", "#7f3131"), (44, 14, 134, 22, -.05, "#7f8c45", "#5c6838"))):
            c, s = cos(t), sin(t)
            def at(u, v):
                return (x + c * u - s * v, y + s * u + c * v)
            a.shape(spline([at(0, 2) + (1,), at(w_ * .45, -2), at(w_, 1) + (1,), at(w_ + 5, h_ * .5), at(w_ - 1, h_) + (1,), at(w_ * .5, h_ + 2.6), at(2, h_ - 1) + (1,), at(-5, h_ * .48)], step=3), colour, dark, (-.02, -.18))
            a.shape(spline([at(14, 6) + (1,), at(w_ * .5, 4), at(w_ - 9, 6) + (1,), at(w_ - 6, h_ * .52), at(w_ - 10, h_ - 5) + (1,), at(w_ * .5, h_ - 4), at(16, h_ - 6) + (1,), at(9, h_ * .5)], step=3), "#f8e8b8", "#e0c893", (-.02, -.14), weight=.8)
            a.stroke([at(24, h_ * .48), at(w_ * .5, h_ * .52), at(w_ - 22, h_ * .45)], "#b89a6c", 1.1)
        a.shape(spline([(154, 36, 1), (166, 37, 1), (167, 64), (162, 58, 1), (155, 66, 1)], step=2), "#b14a39", "#85342f", weight=.9)
        for k, x in enumerate((44, 53, 61)):
            a.shape(spline([(x, 172, 1), (x - .6, 154 + k * 3, 1), (x + 7, 153 + k * 3, 1), (x + 7.6, 172, 1)], step=2), ("#7f8c45", "#a84435", "#c98a45")[k], weight=.9)
    else:
        a.shape(spline([(10, 84, 1), (50, 56), (104, 40), (150, 24), (178, 17, 1), (192, 44), (207, 84, 1), (150, 78), (100, 84), (48, 86), (14, 96, 1)]), "#68807d", "#4a5f64", (-.03, -.18))
        for x in (44, 74, 108, 142, 174):
            a.stroke([(x + 12, 82 - (x % 50) * .2), (x + 6, 62), (x - 4, 88 - x * .34)], "#4a5f64", 1.9)
        for cx, cy, r, turn in ((76, 46, 25, .1), (132, 56, 17, .35), (164, 30, 11, .0), (38, 156, 14, .2)):
            teeth = []
            n = 9 if r > 20 else 8
            for k in range(n * 4):
                ang = turn + k * 2 * pi / (n * 4)
                rad = r * (1.0 if k % 4 in (0, 1) else .76) * (1 + .03 * sin(k * 1.7))
                teeth.append((cx + cos(ang) * rad, cy + sin(ang) * rad * .97, 1) if k % 4 in (0, 1, 2, 3) else None)
            a.shape(spline(teeth, step=2), "#e3a04a", "#aa6d33")
            a.shape(spline([(cx - r * .34, cy), (cx - r * .06, cy - r * .33), (cx + r * .32, cy - r * .05), (cx + r * .02, cy + r * .33)], step=1), "#5a3a34", weight=1.0)
    door(a, 105, 173, 38, 54)
    window(a, 56, 132, 17, 19, -.06)
    window(a, 154, 130, 16, 18, .08)
    # A lantern beside the door.
    a.stroke([(134, 118), (134, 126)], "#4c2e2a", 2.2)
    a.shape(spline([(129, 126, 1), (139, 125, 1), (141, 139, 1), (133, 143), (128, 138, 1)], step=1.5), "#ffeaa0", "#f0b552")
    footing(a)
    a.save(name)


def empty_house():
    a = Art(212, 182, 1.8)
    walls(a, "#86654c", "#64493c", 112)
    pitched_roof(a, "#6f5a58", "#514348", "#8f7870")
    a.shape(spline([(112, 34), (128, 40), (136, 56), (122, 62), (116, 52), (106, 56), (102, 46)]), "#3a2c38", "#221b28")
    door(a, 105, 173, 36, 52)
    for x, y in ((56, 132), (154, 130)):
        a.shape(spline([(x - 17, y - 17, 1), (x + 16, y - 19, 1), (x + 17, y + 17, 1), (x - 16, y + 18, 1)]), "#3a2c38", "#221b28", weight=1.6)
        plank(a, x - 21, y - 8, x + 21, y + 7, 7)
        plank(a, x - 20, y + 9, x + 20, y - 10, 7, WOOD_LIT, WOOD)
    a.stroke([(34, 112), (48, 122), (44, 138)], "#4c2e2a", 2)
    footing(a)
    a.save("region/empty")


def teapot():
    a = Art(358, 222, 2.3)
    spout = [(96, 134), (66, 112), (48, 82), (32, 62), (6, 52, 1), (10, 38, 1), (42, 42), (62, 60), (78, 86), (108, 100)]
    a.shape(spline(spout), "#69998f", "#45706f", (-.05, -.1))
    a.shape(spline([(6, 52), (4, 43), (12, 37), (22, 40), (16, 46), (15, 53)]), "#2f4a50", weight=1.2)
    handle = [(252, 66, 1), (286, 52), (322, 58), (346, 86), (342, 124), (316, 150), (268, 172, 1), (262, 152), (300, 134), (318, 114), (320, 90), (303, 76), (274, 78), (256, 86, 1)]
    a.shape(spline(handle), "#5f8f89", "#3f686a", (-.04, -.08))
    a.stroke([(292, 62), (322, 70), (336, 92)], "#a7d3c0", 4)
    belly = [(76, 152), (78, 112), (100, 78), (138, 58), (188, 53), (234, 63), (268, 90), (282, 128), (276, 168), (250, 196), (208, 208), (146, 210), (102, 196)]
    a.shape(spline(belly), "#8fbcac", "#5b8a85", (-.09, -.1))
    a.stroke([(96, 116), (112, 90), (138, 72), (164, 66)], "#d5efdf", 9)
    a.stroke([(90, 134), (88, 146)], "#d5efdf", 7)
    a.shape(spline([(122, 62), (132, 46), (164, 37), (200, 36), (232, 44), (248, 60), (216, 70), (182, 72), (148, 70)]), "#9cc7b4", "#69998f", (-.03, -.2))
    a.shape(spline([(172, 40), (166, 26), (176, 16), (194, 17), (200, 28), (192, 41)]), HONEY, HONEY_DARK)
    a.stroke([(172, 26), (178, 20), (186, 19)], "#ffe9ac", 3)
    a.stroke([(124, 66), (152, 76), (186, 78), (222, 74), (246, 62)], "#45706f", 3.6)
    for k, (x, y) in enumerate(((112, 84), (127, 92), (144, 96), (163, 99), (184, 100), (205, 98), (226, 94), (245, 87))):
        a.shape(spline([(x - 3.6, y), (x + .4, y - 4), (x + 4, y + .4), (x - .4, y + 3.8)], step=.8), CREAM, weight=.8)
    a.stroke([(104, 104), (140, 116), (176, 112), (214, 118), (256, 102)], "#5a3a34", 1.8, .7, .7)
    for i, (x, y) in enumerate(((122, 110), (141, 115), (162, 113), (186, 113), (209, 116), (230, 111), (246, 105))):
        a.shape(spline([(x - 7, y, 1), (x, y + 1.6), (x + 7, y - 1, 1), (x + 2, y + 8), (x - 1, y + 15, 1), (x - 3, y + 7)], step=1.5), ("#b14a39", "#efca79", "#527c78")[i % 3], weight=1.0)
    a.stroke([(236, 82), (226, 104), (240, 120), (230, 142), (242, 158)], "#38595c", 2.4, .5, .2, True)
    a.stroke([(229, 142), (214, 150)], "#38595c", 1.8, .5, .2, True)
    window(a, 116, 148, 17, 19, -.08)
    window(a, 240, 146, 13, 15, .1)
    door(a, 178, 204, 38, 58)
    a.stroke([(96, 186), (130, 200), (148, 202)], "#45706f", 3)
    for x, y, rx, ry in ((132, 210, 12, 6), (224, 209, 14, 7), (250, 206, 8, 5)):
        pebble(a, x, y, rx, ry)
    for x, y, s in ((88, 208, 12), (108, 214, 9), (248, 215, 10), (272, 211, 12), (66, 205, 7)):
        tuft(a, x, y, s, LEAF if x % 3 else LEAF_DARK)
    a.save("region/kettle")


def main():
    for i in range(4):
        oak(i)
    patches()
    bush("illustrated/bush", 480, 468, 3, 453)
    bush("region/bush", 160, 156, 1, 151)
    reed()
    rock()
    clock()
    sign()
    book("illustrated/book")
    portal()
    spoon()
    stopper()
    lamp()
    benches()
    well()
    bell("region/bell")
    arch()
    big_cap("region/cap", 1)
    big_cap("illustrated/cap", 3)
    small_caps()
    notice()
    cross()
    branch()
    cave()
    small_finds()
    for kind in ("shop", "inn", "library", "workshop"):
        house("region/" + kind, kind)
        house("illustrated/" + kind, kind, 3)
    empty_house()
    teapot()
    print("world art written")


if __name__ == "__main__":
    main()
