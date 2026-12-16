"""Nowhere's shared drawing kit: a pen that sizes its own canvas, and the architectural
parts every building is composed from. Anchor (0, 0) is where a piece meets the ground.

Shapes are placed by hand; `hew` only bows each straight edge by a fixed, alternating
amount so boards, walls and roofs never read as ruler work.
"""
from math import cos, hypot, pi, sin
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from inkline import MARK, d_of, num, outline, taper  # noqa: E402
from world import spline, scallop, crown  # noqa: E402,F401

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "nowhere"

INK = "#3b2435"
# lit, shade, detail line
PLUM = ("#7a5276", "#5a3a5e", "#46294a")
SLATE = ("#64618c", "#4a466b", "#353253")
ROSE_ROOF = ("#98566a", "#763e56", "#562a42")
UMBER = ("#8a5a4c", "#6a4040", "#4c2c32")
TEAL_ROOF = ("#55767a", "#3f5964", "#2c404c")
MOSS_ROOF = ("#6e7150", "#54573f", "#3c4030")
CREAM = ("#e6c9a2", "#c29d86", "#9b7568")
ROSE = ("#c4909a", "#9e6c80", "#7c5066")
MAUVE = ("#9d7690", "#7a5774", "#5c3f59")
CLAY = ("#b77a68", "#935a55", "#70403f")
SAGE = ("#98a085", "#747c6b", "#585f53")
STONE = ("#a58f9c", "#806b80", "#615064")
WOOD = ("#8d5a46", "#6b4038", "#4d2c2c")
GOLD = ("#e3ae55", "#b67c3d", "#8a5a30")
BANNER_PLUM = ("#6d3f6e", "#502c54", "#3a1e40")
BANNER_WINE = ("#8e3f50", "#6c2c40", "#4e1e30")
LEAF = ("#72845c", "#52654e", "#3a4a3e")
PINE = ("#5a7060", "#40544e", "#2e3c3c")
BLOSSOM = ("#c0808f", "#9a5e76", "#74435c")
AUTUMN = ("#b3704e", "#8e5042", "#683634")
GLOW = "#ffd27c"
GLOW_HOT = "#fff0b8"


def hew(pts, bow=1.6, step=9.0):
    """A hand-cut polygon: each edge bows a little, alternately in and out."""
    out = []
    n = len(pts)
    for i in range(n):
        (x1, y1), (x2, y2) = pts[i], pts[(i + 1) % n]
        size = hypot(x2 - x1, y2 - y1)
        cuts = max(2, int(size / step) + 1)
        amount = min(bow, size * .035) * (1 if i % 2 == 0 else -.7)
        nx, ny = ((y2 - y1) / size, -(x2 - x1) / size) if size else (0, 0)
        for k in range(cuts):
            u = k / cuts
            push = sin(pi * u) * amount
            out.append((x1 + (x2 - x1) * u + nx * push, y1 + (y2 - y1) * u + ny * push))
    return out


def oval(cx, cy, rx, ry, form=(1.0, .93, 1.05, .96, 1.02, .9, 1.04, .97), turn=0.0):
    pts = []
    for i, r in enumerate(form):
        a = -pi + i * 2 * pi / len(form) + turn
        pts.append((cx + cos(a) * rx * r, cy + sin(a) * ry * r))
    return spline(pts, step=3)


def arch(cx, base, w, h, lean=0.0):
    """An uneven round-topped opening."""
    return spline([(cx - w * .5, base, 1), (cx - w * .52 + lean * .5, base - h * .56), (cx - w * .36 + lean, base - h * .86),
                   (cx + w * .02 + lean, base - h), (cx + w * .39 + lean, base - h * .84), (cx + w * .5 + lean * .5, base - h * .53),
                   (cx + w * .49, base, 1)], step=3)


