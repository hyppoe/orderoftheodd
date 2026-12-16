"""The ground underfoot and the shadows that fall on it.

Roads are single ribbons whose width breathes as they wander, fringed with grass
where they meet the verge; patches, stones and tufts are drawn shapes. Routes,
clearings and the pond keep their authored positions.
    python art_source/ground.py
"""
import ast
import json
from math import cos, hypot, pi, sin
from pathlib import Path
from random import Random
import sys

sys.path.insert(0, str(Path(__file__).parent))
from inkline import MARK, d_of, outline, taper  # noqa: E402
from world import spline  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent

# Eight hand-picked outlines; patches rotate through them so neighbours differ.
FORMS = [
    [1.0, .86, .95, 1.12, .9, .84, 1.06, .93], [.9, 1.1, .98, .8, 1.04, 1.12, .86, .96], [1.08, .96, .82, .94, 1.14, .9, .88, 1.02],
    [.86, .94, 1.1, 1.0, .82, 1.06, 1.08, .9], [1.14, .88, .9, 1.02, .96, .8, 1.0, 1.08], [.94, 1.04, 1.12, .86, .9, .98, .82, 1.1],
    [1.02, .8, 1.04, .94, 1.1, 1.02, .9, .84], [.88, 1.12, .9, 1.06, .84, .92, 1.12, .98],
]


def patch(x, y, rx, ry, k, turn=0.0):
    form = FORMS[k % len(FORMS)]
    pts = []
    for i, r in enumerate(form):
        a = i * 2 * pi / len(form) + turn
        pts.append((x + cos(a) * rx * r, y + sin(a) * ry * r))
    return spline(pts, step=max(4, rx / 14))


def ribbon(path, half, phase=0.0, grow=0.0):
    """A road polygon along `path`, its two banks swelling independently."""
    left, right, run = [], [], 0.0
    for i, (x, y) in enumerate(path):
        a, b = path[max(0, i - 1)], path[min(len(path) - 1, i + 1)]
        tx, ty = b[0] - a[0], b[1] - a[1]
        size = hypot(tx, ty) or 1.0
        nx, ny = -ty / size, tx / size
        if i:
            run += hypot(x - path[i - 1][0], y - path[i - 1][1])
        wl = half * (1 + .11 * sin(run / 71 + phase) + .06 * sin(run / 29 + phase * 3)) + grow
        wr = half * (1 + .11 * sin(run / 63 + phase * 2 + 2) + .06 * sin(run / 33 + phase)) + grow
        left.append((x + nx * wl, y + ny * wl))
        right.append((x - nx * wr, y - ny * wr))
    return left, right


def caps(left, right, path):
    """Close a ribbon with rounded ends."""
    def round_end(a, b, centre):
        mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
        ox, oy = centre[0], centre[1]
        r = hypot(a[0] - b[0], a[1] - b[1]) / 2
        return [(ox + (a[0] - mx) * cos(t) + (a[1] - my) * sin(t) * -1, oy + (a[1] - my) * cos(t) + (a[0] - mx) * sin(t)) for t in [pi * s / 7 for s in range(1, 7)]] if r else []
    return left + round_end(left[-1], right[-1], path[-1]) + right[::-1] + round_end(right[0], left[0], path[0])


def resample(points, spacing):
    out = [points[0]]
    for (x, y), (a, b) in zip(points, points[1:]):
        n = int(hypot(a - x, b - y) / spacing) + 1
        out += [(x + (a - x) * j / n, y + (b - y) * j / n) for j in range(1, n + 1)]
    return out


def soften(points, passes=6):
    pts = list(points)
    for _ in range(passes):
        pts = [pts[0]] + [((a[0] + 2 * b[0] + c[0]) / 4, (a[1] + 2 * b[1] + c[1]) / 4) for a, b, c in zip(pts, pts[1:], pts[2:])] + [pts[-1]]
    return pts


def blades(x, y, s, k):
    """A tuft: three or four curved blades, each a filled tapering shape."""
    out = []
    spread = [(-.9, .75), (-.35, 1.15), (.25, 1.3), (.85, .7)]
    for i, (lean, height) in enumerate(spread):
        if (i + k) % 5 == 0:
            continue
        tip = (x + lean * 10 * s, y - height * 11 * s)
        out.append([(x + (i - 2) * 2.2 * s - 2.2 * s, y), (x + lean * 4.6 * s - 1.4 * s, y - height * 6 * s), tip,
                    (x + lean * 4.6 * s + 1.6 * s, y - height * 5.4 * s), (x + (i - 2) * 2.2 * s + 2.2 * s, y + .6 * s)])
    return out


def stone(x, y, rx, ry, k):
    body = patch(x, y, rx, ry, k)
    shine = patch(x - rx * .18, y - ry * .28, rx * .58, ry * .42, k + 3)
    return body, shine


