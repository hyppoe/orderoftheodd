"""Brush inking shared by all vector art.

A line here is never a uniform stroke: the outline of a shape is a filled
silhouette that stays fine on the lit (upper left) side and gathers weight
underneath, the way a brush pen is leaned on. Interior lines taper to points.

Run as a script, it re-inks every generated SVG under assets/ that still carries
uniform strokes (characters, effects, icons, rooms):
    python art_source/inkline.py
"""
import re
import sys
from math import atan2, cos, hypot, pi, sin
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIGHT = (0.45, 0.89)     # Direction the weight gathers: down and a little right.
MARK = 'data-inked="1"'


def num(v):
    return ("%.1f" % v).rstrip("0").rstrip(".")


def d_of(pts, closed=True):
    return "M" + "L".join(num(x) + " " + num(y) for x, y in pts) + ("Z" if closed else "")


# ------------------------------------------------------------------ geometry
def area(pts):
    return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1])) / 2


def lengths(pts, closed):
    out = [0.0]
    for a, b in zip(pts, pts[1:] + (pts[:1] if closed else [])):
        out.append(out[-1] + hypot(b[0] - a[0], b[1] - a[1]))
    return out


def outline(pts, w, seed=0.0):
    """The silhouette of `pts` pushed outward by a weighted brush of width w."""
    n = len(pts)
    turn = 1.0 if area(pts) > 0 else -1.0
    run = lengths(pts, True)
    total = run[-1] or 1.0
    out = []
    for i, (x, y) in enumerate(pts):
        ax, ay = pts[i - 1]
        bx, by = pts[(i + 1) % n]
        tx, ty = bx - ax, by - ay
        size = hypot(tx, ty) or 1.0
        nx, ny = ty / size * turn, -tx / size * turn
        weight = .5 + .5 * (nx * LIGHT[0] + ny * LIGHT[1])
        # One slow swell or two around each shape, as a hand's pressure changes.
        swell = 1.0 + .22 * sin(run[i] / total * 2 * pi * 2 + seed)
        push = w * (.14 + .72 * weight) * swell
        out.append((x + nx * push, y + ny * push))
    return out


def taper(pts, w, start=.25, end=.12):
    """A filled brush stroke along an open line: fine at the tips, full between."""
    if len(pts) < 2:
        return ""
    run = lengths(pts, False)
    total = run[-1] or 1.0
    left, right = [], []
    for i, (x, y) in enumerate(pts):
        a = pts[max(0, i - 1)]
        b = pts[min(len(pts) - 1, i + 1)]
        tx, ty = b[0] - a[0], b[1] - a[1]
        size = hypot(tx, ty) or 1.0
        u = run[i] / total
        floor = start + (end - start) * u
        half = w * .5 * (floor + (1 - floor) * sin(pi * min(.96, max(.04, u))) ** .7)
        left.append((x - ty / size * half, y + tx / size * half))
        right.append((x + ty / size * half, y - tx / size * half))
    return d_of(left + right[::-1])


# ------------------------------------------------------------- path reading
TOKEN = re.compile(r"[A-Za-z]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?")


def bez(points, steps):
    out = []
    for s in range(1, steps + 1):
        u = s / steps
        row = list(points)
        while len(row) > 1:
            row = [((1 - u) * a[0] + u * b[0], (1 - u) * a[1] + u * b[1]) for a, b in zip(row, row[1:])]
        out.append(row[0])
    return out


def steps_for(points):
    reach = sum(hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(points, points[1:]))
    return max(2, min(16, int(reach / 3) + 2))


def subpaths(d):
    """[(points, closed)] for the path commands the generators use, or None."""
    tokens = TOKEN.findall(d)
    i, cmd, x, y = 0, "", 0.0, 0.0
    result, pts, last = [], [], None
    count = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "Q": 4, "T": 2}
    while i < len(tokens):
        if tokens[i].isalpha():
            cmd = tokens[i]
            i += 1
            if cmd in "Zz":
                if pts:
                    result.append((pts, True))
                    x, y = pts[0]
                    pts = []
                continue
        key = cmd.upper()
        if key not in count:
            return None
        raw = tokens[i:i + count[key]]
        if len(raw) < count[key] or any(t.isalpha() for t in raw):
            return None
        args = [float(t) for t in raw]
        i += count[key]
        ox, oy = (x, y) if cmd.islower() else (0.0, 0.0)
        if key == "M":
            if pts:
                result.append((pts, False))
            x, y = args[0] + ox, args[1] + oy
            pts = [(x, y)]
            cmd = "l" if cmd == "m" else "L"
            last = None
            continue
        if not pts:
            pts = [(x, y)]
        if key == "H":
            x = args[0] + (x if cmd == "h" else 0)
            pts.append((x, y))
        elif key == "V":
            y = args[0] + (y if cmd == "v" else 0)
            pts.append((x, y))
        elif key == "L":
            x, y = args[0] + ox, args[1] + oy
            pts.append((x, y))
        else:
            if key == "T":
                ctrl = [(2 * x - last[0], 2 * y - last[1]) if last else (x, y), (args[0] + ox, args[1] + oy)]
            else:
                ctrl = [(args[k] + ox, args[k + 1] + oy) for k in range(0, len(args), 2)]
            chain = [(x, y)] + ctrl
            pts += bez(chain, steps_for(chain))
            x, y = ctrl[-1]
            last = ctrl[-2] if key in "QT" else None
            continue
        last = None
    if pts:
        result.append((pts, False))
    return result