class Pen:
    ids = 0     # Shared, so pieces can be merged into one drawing without clashing.

    def __init__(self):
        self.parts, self.defs = [], []
        self.box = [1e9, 1e9, -1e9, -1e9]

    # ------------------------------------------------------------- base
    def see(self, pts, grow=0.0):
        b = self.box
        for x, y in pts:
            b[0] = min(b[0], x - grow)
            b[1] = min(b[1], y - grow)
            b[2] = max(b[2], x + grow)
            b[3] = max(b[3], y + grow)

    def name(self, kind):
        Pen.ids += 1
        return f"{kind}{Pen.ids}"

    def fill(self, pts, colour, opacity=1.0):
        self.see(pts)
        extra = f' fill-opacity="{opacity:.2f}"' if opacity < 1 else ""
        self.parts.append(f'<path d="{d_of(pts)}" fill="{colour}"{extra}/>')

    def shape(self, pts, colour, shade=None, lift=(-.09, -.1), ink=INK, w=1.35):
        """An inked form; with a shade colour the lit face slides up and left inside it."""
        self.see(pts, w * 1.6)
        if w:
            self.parts.append(f'<path d="{d_of(outline(pts, w, len(self.parts) * 1.7))}" fill="{ink}" stroke="{ink}" stroke-width="{num(w*.4)}" stroke-linejoin="round"/>')
        if not shade:
            self.fill(pts, colour)
            return
        self.fill(pts, shade)
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        dx, dy = (max(xs) - min(xs)) * lift[0], (max(ys) - min(ys)) * lift[1]
        cid = self.clip(pts)
        self.parts.append(f'<path d="{d_of([(x+dx, y+dy) for x, y in pts])}" fill="{colour}" clip-path="url(#{cid})"/>')

    def clip(self, pts):
        cid = self.name("c")
        self.defs.append(f'<clipPath id="{cid}"><path d="{d_of(pts)}"/></clipPath>')
        return cid

    def within(self, pts, draw):
        """Draw clipped to a contour."""
        cid = self.clip(pts)
        self.parts.append(f'<g clip-path="url(#{cid})">')
        saved = list(self.box)
        draw()
        self.box = saved
        self.parts.append("</g>")

    def stroke(self, points, colour=INK, w=1.3, start=.25, end=.12, straight=False, opacity=1.0):
        pts = points if straight or len(points) < 3 else spline(points, False)
        self.see(pts, w)
        extra = f' fill-opacity="{opacity:.2f}"' if opacity < 1 else ""
        self.parts.append(f'<path d="{taper(pts, w, start, end)}" fill="{colour}"{extra}/>')

    def grad(self, pts, stops, vertical=True, opacity=None):
        """A soft gradient inside a contour. stops: [(offset, colour, opacity)]."""
        self.see(pts)
        gid = self.name("g")
        ends = 'x1="0" y1="0" x2="0" y2="1"' if vertical else 'x1="0" y1="0" x2="1" y2="0"'
        body = "".join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in stops)
        self.defs.append(f'<linearGradient id="{gid}" {ends}>{body}</linearGradient>')
        self.parts.append(f'<path d="{d_of(pts)}" fill="url(#{gid})"/>')

    def glow(self, x, y, rx, ry, colour=GLOW, strength=.5, grow=True):
        gid = self.name("r")
        self.defs.append(f'<radialGradient id="{gid}"><stop offset="0" stop-color="{colour}" stop-opacity="{strength}"/>'
                         f'<stop offset=".55" stop-color="{colour}" stop-opacity="{strength*.35:.2f}"/>'
                         f'<stop offset="1" stop-color="{colour}" stop-opacity="0"/></radialGradient>')
        if grow:
            self.see([(x - rx, y - ry), (x + rx, y + ry)])
        self.parts.append(f'<ellipse cx="{num(x)}" cy="{num(y)}" rx="{num(rx)}" ry="{num(ry)}" fill="url(#{gid})"/>')

    def enlarge(self, k):
        """Scale the whole drawing about its foot."""
        self.parts = [f'<g transform="scale({k})">'] + self.parts + ["</g>"]
        self.box = [v * k for v in self.box]

    def body(self):
        return (f'<defs>{"".join(self.defs)}</defs>' if self.defs else "") + "".join(self.parts)

    def bounds(self, pad=3):
        x0, y0, x1, y1 = self.box
        x0, y0 = int(x0 - pad), int(y0 - pad)
        return x0, y0, int(x1 + pad + 1) - x0, int(y1 + pad + 1) - y0

    def save(self, name, manifest):
        x, y, w, h = self.bounds()
        OUT.mkdir(parents=True, exist_ok=True)
        (OUT / f"{name}.svg").write_text(
            f'<svg {MARK} xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{x} {y} {w} {h}">{self.body()}</svg>\n',
            encoding="utf-8", newline="\n")
        manifest[name] = [x, y, w, h]