def clusters(width, height, count, seed):
    """Loose little groups, spaced apart, the way litter and tufts actually gather."""
    r, centres, out, tries = Random(seed), [], [], 0
    gap = (width * height / count) ** .5 * .62
    while len(centres) < count and tries < count * 40:
        tries += 1
        x, y = r.uniform(0, width), r.uniform(0, height)
        if all(hypot(x - a, y - b) > gap for a, b in centres):
            centres.append((x, y))
    for x, y in centres:
        lead = r.randrange(1000)
        for k in range(r.choice((1, 1, 2, 3, 3))):
            out.append((x + r.uniform(-18, 18) * (k > 0), y + r.uniform(-11, 11) * (k > 0), lead + k * 5 + (0 if k == 0 else 1)))
    return sorted(out, key=lambda item: item[1])


class Shapes:
    """Painter's-order fills for the ground mesh: [colour, 0, flat points]."""
    def __init__(self):
        self.out = []

    def fill(self, colour, pts):
        flat = []
        for x, y in pts:
            flat += [round(x, 1), round(y, 1)]
        self.out.append([colour, 0, flat])


class Svg:
    def __init__(self):
        self.out = []

    def fill(self, colour, pts):
        self.out.append(f'<path d="{d_of(pts)}" fill="{colour}"/>')


def road(canvas, path, half, colour, rim, phase, k0=0):
    path = soften(resample(path, 9))
    canvas.fill(rim, caps(*ribbon(path, half, phase, 6), path))
    left, right = ribbon(path, half, phase)
    canvas.fill(colour, caps(left, right, path))
    return left, right


def verge(canvas, left, right, colour, k0):
    for side, edge in enumerate((left, right)):
        for i in range(3 + side * 4, len(edge) - 2, 7):
            x, y = edge[i]
            k = i + side + k0
            for blade in blades(x, y + 2, .5 + .14 * (k % 4), k):
                canvas.fill(colour, blade)


def scatter(canvas, x, y, j, grass, pebble, light):
    if j % 4 == 0:
        for blade in blades(x, y, .72 + .1 * (j % 3), j):
            canvas.fill(grass[j % len(grass)], blade)
    elif j % 9 == 2:
        # A fallen leaf, its spine showing.
        t = (j % 7) * .9
        def at(u, v):
            return (x + cos(t) * u - sin(t) * v * .8, y + (sin(t) * u + cos(t) * v) * .6)
        canvas.fill(["#a9743f", "#b98b45", "#8f5c38"][j % 3], [at(-7, 0), at(-2, -4.4), at(4, -3), at(8, .4), at(3, 3.6), at(-3, 3)])
        canvas.fill("#6d4a30", [at(-8, .4), at(3, -.6), at(3, .4)])
    else:
        rx, ry = 3.4 + j % 5, 2.4 + j % 3 * .8
        body, shine = stone(x, y, rx, ry, j)
        canvas.fill(pebble, patch(x + 1, y + 1.6, rx * 1.1, ry, j + 1))
        canvas.fill("#94805c", body)
        canvas.fill(light, shine)


def region():
    s = Shapes()
    s.fill("#948044", [(0, 0), (4100, 0), (4100, 2400), (0, 2400)])
    for k, (x, y, a, b, c) in enumerate([(1130, 660, 1300, 790, "#66533d"), (860, 139, 1160, 541, "#504035"), (3030, 1110, 807, 689, "#ac9055"), (2350, 1786, 473, 374, "#808044"), (561, 1343, 427, 321, "#a06d43")]):
        s.fill(c, patch(x, y, a, b, k, .3 * k))
    for j in range(190):
        x, y = (j * 521) % 3900, (j * 151) % 2200
        s.fill("#685b3b" if y < 720 and x < 2000 else "#8d7c43", patch(x, y, 55 + j % 80, 40 + j % 42, j, j * .7))
    roads = (ROOT / "resources/region/roads.gd").read_text().splitlines()
    routes = []
    for row in roads[1:]:
        for path in ast.literal_eval(row.split(" = ")[1]):
            routes.append(([(900 + x, 2400 + y) for x, y in path], "SECRET" in row))
    drawn = []
    # All rims first, then all road surfaces, so junctions merge cleanly.
    for k, (path, hidden) in enumerate(routes):
        smooth_ = soften(resample(path, 9))
        half = 16 if hidden else 46
        dark = smooth_[0][1] < 920 and smooth_[0][0] < 2100
        s.fill("#7d5c42" if dark else "#a58c5a", caps(*ribbon(smooth_, half, k * 1.3, 7), smooth_))
        drawn.append((smooth_, half, dark, k))
    for smooth_, half, dark, k in drawn:
        left, right = ribbon(smooth_, half, k * 1.3)
        s.fill("#906c4a" if dark else "#b69d65", caps(left, right, smooth_))
    for smooth_, half, dark, k in drawn:
        # Grass creeps over the banks.
        verge(s, *ribbon(smooth_, half, k * 1.3, 3), "#6b6438" if dark else "#7d7a3c", k)
    for x, y, j in clusters(4100, 2300, 620, 5):
        scatter(s, x, y, j, ["#6f6c38", "#817a3e", "#625c33"], "#6f6140", "#b4a074")
    for k, (r, colour) in enumerate([(272, "#665737"), (260, "#bda168"), (249, "#aec3ac"), (233, "#779d9f")]):
        s.fill(colour, patch(2420, 1835, r, r * .65, 2, .02 * k))
    s.fill("#8bb0ab", patch(2352, 1822, 150, 74, 5, .4))
    s.fill("#9bbba5", patch(2300, 1838, 120, 40, 1))
    s.fill("#4f7d80", patch(2424, 1840, 92, 68, 4))
    s.fill("#d6ba7b", patch(2420, 1833, 77, 58, 6))
    s.fill("#888048", patch(2420, 1833, 62, 46, 3))
    for k, (x, y, w) in enumerate(((2270, 1760, 46), (2560, 1770, 34), (2590, 1900, 52), (2250, 1915, 30), (2400, 1968, 44))):
        ripple = [(x + i * w / 8, y - sin(pi * i / 8) * 6) for i in range(9)]
        s.fill("#c9dccd", ripple + [(px, py + 2.6 * sin(pi * i / 8)) for i, (px, py) in enumerate(ripple)][::-1])
    (ROOT / "resources/region/ground.json").write_text(json.dumps(s.out, separators=(",", ":")), encoding="utf-8")


