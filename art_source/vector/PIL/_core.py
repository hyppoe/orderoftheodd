"""A stand-in for the few Pillow calls the original art scripts make.

The first illustrations were drawn with Pillow straight into small bitmaps. This
records the very same strokes and writes them out as SVG instead, so the game can
rasterise them at whatever size the window needs. Run art_source/vectorize.py.
Only `assets/...` saves are written; study sheets and scratch output are skipped.
"""
import json
from math import cos, hypot, pi, sin
from pathlib import Path

# Corner rounding in image pixels: eases hand-placed points without moving them far.
CORNER = 4.0


def colour(value):
    """(css, alpha) for the colour forms the scripts use."""
    if value is None:
        return None
    if isinstance(value, int):
        return "#%02x%02x%02x" % (value, value, value), 1.0
    if isinstance(value, str):
        return value, 1.0
    r, g, b = value[:3]
    a = value[3] / 255 if len(value) > 3 else 1.0
    return "#%02x%02x%02x" % (r, g, b), a


def rgba(value):
    css, a = colour(value)
    return (int(css[1:3], 16), int(css[3:5], 16), int(css[5:7], 16), round(a * 255))


def points(xy):
    xy = list(xy)
    if xy and isinstance(xy[0], (int, float)):
        xy = list(zip(xy[0::2], xy[1::2]))
    return [(float(x), float(y)) for x, y in xy]


def num(v):
    return ("%.2f" % v).rstrip("0").rstrip(".")


def smooth(pts):
    """Closed path with every corner eased by a short quadratic."""
    if len(pts) > 2 and pts[0] == pts[-1]:
        pts = pts[:-1]
    n = len(pts)
    if n < 3:
        return "M" + " L".join(num(x) + " " + num(y) for x, y in pts) + "Z"
    out = []
    for i, (x, y) in enumerate(pts):
        (px, py), (nx, ny) = pts[i - 1], pts[(i + 1) % n]
        before, after = hypot(x - px, y - py) or 1, hypot(nx - x, ny - y) or 1
        a = min(CORNER, before * .4) / before
        b = min(CORNER, after * .4) / after
        out.append(("M" if i == 0 else "L") + f"{num(x+(px-x)*a)} {num(y+(py-y)*a)}")
        out.append(f"Q{num(x)} {num(y)} {num(x+(nx-x)*b)} {num(y+(ny-y)*b)}")
    return "".join(out) + "Z"


class Item:
    def __init__(self, kind, **data):
        self.kind = kind
        self.__dict__.update(data)


class Mask:
    def __init__(self, image, grow=0.0):
        self.image, self.grow = image, grow

    def filter(self, kind):
        return Mask(self.image, self.grow + (kind.size - 1) / 2)


class Picture:
    def __init__(self, mode, size, color=None):
        self.mode, self.size = mode, (int(size[0]), int(size[1]))
        self.items = []
        self.raster = False
        if color is not None and mode != "L":
            self.items.append(Item("bg", fill=colour(color)))

    @property
    def width(self):
        return self.size[0]

    @property
    def height(self):
        return self.size[1]

    # -- compositing -------------------------------------------------------
    def getchannel(self, _name):
        return Mask(self)

    def filter(self, kind):
        return Mask(self).filter(kind)

    def putalpha(self, mask):
        base = next((i.fill for i in self.items if i.kind == "bg"), ("#000000", 1))
        self.items = [Item("silhouette", image=mask.image, fill=base, grow=mask.grow, at=(0, 0))]

    def alpha_composite(self, other, dest=(0, 0)):
        self.items.append(Item("group", image=other, at=dest))

    def paste(self, source, box=(0, 0), mask=None):
        at = (box[0], box[1]) if box else (0, 0)
        if isinstance(source, Picture):
            self.items.append(Item("group", image=source, at=at))
        else:
            stencil = mask if isinstance(mask, Mask) else Mask(mask)
            self.items.append(Item("silhouette", image=stencil.image, fill=colour(source), grow=stencil.grow, at=at))

    def putpixel(self, _xy, _value):
        self.raster = True

    # -- queries -----------------------------------------------------------
    def getpixel(self, xy):
        hit = find(self, xy[0], xy[1])
        return rgba(hit) if hit else (0, 0, 0, 0)

    def resize(self, size, _mode=None):
        out = Picture(self.mode, size)
        out.raster = True
        return out

    # -- output ------------------------------------------------------------
    def svg(self):
        defs = []
        body = render(self, defs, None, 0.0)
        w, h = self.size
        head = f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" stroke-linecap="round" stroke-linejoin="round">'
        return head + (f'<defs>{"".join(defs)}</defs>' if defs else "") + body + "</svg>\n"

    def save(self, target):
        target = Path(target)
        if "assets" not in target.parts or self.raster:
            return
        if target.stem == "region":
            # Too large for any one texture: the game builds it as a mesh instead.
            shapes = []
            flatten(self, shapes)
            Path("resources/region/ground.json").write_text(json.dumps(shapes, separators=(",", ":")), encoding="utf-8")
            return
        target.with_suffix(".svg").write_text(self.svg(), encoding="utf-8")