# ====================================================================== parts
def beam(a, x1, y1, x2, y2, thick=6, pal=WOOD):
    size = hypot(x2 - x1, y2 - y1) or 1
    nx, ny = -(y2 - y1) / size * thick * .5, (x2 - x1) / size * thick * .5
    pts = hew([(x1 + nx, y1 + ny), (x2 + nx * .85, y2 + ny * .85), (x2 - nx, y2 - ny), (x1 - nx * 1.12, y1 - ny * 1.12)], 1.0)
    a.shape(pts, pal[0], pal[1], (-.02, -.12), w=1.0)
    if size > 26:
        mx, my = x1 + (x2 - x1) * .3, y1 + (y2 - y1) * .3
        a.stroke([(mx, my), (mx + (x2 - x1) * .22, my + (y2 - y1) * .22)], pal[2], 1.0)


def stones(a, x0, x1, base, h=16, pal=STONE, seed=0):
    """A footing of fitted blocks, each a different width."""
    widths = [23, 31, 19, 27, 35, 21, 29]
    x, i = x0, seed
    while x < x1 - 8:
        wide = min(widths[i % len(widths)], x1 - x)
        tall = h * (1.0, .86, 1.12, .93)[i % 4]
        a.shape(hew([(x + 1, base - tall), (x + wide - 1, base - tall * (.9, 1.08)[i % 2]), (x + wide, base + (i % 3) - 1), (x, base + 1)], 1.4),
                pal[0] if i % 3 else "#b3a0a8", pal[1], (-.06, -.18), w=1.0)
        x += wide
        i += 1


def wall(a, x0, x1, top, base, pal=CREAM, side=0, lean=0.0, footing=True, marks=True):
    """A front face, with a shaded side face receding to the right when `side` is set."""
    if side:
        flank = hew([(x1 - 2, top + lean), (x1 + side, top - side * .42), (x1 + side - 3, base - side * .34), (x1 - 2, base)], 1.4)
        a.shape(flank, pal[1], pal[2], (-.04, -.05))
    face = hew([(x0 + 3, top), (x1, top + lean), (x1 + 1, base), (x0 - 2, base)], 2.4)
    a.shape(face, pal[0], pal[1], (-.02, -.05))
    a.grad(face, [(0, "#3b2050", .34), (.34, "#3b2050", 0), (.8, "#ffd89a", 0), (1, "#ffd89a", .16)])
    if marks:
        w, h = x1 - x0, base - top
        for u, v, run in ((.08, .3, 9), (.83, .22, 12), (.62, .74, 8), (.14, .66, 11), (.9, .58, 7), (.4, .14, 10)):
            px, py = x0 + w * u, top + h * v
            a.stroke([(px, py), (px + run * .5, py - 1.2), (px + run, py)], pal[2], 1.0, opacity=.8)
    if footing:
        stones(a, x0 - 4, x1 + 3, base + 1, seed=int(abs(x0)) % 5)
        if side:
            a.shape(hew([(x1 + 2, base - 14), (x1 + side, base - side * .34 - 13), (x1 + side - 1, base - side * .34 + 1), (x1 + 3, base + 2)], 1.2), STONE[1], STONE[2], w=1.0)


def shingles(a, pts, pal, rows, seed=0):
    """Scalloped courses inside a roof contour."""
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    step = (y1 - y0) / rows

    def draw():
        for r in range(1, rows + 1):
            y = y0 + step * r
            x = x0 - (r * 7 + seed * 5) % 17
            i = r + seed
            while x < x1:
                wide = (14, 18, 12, 21, 16)[i % 5]
                drop = (5.0, 6.5, 4.2, 5.6)[i % 4]
                lift = sin((x - x0) / max(1.0, x1 - x0) * pi) * step * .22
                if i % 7 == 2:
                    a.fill(spline([(x, y - step + lift), (x + wide, y - step + lift), (x + wide - 1, y + lift), (x + wide * .5, y + drop * .7 + lift), (x + 1, y + lift)], step=2), pal[1], .75)
                elif i % 11 == 5:
                    a.fill(spline([(x, y - step + lift), (x + wide, y - step + lift), (x + wide - 1, y + lift), (x + wide * .5, y + drop * .7 + lift), (x + 1, y + lift)], step=2), "#ffd9c0", .13)
                a.stroke([(x, y + lift - 1), (x + wide * .48, y + drop + lift), (x + wide, y + lift - 1.5)], pal[2], 1.25, .3, .3)
                x += wide
                i += 1

    a.within(pts, draw)