def earth():
    c = Svg()
    c.fill("#948044", [(0, 0), (1120, 0), (1120, 720), (0, 720)])
    for k, (x, y, a, b, colour) in enumerate([(160, 249, 208, 130, "#806e3c"), (399, 529, 169, 111, "#806e3c"), (722, 261, 226, 96, "#a59153"), (900, 450, 130, 183, "#86723d"), (504, 357, 160, 75, "#b39b64")]):
        c.fill(colour, patch(x, y, a, b, k + 2, .4 * k))
    across = [(i, 362 + sin(i * .013) * 34 + sin(i * .027) * 12) for i in range(-60, 1190, 7)]
    down = [(612 + sin(i * .013) * 68, i) for i in range(-60, 790, 7)]
    for k, path in enumerate((across, down)):
        p = soften(resample(path, 9))
        c.fill("#a48a58", caps(*ribbon(p, 52, k * 2.1, 8), p))
    banks = []
    for k, path in enumerate((across, down)):
        p = soften(resample(path, 9))
        left, right = ribbon(p, 52, k * 2.1)
        c.fill("#b69d65", caps(left, right, p))
        banks.append((p, k))
    for p, k in banks:
        for side, edge in enumerate(ribbon(p, 52, k * 2.1, 3)):
            for i in range(3 + side * 3, len(edge) - 2, 5):
                x, y = edge[i]
                # Leave the crossroads itself open.
                if abs(x - 612 - sin(y * .013) * 68) < 66 and k == 0 or abs(y - 362 - sin(x * .013) * 34 - sin(x * .027) * 12) < 66 and k == 1:
                    continue
                for blade in blades(x, y + 2, .5 + .13 * ((i + side) % 4), i + side):
                    c.fill("#7d7a3c", blade)
    for x, y, j in clusters(1120, 720, 74, 11):
        on_road = abs(y - 362 - sin(x * .013) * 34 - sin(x * .027) * 12) < 46 or abs(x - 612 - sin(y * .013) * 68) < 46
        if on_road and j % 4 == 0:
            continue
        scatter(c, x, y, j, ["#6f6c38", "#817a3e", "#625c33"], "#6f6140", "#bca87c")
    (ROOT / "assets/illustrated/earth.svg").write_text(
        f'<svg {MARK} xmlns="http://www.w3.org/2000/svg" width="2240" height="1440" viewBox="0 0 1120 720">{"".join(c.out)}</svg>\n', encoding="utf-8", newline="\n")


def shadows():
    """Cast shadows, falling down and to the left from an anchor near the top right."""
    def save(name, shapes):
        body = "".join(f'<path d="{d_of(p)}" fill="#ffffff"/>' for p in shapes)
        (ROOT / f"assets/illustrated/{name}.svg").write_text(
            f'<svg {MARK} xmlns="http://www.w3.org/2000/svg" width="420" height="300" viewBox="0 0 210 150">{body}</svg>\n', encoding="utf-8", newline="\n")
    # One continuous contour each: trunk neck, then the crown's lumps.
    save("shadow_tree", [spline([(188, 22), (194, 32), (172, 44), (146, 60), (128, 72), (136, 84), (126, 96), (130, 108), (112, 114), (102, 130), (80, 128),
                                 (66, 142), (44, 136), (26, 140), (20, 124), (6, 116), (16, 102), (8, 86), (28, 82), (34, 66), (56, 70), (68, 56),
                                 (90, 66), (108, 56), (132, 46), (154, 30), (170, 18)])])
    save("shadow_prop", [spline([(188, 20), (200, 30), (186, 44), (164, 52), (150, 66), (130, 72), (116, 86), (94, 86), (78, 94), (64, 84), (72, 70),
                                 (92, 62), (106, 50), (126, 42), (146, 28), (168, 20)])])


if __name__ == "__main__":
    region()
    earth()
    shadows()
    print("ground written")