def clean(pts):
    out = []
    for p in pts:
        if not out or hypot(p[0] - out[-1][0], p[1] - out[-1][1]) > .35:
            out.append(p)
    if len(out) > 2 and hypot(out[0][0] - out[-1][0], out[0][1] - out[-1][1]) <= .35:
        out.pop()
    return out


# ---------------------------------------------------------------- re-inking
ELEMENT = re.compile(r"<(path|ellipse|circle)\b([^<>]*?)/>")
ATTR = re.compile(r'([\w-]+)="([^"]*)"')


def is_ink(colour):
    if not colour or not colour.startswith("#") or len(colour) != 7:
        return False
    r, g, b = (int(colour[i:i + 2], 16) for i in (1, 3, 5))
    return .3 * r + .59 * g + .11 * b < 72


def write(tag, attrs):
    return f"<{tag} " + " ".join(f'{k}="{v}"' for k, v in attrs.items()) + "/>"


def reink(match, seed):
    tag, attrs = match.group(1), dict(ATTR.findall(match.group(2)))
    stroke = attrs.get("stroke")
    width = float(attrs.get("stroke-width", 0) or 0)
    if not is_ink(stroke) or width <= 0 or "stroke-opacity" in attrs or "transform" in attrs and tag != "path":
        return match.group(0)
    fill = attrs.get("fill", "black")
    if tag == "path":
        parts = subpaths(attrs.get("d", ""))
    else:
        cx, cy = float(attrs.get("cx", 0)), float(attrs.get("cy", 0))
        rx = float(attrs.get("rx", attrs.get("r", 0)))
        ry = float(attrs.get("ry", attrs.get("r", 0)))
        k = max(12, min(48, int((rx + ry) / 2)))
        parts = [([(cx + cos(i * 2 * pi / k) * rx, cy + sin(i * 2 * pi / k) * ry) for i in range(k)], True)]
    if fill == "none" or parts is None or len(parts) != 1 or "opacity" in attrs or "fill-opacity" in attrs:
        attrs["stroke-width"] = num(width * (.8 if fill == "none" else .62))
        return write(tag, attrs)
    pts = clean(parts[0][0])
    if len(pts) < 3 or abs(area(pts)) < width * width * 1.5:
        attrs["stroke-width"] = num(width * .66)
        return write(tag, attrs)
    silhouette = stroke if fill.lower() == stroke.lower() else None
    keep = {k: v for k, v in attrs.items() if k in ("transform", "mask", "clip-path")}
    body = write("path", dict(keep, d=d_of(outline(pts, width * .66, seed)), fill=stroke, stroke=stroke, **{"stroke-width": num(width * .3)}))
    if silhouette:
        return body
    return body + write("path", dict(keep, d=d_of(pts), fill=fill, stroke="none"))


def reink_file(path):
    text = path.read_text(encoding="utf-8")
    head = text[:400]
    if MARK in head or "<svg" not in head:
        return False
    holes = []

    def shelter(m):
        holes.append(m.group(0))
        return f"\x00{len(holes) - 1}\x00"
    body = re.sub(r"<defs>.*?</defs>", shelter, text, flags=re.S)
    counter = [0]

    def one(m):
        counter[0] += 1
        return reink(m, counter[0] * 2.4)
    body = ELEMENT.sub(one, body)
    body = re.sub(r"\x00(\d+)\x00", lambda m: holes[int(m.group(1))], body)
    path.write_text(body.replace("<svg ", f"<svg {MARK} ", 1), encoding="utf-8", newline="\n")
    return True


def main():
    targets = [Path(a) for a in sys.argv[1:]] or sorted((ROOT / "assets").rglob("*.svg"))
    print(sum(reink_file(p) for p in targets), "files re-inked")


if __name__ == "__main__":
    main()