def roof(a, pts, pal=PLUM, rows=5, seed=0, smooth=True, trim=True, lift=(-.04, -.08)):
    """Any roof: contour points clockwise from the lower left, shingled and lit."""
    shape = spline(pts, step=3) if smooth else hew(pts, 2.2)
    a.shape(shape, pal[0], pal[1], lift, w=1.6)
    shingles(a, shape, pal, rows, seed)
    a.grad(shape, [(0, "#ffd0b0", .2), (.45, "#ffd0b0", 0), (1, "#24102c", .28)])
    return shape


def gable(a, cx, eave, half, rise, pal=PLUM, lean=0.0, over=14, rows=5, seed=0, face=None, sag=6):
    """A front gable: two curved slopes over a triangular wall."""
    apex = (cx + lean, eave - rise)
    if face:
        tri = hew([(cx - half, eave + 2), (apex[0], apex[1] + 12), (cx + half, eave + 2)], 1.5)
        a.shape(tri, face[0], face[1], (-.05, -.1))
        a.grad(tri, [(0, "#3b2050", .1), (.6, "#3b2050", .34), (1, "#3b2050", .05)])
    left = [(cx - half - over, eave + 9, 1), (cx - half * .55, eave - rise * .42 + sag), (apex[0] - 4, apex[1] - 2, 1), (apex[0] + 2, apex[1] + 17, 1),
            (cx - half * .5, eave - rise * .32 + sag), (cx - half - 2, eave + 17, 1)]
    right = [(apex[0] - 2, apex[1] + 2, 1), (apex[0] + 3, apex[1] - 5, 1), (cx + half * .56, eave - rise * .4 + sag), (cx + half + over, eave + 6, 1),
             (cx + half + 2, eave + 15, 1), (cx + half * .48, eave - rise * .3 + sag)]
    roof(a, left, pal, rows, seed)
    roof(a, right, pal, rows, seed + 2)
    a.stroke([(apex[0] - 6, apex[1] - 1), (apex[0] + 1, apex[1] - 9), (apex[0] + 7, apex[1] - 2)], INK, 3.2, .5, .5)


def hip(a, x0, x1, eave, rise, pal=PLUM, side=0, rows=4, seed=0, crest=True, inset=.18, sag=7):
    """A long roof seen from the front: eave wide, ridge narrower and a little off centre."""
    w = x1 - x0
    l, r = x0 + w * inset, x1 - w * inset * .7 + side * .7
    pts = [(x0 - 15, eave + 8, 1), (x0 + w * .06, eave - rise * .55), (l, eave - rise, 1), ((l + r) * .5, eave - rise + sag), (r, eave - rise - 5, 1),
           (x1 + side * .9, eave - rise * .5 - side * .25), (x1 + side + 15, eave - side * .42 + 6, 1), (x1 + 8, eave + 9, 1), ((x0 + x1) * .5, eave + 15)]
    roof(a, pts, pal, rows, seed)
    if crest:
        a.stroke([(l - 3, eave - rise), ((l + r) * .5, eave - rise + sag - 1), (r + 3, eave - rise - 6)], INK, 4.6, .8, .8)
        a.stroke([(l, eave - rise - 1), ((l + r) * .5, eave - rise + sag - 2.4), (r, eave - rise - 7)], pal[0], 2.0, .8, .8)


def cone(a, cx, base, half, rise, pal=PLUM, bend=10, rows=6, seed=0, finial=True):
    """A turret cap with a tip that droops to one side."""
    tip = (cx + bend, base - rise)
    pts = [(cx - half - 9, base + 3, 1), (cx - half * .52, base - rise * .3), (cx - half * .16 + bend * .3, base - rise * .72), (tip[0], tip[1], 1),
           (cx + half * .24 + bend * .5, base - rise * .68), (cx + half * .56, base - rise * .28), (cx + half + 11, base + 1, 1),
           (cx + half * .3, base + 10), (cx - half * .42, base + 9)]
    roof(a, pts, pal, rows, seed, lift=(-.14, -.03))
    if finial:
        a.stroke([(tip[0] - 1, tip[1] + 2), (tip[0] + 2, tip[1] - 9), (tip[0] + 9, tip[1] - 13)], INK, 3.0, .9, .3)
        a.shape(oval(tip[0] + 10, tip[1] - 14, 3.4, 3.4), GOLD[0], GOLD[1], w=1.0)