def new(mode, size, color=None):
    return Picture(mode, size, color)


def inside(pts, x, y):
    hit = False
    for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]):
        if (ay > y) != (by > y) and x < ax + (y - ay) * (bx - ax) / (by - ay):
            hit = not hit
    return hit


def find(image, x, y):
    for item in reversed(image.items):
        k = item.kind
        if k == "bg":
            return item.fill[0]
        if k == "group":
            got = find(item.image, x - item.at[0], y - item.at[1])
            if got:
                return got
        elif k == "silhouette":
            if find(item.image, x - item.at[0], y - item.at[1]):
                return item.fill[0]
        elif k == "poly" and item.fill and inside(item.pts, x, y):
            return item.fill[0]
        elif k == "ellipse" and item.fill:
            x0, y0, x1, y1 = item.box
            rx, ry = max(.5, (x1 - x0) / 2), max(.5, (y1 - y0) / 2)
            if ((x - x0 - rx) / rx) ** 2 + ((y - y0 - ry) / ry) ** 2 <= 1:
                return item.fill[0]
    return None


def paint(attr, value):
    if value is None:
        return f'{attr}="none"'
    css, a = value
    return f'{attr}="{css}"' + (f' {attr}-opacity="{a:.2f}"' if a < 1 else "")


def shape(item, fill, stroke, width):
    attrs = f'{paint("fill", fill)} {paint("stroke", stroke if width else None)}' + (f' stroke-width="{num(width)}"' if width else "")
    if item.kind == "poly":
        return f'<path d="{smooth(item.pts)}" {attrs}/>'
    if item.kind == "ellipse":
        x0, y0, x1, y1 = item.box
        inset = item.width / 2 if item.outline and not item.grown else 0
        return (f'<ellipse cx="{num((x0+x1)/2)}" cy="{num((y0+y1)/2)}" rx="{num(max(.4,(x1-x0)/2+.5-inset))}" '
                f'ry="{num(max(.4,(y1-y0)/2+.5-inset))}" {attrs}/>')
    d = "M" + " L".join(num(x) + " " + num(y) for x, y in item.pts)
    return f'<path d="{d}" {attrs}/>'


def render(image, defs, tint, grow):
    """SVG for an image; with a tint, its silhouette grown by `grow` pixels."""
    out = []
    for item in image.items:
        k = item.kind
        if k == "bg":
            fill = tint or item.fill
            out.append(f'<rect width="{image.size[0]}" height="{image.size[1]}" {paint("fill", fill)}/>')
        elif k in ("group", "silhouette"):
            if k == "group":
                inner = render(item.image, defs, tint, grow)
            else:
                inner = render(item.image, defs, tint or item.fill, grow + item.grow)
            x, y = item.at
            out.append(f'<g transform="translate({num(x)} {num(y)})">{inner}</g>' if x or y else inner)
        elif k == "erase":
            # Pillow overwrote pixels with a clear colour: cut the hole from everything below.
            name = f"cut{len(defs)}"
            w, h = image.size
            hole = shape(item.cut, ("#000000", 1), None, 0)
            defs.append(f'<mask id="{name}" maskUnits="userSpaceOnUse" x="0" y="0" width="{w}" height="{h}">'
                        f'<rect width="{w}" height="{h}" fill="#ffffff"/>{hole}</mask>')
            out = [f'<g mask="url(#{name})">{"".join(out)}</g>']
        else:
            item.grown = grow > 0
            if k == "line":
                out.append(shape(item, None, tint or item.stroke, item.width + grow * 2))
            elif tint:
                out.append(shape(item, tint if item.fill else None, tint, (item.width if item.outline else 0) + grow * 2))
            else:
                out.append(shape(item, item.fill, item.outline, item.width if item.outline else 0))
    return "".join(out)