def window(a, cx, cy, w, h, kind="arch", lit=True, lean=0.0, sill=True, frame=WOOD, halo=True, shutters=None):
    """A hand-fitted window; lit panes glow and spill a little light."""
    base = cy + h * .5
    if lit and halo:
        a.glow(cx, cy, w * 1.55, h * 1.25, GLOW, .42)
    if shutters:
        for side, run in ((-1, .46), (1, .4)):
            x = cx + side * (w * .5 + w * run * .5 + 2)
            a.shape(hew([(x - w * run * .5, cy - h * .36), (x + w * run * .5, cy - h * .42), (x + w * run * .5 - 1, base - 2), (x - w * run * .5 + 1, base + 1)], 1), shutters[0], shutters[1], w=1.0)
            for v in (-.12, .14):
                a.stroke([(x - w * run * .34, cy + h * v), (x + w * run * .34, cy + h * v - 1.5)], shutters[2], 1.2)
    if kind == "round":
        outer = oval(cx, cy, w * .5 + 3.5, h * .5 + 3.5)
        glass = oval(cx + .6, cy + .4, w * .5 - .5, h * .5 - .8, turn=.3)
    elif kind == "square":
        outer = hew([(cx - w * .5 - 3, cy - h * .5 - 2 + lean), (cx + w * .5 + 3, cy - h * .5 - 4), (cx + w * .5 + 2, base + 2), (cx - w * .5 - 2, base + 3)], 1.4)
        glass = hew([(cx - w * .5 + 1, cy - h * .5 + 2 + lean), (cx + w * .5 - 1, cy - h * .5), (cx + w * .5 - 2, base - 2), (cx - w * .5 + 1.5, base - 1)], 1)
    else:
        outer = arch(cx, base + 3, w + 8, h + 8, lean)
        glass = arch(cx + .4, base - 1, w - .5, h - 1, lean)
    a.shape(outer, frame[0], frame[1], w=1.2)
    if lit:
        a.shape(glass, GLOW, "#eea24e", (-.12, -.16), w=.8)
        a.grad(glass, [(0, GLOW_HOT, .1), (.55, GLOW_HOT, .75), (1, "#f0944a", .35)])
    else:
        a.shape(glass, "#57486a", "#3e3152", (-.14, -.1), w=.8)
        a.stroke([(cx - w * .3, cy - h * .05), (cx - w * .08, cy - h * .3)], "#8d7ea2", 1.6, opacity=.8)
    bar = frame[1]
    if kind == "round":
        a.stroke([(cx - w * .5, cy + 1), (cx, cy - 1), (cx + w * .5, cy)], bar, 2.0, .8, .8)
        a.stroke([(cx - 1, cy - h * .5), (cx + 1, cy), (cx, cy + h * .5)], bar, 2.0, .8, .8)
    else:
        a.stroke([(cx + lean * .6 - .5, cy - h * .5), (cx + 1, cy), (cx, base - 1)], bar, 1.9, .8, .8)
        a.stroke([(cx - w * .5, cy + h * .05), (cx, cy + h * .02), (cx + w * .5, cy + h * .06)], bar, 1.9, .8, .8)
    if kind == "boarded":
        beam(a, cx - w * .62, cy - h * .18, cx + w * .6, cy + h * .12, 5.5)
        beam(a, cx - w * .56, cy + h * .24, cx + w * .62, cy - h * .06, 5)
    if sill:
        beam(a, cx - w * .5 - 7, base + 5, cx + w * .5 + 6, base + 3.6, 5.6, ("#a46d52", "#7c4b40", "#5a3332"))


def door(a, cx, base, w, h, pal=WOOD, lit=False, kind="arch", step=True, frame=STONE):
    if kind == "square":
        outer = hew([(cx - w * .5 - 6, base), (cx - w * .5 - 5, base - h - 6), (cx + w * .5 + 6, base - h - 8), (cx + w * .5 + 5, base)], 1.4)
        inner = hew([(cx - w * .5, base), (cx - w * .5 + 1, base - h), (cx + w * .5, base - h - 1.5), (cx + w * .5 - .5, base)], 1)
    else:
        outer = arch(cx, base + 1, w + 13, h + 8, 1)
        inner = arch(cx, base, w, h, 1)
    a.shape(outer, frame[0], frame[1], w=1.3)
    if lit:
        a.glow(cx, base - h * .4, w * 1.5, h * 1.0, GLOW, .55)
        a.shape(inner, GLOW, "#e7963f", (-.14, -.1), w=1.0)
        a.grad(inner, [(0, "#8a3c30", .3), (.5, GLOW_HOT, .85), (1, "#f6a44c", .5)])
    else:
        a.shape(inner, pal[0], pal[1], (-.2, -.04), w=1.0)
        for u, tip in ((-.22, -.02), (.04, .02), (.27, -.01)):
            a.stroke([(cx + w * u, base - 2), (cx + w * (u + tip), base - h * .45), (cx + w * u, base - h * .82)], pal[2], 1.2)
        for v in (.24, .68):
            a.stroke([(cx - w * .46, base - h * v), (cx + w * .1, base - h * v - 1.5)], "#4a3a48", 3.0, .8, .4)
        a.shape(oval(cx + w * .24, base - h * .44, 2.6, 2.8), GOLD[0], GOLD[1], w=.9)
    if step:
        a.shape(hew([(cx - w * .5 - 11, base - 1), (cx + w * .5 + 10, base - 2.5), (cx + w * .5 + 16, base + 7), (cx - w * .5 - 15, base + 8)], 1.2), STONE[0], STONE[1], (-.03, -.3), w=1.1)


def chimney(a, x, base, w, h, lean=4.0, pal=CLAY, pot=True):
    pts = hew([(x - w * .5, base), (x - w * .42 + lean, base - h), (x + w * .5 + lean * 1.2, base - h - 3), (x + w * .46, base - 2)], 2)
    a.shape(pts, pal[0], pal[1], (-.14, -.04))
    for i in range(1, int(h / 13)):
        y = base - i * 13
        u = i * 13 / h
        a.stroke([(x - w * .36 + lean * u, y), (x + w * .1 + lean * u, y - 1.6)], pal[2], 1.2)
    if pot:
        a.shape(hew([(x - w * .66 + lean, base - h + 2), (x - w * .6 + lean, base - h - 8), (x + w * .72 + lean, base - h - 11), (x + w * .7 + lean, base - h - 1)], 1.2), STONE[0], STONE[1], (-.04, -.2))


def awning(a, x0, x1, y, drop, c1=BANNER_WINE, c2=CREAM, stripes=7, depth=15):
    """A striped cloth roof with a scalloped hem."""
    w = x1 - x0
    for i in range(stripes):
        u0, u1 = i / stripes, (i + 1) / stripes
        pal = c1 if i % 2 == 0 else c2
        top = [(x0 + 12 + (w - 24) * u0, y - drop + (i % 3) * .8), (x0 + 12 + (w - 24) * u1, y - drop + ((i + 1) % 3) * .8)]
        bot = [(x0 + w * u1, y), (x0 + w * u0, y + (i % 2))]
        a.shape(hew(top + bot, 1.2), pal[0], pal[1], (0, -.14), w=1.0)
        a.shape(spline([(x0 + w * u0, y - 1, 1), (x0 + w * u1, y - 1, 1), (x0 + w * (u0 + u1) * .5 + 1, y + depth - (i % 3) * 2)], step=2), pal[0], pal[1], (-.06, -.16), w=1.0)


def banner(a, x, y, w, h, pal=BANNER_PLUM, emblem="star", pole=True):
    if pole:
        beam(a, x - w * .72, y - 2, x + w * .72, y - 5, 4.6)
    pts = spline([(x - w * .5, y, 1), (x + w * .5, y - 2, 1), (x + w * .46, y + h * .5), (x + w * .52, y + h, 1), (x + w * .04, y + h * .84, 1),
                  (x - w * .48, y + h * .97, 1), (x - w * .43, y + h * .46)], step=3)
    a.shape(pts, pal[0], pal[1], (-.2, -.02))
    a.stroke([(x - w * .32, y + 6), (x - w * .28, y + h * .5), (x - w * .34, y + h * .84)], GOLD[1], 1.3)
    a.stroke([(x + w * .34, y + 5), (x + w * .3, y + h * .5), (x + w * .36, y + h * .84)], GOLD[1], 1.3)
    icon(a, x, y + h * .4, w * .3, emblem, GOLD)