class Draw:
    def __init__(self, image):
        self.image = image

    def _add(self, item):
        if item.kind != "line" and item.fill and item.fill[1] == 0:
            cut = Item(item.kind, **{k: v for k, v in item.__dict__.items() if k != "kind"})
            cut.outline, cut.grown = None, False
            self.image.items.append(Item("erase", cut=cut))
            item.fill = None
            if not item.outline:
                return
        self.image.items.append(item)

    def polygon(self, xy, fill=None, outline=None, width=1):
        self._add(Item("poly", pts=points(xy), fill=colour(fill), outline=colour(outline) if width else None, width=width))

    def ellipse(self, box, fill=None, outline=None, width=1):
        self._add(Item("ellipse", box=tuple(box), fill=colour(fill), outline=colour(outline) if width else None, width=width))

    def rectangle(self, box, fill=None, outline=None, width=1):
        x0, y0, x1, y1 = box
        inset = width / 2 if outline is not None and width else 0
        self.polygon([(x0 + inset, y0 + inset), (x1 + 1 - inset, y0 + inset), (x1 + 1 - inset, y1 + 1 - inset),
                      (x0 + inset, y1 + 1 - inset)], fill, outline, width)

    def line(self, xy, fill=None, width=0, joint=None):
        self.image.items.append(Item("line", pts=points(xy), stroke=colour(fill), width=max(1, width)))


def eased(pts, steps=4):
    """The points of smooth(): the same eased corners, sampled."""
    if len(pts) > 2 and pts[0] == pts[-1]:
        pts = pts[:-1]
    out = []
    n = len(pts)
    for i, (x, y) in enumerate(pts):
        (px, py), (nx, ny) = pts[i - 1], pts[(i + 1) % n]
        before, after = hypot(x - px, y - py) or 1, hypot(nx - x, ny - y) or 1
        a, b = min(CORNER, before * .4) / before, min(CORNER, after * .4) / after
        start, end = (x + (px - x) * a, y + (py - y) * a), (x + (nx - x) * b, y + (ny - y) * b)
        for s in range(steps):
            u = s / (steps - 1)
            out.append(((1-u)**2*start[0] + 2*(1-u)*u*x + u*u*end[0], (1-u)**2*start[1] + 2*(1-u)*u*y + u*u*end[1]))
    return out


def flatten(image, out):
    """Painter's-order list of [colour, width or 0 for fills, [x, y, ...]]."""
    def add(css, width, pts):
        flat = []
        for x, y in pts:
            flat += [round(x, 1), round(y, 1)]
        out.append([css, width, flat])
    for item in image.items:
        if item.kind == "bg":
            w, h = image.size
            add(item.fill[0], 0, [(0, 0), (w, 0), (w, h), (0, h)])
        elif item.kind == "line":
            add(item.stroke[0], round(item.width, 1), item.pts)
        elif item.kind in ("poly", "ellipse"):
            if item.kind == "poly":
                pts = eased(item.pts)
            else:
                x0, y0, x1, y1 = item.box
                pts = [((x0+x1)/2 + (x1-x0)/2*cos(i*pi/12), (y0+y1)/2 + (y1-y0)/2*sin(i*pi/12)) for i in range(24)]
            if item.fill:
                add(item.fill[0], 0, pts)
            if item.outline and item.width:
                add(item.outline[0], round(item.width, 1), pts + pts[:1])