def icon(a, x, y, s, kind, pal=GOLD):
    """Small painted emblems for signs and banners."""
    def put(pts, smooth=True):
        p = [(x + u * s, y + v * s) for u, v in pts]
        a.shape(spline(p, step=1.5) if smooth else hew(p, .6, 4), pal[0], pal[1], (-.16, -.16), w=.9)

    def line(pts, c=pal[0], w=.26):
        a.stroke([(x + u * s, y + v * s) for u, v in pts], c, s * w, .6, .6)

    if kind == "star":
        put([(0, -1.1), (.28, -.3), (1.05, -.25), (.45, .24), (.66, 1.0), (0, .55), (-.7, .95), (-.44, .2), (-1.02, -.3), (-.27, -.3)], False)
    elif kind == "bag":
        put([(-.3, -.6), (.3, -.62), (.2, -.3), (.82, .3), (.7, .95), (0, 1.08), (-.72, .92), (-.85, .28), (-.2, -.3)])
        line([(-.36, -.34), (.34, -.36)], INK, .18)
    elif kind == "hammer":
        line([(-.7, .85), (0, .05), (.45, -.4)], pal[0], .34)
        put([(.0, -.86), (.42, -1.02), (1.02, -.36), (.72, -.02), (.5, -.2)], False)
        line([(.7, .85), (-.4, -.4)], pal[1], .3)
    elif kind == "book":
        put([(-1.0, -.55), (-.1, -.35), (0, .75), (-.95, .5)], False)
        put([(.06, -.35), (.98, -.6), (.94, .46), (0, .75)], False)
    elif kind == "mug":
        put([(-.62, -.6), (.42, -.66), (.34, .9), (-.54, .94)], False)
        line([(.44, -.3), (.92, -.2), (.9, .34), (.38, .46)])
        put([(-.7, -.62), (-.34, -1.0), (.06, -.82), (.34, -1.04), (.52, -.66), (0, -.54)])
    elif kind == "hanger":
        line([(0, -.2), (.02, -.6), (.3, -.8), (.36, -.5)], pal[0], .2)
        line([(-1.0, .5), (0, -.2), (1.0, .46), (-1.0, .5)], pal[0], .24)
    elif kind == "flask":
        put([(-.22, -.95), (.24, -.98), (.2, -.3), (.82, .74), (.56, 1.0), (-.58, .98), (-.82, .7), (-.2, -.3)])
    elif kind == "eye":
        line([(-1.0, .06), (-.4, -.5), (.3, -.54), (1.0, -.02)], pal[0], .24)
        line([(-1.0, .06), (-.3, .5), (.4, .46), (1.0, -.02)], pal[0], .24)
        put([(-.26, -.1), (0, -.36), (.3, -.08), (.04, .24)])
    elif kind == "home":
        put([(-.95, .0), (-.05, -.9), (.98, -.05), (.62, .0), (.6, .85), (-.6, .88), (-.62, .02)], False)
    elif kind == "hall":
        put([(-1.0, -.35), (0, -.95), (1.0, -.4)], False)
        for u in (-.65, 0, .65):
            line([(u, -.2), (u + .03, .72)], pal[0], .3)
        line([(-1.0, .86), (1.0, .82)], pal[0], .3)


def hanging_sign(a, x, y, kind, w=34, arm=20):
    """A bracket and a swinging board (drawn still; the game may add a swinging copy)."""
    beam(a, x - arm, y - w * .62, x + 6, y - w * .66, 5)
    for u in (-.24, .26):
        a.stroke([(x + w * u, y - w * .64), (x + w * u * .9, y - w * .42)], INK, 2.0, .9, .9)
    a.shape(spline([(x - w * .52, y - w * .4), (x - w * .06, y - w * .5), (x + w * .5, y - w * .42), (x + w * .56, y + w * .08), (x + w * .44, y + w * .44),
                    (x - w * .02, y + w * .5), (x - w * .5, y + w * .42), (x - w * .58, y)], step=2), WOOD[0], WOOD[1])
    icon(a, x, y + 1, w * .28, kind)


def lantern(a, x, y, s=1.0, halo=True):
    if halo:
        a.glow(x, y + 4 * s, 30 * s, 30 * s, GLOW, .55)
    a.shape(hew([(x - 6 * s, y - 3 * s), (x + 6 * s, y - 4 * s), (x + 5 * s, y + 11 * s), (x - 4.6 * s, y + 12 * s)], .8, 4), GLOW, "#e8983c", (-.2, -.1), w=1.1)
    a.shape(hew([(x - 9 * s, y - 2.6 * s), (x - 1 * s, y - 10 * s), (x + 9 * s, y - 4 * s)], .8, 4), PLUM[1], PLUM[2], w=1.0)
    a.stroke([(x, y - 2 * s), (x + .6 * s, y + 11 * s)], "#8a4a2c", 1.4 * s)


def vine(a, pts, pal=LEAF, size=6.0, every=1):
    line = spline(pts, False, step=size * 1.5)
    a.stroke(pts, pal[2], 1.8, .9, .3)
    for i, (x, y) in enumerate(line[::every]):
        turn = (i * 2.4) % (2 * pi)
        dx, dy = cos(turn) * size * .7, sin(turn) * size * .5
        a.shape(spline([(x, y, 1), (x + dx * .4 - dy * .5, y + dy * .4 + dx * .4), (x + dx * 1.5, y + dy * 1.5, 1), (x + dx * .5 + dy * .5, y + dy * .5 - dx * .4)], step=1.5),
                pal[0] if i % 3 else pal[1], w=.7)


def shrub(a, x, y, rx, ry, pal=LEAF, flowers=None, seed=0):
    forms = ([1.0, .9, 1.08, .92, 1.04, .9, 1.02, .97], [.92, 1.06, .9, 1.02, 1.1, .94, .98, 1.0], [1.06, .94, 1.02, 1.1, .92, .96, .9, 1.04])
    a.shape(crown(x, y - ry, rx, ry, forms[seed % 3], min(rx, ry) * .24), pal[0], pal[1], (-.1, -.18), w=1.2)
    for i, (u, v) in enumerate(((-.5, -.3), (-.16, -.62), (.3, -.34), (.02, .02), (.5, .18), (-.4, .26))):
        px, py = x + u * rx, y - ry + v * ry
        if flowers and i % 2 == 0:
            a.shape(oval(px, py, 3.4, 3.0), flowers, w=.7)
            a.fill(oval(px, py, 1.2, 1.1), GOLD[0])
        else:
            a.stroke([(px - 4, py - 2), (px, py + 1.6), (px + 5, py - 3)], pal[2], 1.3)


def planter(a, x, y, w, flowers="#d98aa0"):
    shrub(a, x, y - 8, w * .52, 11, LEAF, flowers, int(x) % 3)
    a.shape(hew([(x - w * .5, y - 13), (x + w * .5, y - 15), (x + w * .44, y), (x - w * .45, y + 1)], 1.2), WOOD[0], WOOD[1], (-.03, -.2))
    a.stroke([(x - w * .4, y - 7), (x + w * .38, y - 8.5)], WOOD[2], 1.2)


def barrel(a, x, y, s=1.0):
    pts = spline([(x - 11 * s, y - 26 * s), (x, y - 29 * s), (x + 11 * s, y - 27 * s), (x + 14 * s, y - 13 * s), (x + 11 * s, y, 1), (x - 11 * s, y + s, 1), (x - 14 * s, y - 13 * s)], step=2)
    a.shape(pts, WOOD[0], WOOD[1], (-.18, -.04))
    for v in (-.2, -.72):
        a.stroke([(x - 13 * s, y + 29 * s * v), (x, y + 29 * s * v + 3 * s), (x + 13 * s, y + 29 * s * v - s)], "#4a3a48", 2.8 * s, .7, .7)
    a.shape(oval(x, y - 27 * s, 10 * s, 3.4 * s), "#a06a4c", "#7c4a3c", w=.9)


def crate(a, x, y, s=1.0, lean=0.0):
    a.shape(hew([(x - 14 * s, y - 24 * s + lean), (x + 14 * s, y - 25 * s), (x + 13 * s, y), (x - 13 * s, y + s)], 1.2), "#a5704e", "#7e4e3e", (-.06, -.1))
    a.shape(hew([(x - 14 * s, y - 24 * s + lean), (x - 7 * s, y - 33 * s), (x + 20 * s, y - 34 * s), (x + 14 * s, y - 25 * s)], 1), "#bd8a60", "#9a6a4c", w=1.0)
    a.stroke([(x - 10 * s, y - 20 * s), (x + 9 * s, y - 5 * s)], WOOD[2], 2.2 * s)
    a.stroke([(x - 11 * s, y - 4 * s), (x + 11 * s, y - 6 * s)], WOOD[2], 1.4 * s)


def gear(a, x, y, r, pal=GOLD, teeth=9):
    pts = []
    for i in range(teeth):
        for u, k in ((0, 1.0), (.3, 1.3), (.55, 1.26), (.8, .98)):
            t = (i + u) / teeth * 2 * pi
            pts.append((x + cos(t) * r * k, y + sin(t) * r * k * .96))
    a.shape(spline(pts, step=2), pal[0], pal[1], (-.14, -.14), w=1.1)
    a.shape(oval(x, y, r * .42, r * .4), pal[2], w=1.0)
