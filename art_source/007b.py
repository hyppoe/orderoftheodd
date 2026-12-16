"""Original 007B contours: four guests, Mole's extended poses, excavated earth
and hand-drawn replacements for world art that read as geometric. SVG only."""
from pathlib import Path
from math import sin, cos, pi
from random import Random

DEST = Path("assets/illustrated")
INK = "#342329"


def path(d, fill, width=2.6, ink=INK, opacity=1):
    extra = f' opacity="{opacity}"' if opacity != 1 else ""
    return (f'<path d="{d}" fill="{fill}" stroke="{ink if width else "none"}" '
            f'stroke-width="{width}"{extra}/>')


def line(d, color=INK, width=2.0, opacity=1):
    return path(d, "none", width, color, opacity)


def group(parts, transform=""):
    return f'<g transform="{transform}">' + "".join(parts) + "</g>"


def closed(points):
    """Smooth, uneven contour through the given points."""
    n = len(points)
    out = f"M{points[0][0]:.1f} {points[0][1]:.1f}"
    for i in range(n):
        p0, p1, p2, p3 = (points[(i + k - 1) % n] for k in range(4))
        a = (p1[0] + (p2[0] - p0[0]) / 7, p1[1] + (p2[1] - p0[1]) / 7)
        b = (p2[0] - (p3[0] - p1[0]) / 7, p2[1] - (p3[1] - p1[1]) / 7)
        out += f" C{a[0]:.1f} {a[1]:.1f} {b[0]:.1f} {b[1]:.1f} {p2[0]:.1f} {p2[1]:.1f}"
    return out + "Z"


def blob(x, y, rx, ry, fill, width=2.4, seed=1, rough=.09, n=9, ink=INK, opacity=1):
    r = Random(seed)
    turn = r.random()
    pts = []
    for i in range(n):
        a = (i + turn * .3) * 2 * pi / n
        k = 1 + r.uniform(-rough, rough)
        pts.append((x + cos(a) * rx * k, y + sin(a) * ry * k))
    return path(closed(pts), fill, width, ink, opacity)


def svg(name, width, height, body, scale=2):
    text = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{width*scale}" height="{height*scale}" '
            f'viewBox="0 0 {width} {height}" stroke-linecap="round" stroke-linejoin="round">{body}</svg>')
    (DEST / f"{name}.svg").write_text(text, encoding="utf-8")


def sheet(name, frames, cell_w, cell_h, scale=2, cols=4):
    rows = (len(frames) + cols - 1) // cols
    body = "".join(group(p, f"translate({i%cols*cell_w} {i//cols*cell_h})") for i, p in enumerate(frames))
    svg(name, cell_w * cols, cell_h * rows, body, scale)


# Rows whose poses would cross into a neighbouring cell are eased back inside it,
# scaled about the feet. rows: {row: (scale, dx)}.
def contain(frames, rows, cols=4):
    out = []
    for i, parts in enumerate(frames):
        s, dx = rows.get(i // cols, (1, 0))
        out.append(parts if (s, dx) == (1, 0) else [group(parts, f"translate({56+dx} 100) scale({s}) translate(-56 -100)")])
    return out


# Movement cycles run on eight frames: idle, walk and sprint, in that order.
def move_sheet(name, draw, cell=(112, 112), fit=None):
    frames = [draw(state, Phase(i / 2), state == 0 and i == 7) for state in range(3) for i in range(8)]
    sheet(name + "_move", contain(frames, fit or {}, 8), cell[0], cell[1], cols=8)


def posed(parts, feet_x, feet_y, lean=0, sx=1.0, sy=1.0, lift=0, dx=0, spin=0, spin_y=0):
    inner = group(parts, f"rotate({spin} {feet_x} {spin_y})") if spin else "".join(parts)
    return [group([inner], f"translate({feet_x+dx} {feet_y-lift}) rotate({lean}) scale({sx} {sy}) translate({-feet_x} {-feet_y})")]


class Phase(float):
    """A frame position that may fall between drawn frames (walk cycles run on eight)."""
    def __index__(self):
        return int(self) % 4

    def __eq__(self, other):
        return int(self) == other if isinstance(other, int) else float.__eq__(self, other)

    def __hash__(self):
        return float.__hash__(self)


def tw(seq, f):
    """seq[f], blending neighbouring entries when f falls between two frames."""
    n = len(seq)
    lo = int(f) % n
    u = float(f) - int(f)
    if u == 0:
        return seq[lo]
    a, b = seq[lo], seq[(lo + 1) % n]
    if isinstance(a, tuple):
        return tuple(x + (y - x) * u for x, y in zip(a, b))
    if isinstance(a, (int, float)):
        return a + (b - a) * u
    return a


# Shared per-state body motion: (lean, sx, sy, lift, dx) for four frames.
def motion(state, f):
    wave = sin(f * pi / 2)
    if state == 0:
        return 0, 1 - .012 * wave, 1 + .02 * wave, 0, 0
    if state == 1:
        return wave * 3, 1, 1 + .025 * abs(wave), abs(wave) * 2, 0
    if state == 2:
        return 10 + wave * 4, 1.05, .96, abs(wave) * 5, 2
    table = {
        3: [(-10, 1.1, .86, 0, -2), (18, 1.16, .76, 5, 5), (24, 1.1, .82, 3, 7), (4, 1.04, .94, 0, 2)],
        4: [(-13, .96, 1.04, 0, -4), (10, 1.04, .96, 1, 3), (18, 1.12, .9, 0, 7), (5, 1.02, .98, 0, 2)],
        5: [(-6, 1.08, .88, 0, -1), (-9, .95, 1.08, 2, -1), (8, 1.1, .92, 0, 3), (2, 1.02, .98, 0, 1)],
        6: [(0, 1.14, .82, 0, 0), (-7, .92, 1.12, 8, 0), (7, .94, 1.1, 10, 0), (0, 1.12, .88, 0, 0)],
        7: [(-20, 1.06, .9, 2, -5), (-15, 1.04, .93, 1, -4), (-9, 1.02, .97, 0, -2), (-4, 1, .99, 0, -1)],
        8: [(-4, 1.16, .78, 0, 0), (5, 1.08, .9, 0, 0), (-3, .96, 1.07, 2, 0), (0, 1, 1, 0, 0)],
    }
    return tw(table[state], f)


def legs(state, f, amount=7):
    if state in (1, 2):
        k = sin(f * pi / 2) * amount * (1.5 if state == 2 else 1)
        return k, -k
    if state == 3:
        return tw([(-4, 4), (-12, 10), (-10, 12), (-3, 4)], f)
    if state == 4:
        return tw([(-3, 2), (6, -4), (8, -6), (3, -2)], f)
    return 0, 0


def gait(f, offset, reach, rise):
    angle = f * pi / 2 + offset
    return cos(angle) * reach, max(0, sin(angle)) * rise


def eyes_for(state, f, blink):
    if state == 7:
        return "hurt"
    if state == 8 and f < 2 or blink:
        return "shut"
    if state in (4, 5) and f in (1, 2) or state == 6:
        return "fierce"
    return "open"


# ---------------------------------------------------------------- Toaster
def toaster(state, f, blink=False):
    eyes = eyes_for(state, f, blink)
    a, b = legs(state, f, 6)
    bread = 0
    if state == 3:
        bread = tw([10, -16, -10, 2], f)
    if state == 4:
        bread = tw([13, -15, -6, 2], f)
    if state == 5:
        bread = tw([8, 2, -9, -2], f)
    if state == 6:
        bread = tw([12, -8, -18, -3], f)
    if state == 8:
        bread = tw([12, 7, 2, 0], f)
    hat_lift = tw({4: [0, 6, 3, 0], 6: [0, 7, 14, 4], 7: [8, 6, 3, 1], 3: [0, 5, 4, 0]}.get(state, [0, 0, 0, 0]), f)
    glow = state in (5, 6) or state == 4 and f in (1, 2)
    rock = 0
    whip, sag = 0, 0
    if state in (1, 2):
        rock = tw([-7, 0, 7, 0], f) * (1 if state == 1 else 1.4)
        bread = tw([0, -6, 1, -7], f) * (1 if state == 1 else 1.6)
        whip, sag = tw([(0, 0), (-4, 9), (2, -2), (-6, -10)], f)
    elif state == 0:
        bread = tw([0, -1, -2, 0], f)
        sag = tw([0, 2, 3, 1], f)
    wire = f"M32 80 C{16+whip} {82+sag*.4} {10+whip} {70+sag} {17+whip} {62+sag} C{24+whip} {55+sag} {25+whip} {70+sag} {16+whip} {68+sag} C{8+whip} {64+sag} {11+whip*1.5} {49+sag} {21+whip*2} {48+sag}"
    cord = [line(wire, INK, 4.6), line(wire, "#8a5a47", 2.2)]
    feet = []
    for index, (x, k) in enumerate(((42, a), (71, b))):
        lift = max(0, k) * .5
        if state in (1, 2):
            k, lift = gait(f, index * pi, 9 if state == 1 else 13, 8 if state == 1 else 11)
        feet += [line(f"M{x} 84 Q{x+k*.3:.1f} {89-lift} {x+k*.7:.1f} {95-lift}", INK, 7),
                 line(f"M{x} 84 Q{x+k*.3:.1f} {89-lift} {x+k*.7:.1f} {95-lift}", "#76503f", 3.6),
                 blob(x + k * .7 + 2, 96 - lift, 9, 5.4, "#6b4035", 2.4, int(x), .08)]
    slice_y = 41 + bread
    face = []
    if eyes == "shut":
        face += [line(f"M46 {slice_y} q5 3 9 0", INK, 2.2), line(f"M64 {slice_y} q5 3 9 0", INK, 2.2)]
    elif eyes == "hurt":
        face += [line(f"M46 {slice_y-3} l8 4 l-8 3", INK, 2.2), line(f"M72 {slice_y-3} l-8 4 l8 3", INK, 2.2)]
    else:
        face += [blob(51, slice_y + 1, 2.8, 3.4, INK, 0, 3), blob(68, slice_y + 1, 2.8, 3.4, INK, 0, 4),
                 line(f"M44 {slice_y-8} L56 {slice_y-3}", INK, 3.2), line(f"M75 {slice_y-8} L63 {slice_y-3}", INK, 3.2)]
    mouth = (f"M54 {slice_y+10} q5 -5 11 0" if eyes != "fierce"
             else f"M53 {slice_y+8} q6 7 13 0 q-6 -2 -13 0Z")
    face.append(path(mouth, "#7a3b33" if eyes == "fierce" else "none", 2))
    toast = [
        path(f"M40 {slice_y+24} L39 {slice_y+3} C29 {slice_y-4} 33 {slice_y-18} 45 {slice_y-16} "
             f"C52 {slice_y-23} 70 {slice_y-22} 76 {slice_y-16} C88 {slice_y-17} 89 {slice_y-3} 80 {slice_y+2} "
             f"L79 {slice_y+24}Z", "#c67f3f"),
        path(f"M44 {slice_y+22} L43 {slice_y+1} C36 {slice_y-4} 37 {slice_y-13} 47 {slice_y-12} "
             f"C55 {slice_y-18} 68 {slice_y-17} 74 {slice_y-12} C83 {slice_y-13} 83 {slice_y-4} 76 {slice_y} "
             f"L75 {slice_y+22}Z", "#f4c86c", 0),
        blob(46, slice_y + 9, 2.4, 1.6, "#e09a55", 0, 8), blob(73, slice_y + 11, 2, 2.6, "#e09a55", 0, 9),
    ] + face
    hat_y = slice_y - 18 - hat_lift
    tilt = {7: -16, 3: -8, 6: 7}.get(state, sin(f * pi / 2) * 3 if state else 0)
    hat = [group([
        path(f"M48 {hat_y+2} C38 {hat_y} 37 {hat_y-12} 47 {hat_y-13} C47 {hat_y-23} 61 {hat_y-25} 65 {hat_y-17} "
             f"C74 {hat_y-24} 85 {hat_y-12} 75 {hat_y-6} L72 {hat_y+2} Q60 {hat_y+6} 48 {hat_y+2}Z", "#f4e8cc", 2.4),
        path(f"M48 {hat_y} Q60 {hat_y+4} 73 {hat_y} L72 {hat_y+5} Q60 {hat_y+10} 49 {hat_y+5}Z", "#b35a43", 2),
        line(f"M52 {hat_y-12} q-1 6 2 10 M66 {hat_y-14} q2 7 0 11", "#cdb795", 1.6),
    ], f"rotate({tilt:.1f} 60 {hat_y})")]
    body = [
        path("M31 56 Q33 49 41 50 L81 51 Q90 52 90 61 L88 82 Q87 89 78 89 L39 88 Q30 87 30 79Z", "#d9c9a6"),
        path("M78 52 Q89 52 90 61 L88 82 Q87 89 78 89 Q82 70 78 52Z", "#b3a084", 0),
        path("M34 80 Q55 85 87 80 L86 85 Q83 89 76 89 L40 88 Q33 87 34 80Z", "#a8917a", 0),
        path("M39 53 Q58 50 80 54 L77 58 Q59 56 41 58Z", "#4b3335", 1.8),
        blob(39, 72, 6, 5, "#a8714c", 0, 21, .25, 7), blob(46, 80, 3.4, 2.6, "#a8714c", 0, 22, .25, 6),
        blob(70, 63, 3, 2.3, "#a8714c", 0, 23, .25, 6),
        blob(36, 57, 2.2, 2.2, "#8e765c", 1.4, 31), blob(66, 83, 2, 2, "#8e765c", 1.4, 32),
        line("M84 58 L83 68", "#4b3335", 4),
        blob(77, 70 + (bread > 6) * 6, 7.2, 7.6, "#c89a55", 2.3, 41, .06),
        line(f"M73 {73+(bread>6)*6} L81 {66+(bread>6)*6}", "#6f4a37", 2.6),
    ]
    extra = []
    if glow:
        extra += [path("M41 54 Q60 49 78 55 Q60 60 41 54Z", "#f2a04e", 0, opacity=.85)]
    if state == 4 and f in (1, 2):
        x = 82 + f * 9
        extra += [group([path("M0 8 L0 -1 C-4 -4 -3 -10 3 -9 C6 -13 14 -12 16 -8 C22 -8 22 -2 17 0 L17 8Z", "#d98b45", 2),
                         line("M-9 0 L-3 1 M-11 6 L-4 6", "#e77b45", 2)], f"translate({x} {30+f*4}) rotate({f*16})")]
    if state in (5, 6):
        bolt = [f"M26 50 l-9 -8 l7 -2 l-10 -11", f"M94 48 l10 -9 l-7 -2 l11 -10", "M22 70 l-12 -1 l6 6 l-11 3", "M97 70 l12 -2 l-6 7 l10 3"]
        for i, d in enumerate(bolt[:2 + 2 * (state == 6 or f == 2)]):
            extra += [line(d, INK, 4.4), line(d, "#f7dc82", 2.2)]
    if state == 8 or state == 0 and f == 2:
        for i in range(3 if state == 8 else 2):
            extra.append(blob(88 + i * 6, 40 - i * 7 - f * 2, 5 - i, 4 - i * .6, "#eadfca", 1.6, 60 + i, .2, 7))
    lean, sx, sy, lift, dx = motion(state, f)
    hop = -abs(sin(f * pi / 2)) * 3 if state in (1, 2) else 0
    shell = posed(cord + posed(toast + hat, 60, 90, dx=-rock * .4) + body, 56, 90, lean=rock, lift=-hop)
    parts = feet + shell + extra
    small = .88 if state in (1, 2) else .94
    return posed(posed(parts, 56, 100, lean * (.4 if state == 1 else 1), sx, sy, lift if state > 2 else 0, dx), 56, 100, sx=small, sy=small)


# ---------------------------------------------------------------- Turtle
def flower(x, y, s, seed=1):
    out = [blob(x + cos(i * 1.257) * s, y + sin(i * 1.257) * s, s * .9, s * .8, "#f0dcae", 1.2, seed + i) for i in range(5)]
    return out + [blob(x, y, s * .62, s * .6, "#d88a45", 0, seed)]


def turtle(state, f, blink=False):
    eyes = "shut" if eyes_for(state, f, blink) != "fierce" else "fierce"
    a, b = legs(state, f, 5)
    tuck = 0.0
    spin = 0
    if state == 3:
        tuck, spin = tw([(.6, -20), (1, 90), (1, 200), (.5, 330)], f)
    if state == 5:
        tuck = tw([.6, 1, 1, .45], f)
    if state == 6:
        tuck = tw([.7, 0, 0, .2], f)
    if state == 7:
        tuck = tw([.75, .55, .3, .1], f)
    reach = tw({4: [-8, 6, 13, 3]}.get(state, [0, 0, 0, 0]), f)
    nod = sin(f * pi / 2) * (2 if state < 3 else 0)
    keep = max(0, 1 - tuck)
    feet = []
    for x, k, c in ((36, b, "#6f6b3c"), (73, a, "#6f6b3c"), (27, a, "#85814a"), (65, b, "#85814a")):
        if keep <= 0:
            break
        lift = max(0, k) * .6
        if state in (1, 2):
            offset = {36: 0, 73: pi / 2, 27: pi, 65: pi * 1.5}[x]
            k, lift = gait(f, offset, 7 if state == 1 else 9, 9 if state == 1 else 12)
        feet.append(path(closed([(x - 7 + k * .3, 80), (x + 8 + k * .3, 81), (x + 10 + k, 96 - lift),
                                  (x + 6 + k, 100 - lift), (x - 8 + k, 99 - lift), (x - 10 + k * .6, 90)]), c, 2.4))
        feet.append(line(f"M{x-4+k} {99-lift} l1 -4 M{x+2+k} {100-lift} l1 -4", "#e2d3a6", 2))
    head = []
    if keep > .15:
        hx = 82 + reach - tuck * 24
        hy = 70 + nod + tuck * 8
        eye = ([line(f"M{hx+3} {hy-4} q4 3 8 -1", INK, 2.2)] if eyes == "shut"
               else [blob(hx + 7, hy - 3, 2.4, 2.6, INK, 0, 5), line(f"M{hx+1} {hy-10} L{hx+13} {hy-6}", INK, 2.6)])
        head = [path(f"M{hx-14} {hy+2} Q{hx-12} {hy-13} {hx+4} {hy-13} Q{hx+20} {hy-12} {hx+21} {hy+1} "
                     f"Q{hx+21} {hy+11} {hx+7} {hy+13} Q{hx-8} {hy+17} {hx-16} {hy+14}Z", "#989352"),
                blob(hx - 6, hy - 2, 4, 3, "#7d7a42", 0, 12, .2),
                line(f"M{hx+15} {hy+2} q3 1 5 0", "#5b5530", 1.8)] + eye + [
            path(f"M{hx+4} {hy+5} Q{hx+17} {hy+2} {hx+22} {hy+9} Q{hx+18} {hy+12} {hx+17} {hy+17} "
                 f"Q{hx+19} {hy+22} {hx+14} {hy+28+nod} Q{hx+12} {hy+19} {hx+9} {hy+22} Q{hx+9} {hy+31+nod} {hx+4} {hy+33+nod} "
                 f"Q{hx+5} {hy+22} {hx+1} {hy+18} Q{hx-1} {hy+10} {hx+4} {hy+5}Z", "#efddab", 2),
            line(f"M{hx+8} {hy+11} q2 7 -1 13 M{hx+14} {hy+10} q1 5 -1 9", "#c6ad7c", 1.4),
        ]
    shell = [
        path("M14 80 C10 54 28 39 50 38 C73 38 88 55 86 79 C86 88 68 91 49 91 C30 91 15 89 14 80Z", "#7b6238"),
        path("M17 75 C38 86 66 87 85 74 L86 80 C83 90 66 92 49 92 C31 92 16 89 14 80Z", "#c29755", 2.2),
        line("M28 49 L35 62 L28 76 M35 62 L54 60 L62 74 L55 85 M54 60 L63 44 M62 74 L80 68 M28 76 L17 72", "#5c452c", 1.8),
        path("M22 56 C25 43 38 35 52 37 C66 36 76 43 81 56 Q75 53 72 59 Q66 50 58 56 Q52 47 44 55 Q37 50 33 59 Q28 53 22 56Z", "#77783c", 2.2),
    ]
    arch = [
        path("M20 49 L21 24 C22 10 46 9 47 24 L48 45 L41 47 L40 26 C38 19 29 19 28 27 L28 49Z", "#a9977a"),
        line("M21 37 l7 1 M22 25 l7 3 M34 13 l0 7 M46 27 l-6 2 M47 37 l-7 1", "#77664f", 1.6),
        blob(22, 17, 6, 4, "#77783c", 1.6, 70, .25), blob(45, 41, 5, 4, "#77783c", 1.6, 71, .25),
    ]
    sway = sin(f * pi / 2) * (2 if state else 1)
    roll = 0
    if state in (1, 2):
        sway = tw([-4, -1, 4, 1], f) * (1 if state == 1 else 1.5)
        roll = tw([2.5, 0, -2.5, 0], f) * (1 if state == 1 else 1.6)
        nod = tw([0, 4, 1, -3], f)
    tree = [
        path(f"M55 44 C56 33 62 32 58 22 L65 23 C68 30 66 33 70 30 L76 24 L78 29 C71 35 66 36 66 45Z", "#80533c"),
        blob(55 + sway, 15, 12, 10, "#d8938a", 2.2, 81, .16, 9), blob(73 + sway, 14, 13, 11, "#e2a196", 2.2, 82, .16, 9),
        blob(64 + sway, 7, 13, 9, "#e9b0a2", 2.2, 83, .16, 9), blob(84 + sway, 22, 8, 7, "#d8938a", 2, 84, .18, 8),
        blob(62 + sway, 10, 3, 2, "#f6d3bf", 0, 85), blob(76 + sway, 17, 2.4, 2, "#f6d3bf", 0, 86),
    ]
    swing = sin(f * pi / 2) * (4 if state else 2) + {4: -9, 3: -6, 7: 8}.get(state, 0)
    if state in (1, 2):
        swing = tw([-6, 14, 6, -12], f) * (1 if state == 1 else 1.6)
    lantern = [
        line("M24 55 C8 52 4 30 14 27 Q19 25 19 31", INK, 4.6), line("M24 55 C8 52 4 30 14 27 Q19 25 19 31", "#8a6441", 2.4),
        group([
            line("M14 30 L13 37", INK, 1.8),
            path("M6 40 Q13 33 21 39 L19 42 L8 43Z", "#8a5a3b", 2),
            path("M8 43 L19 42 L20 55 Q14 59 7 56Z", "#f3c568", 2),
            line("M13 43 L13 56", "#a06f3c", 1.6),
            path("M6 56 Q14 60 21 55 L20 59 Q13 63 8 60Z", "#8a5a3b", 2),
        ], f"rotate({swing:.1f} 14 30)"),
    ]
    banner = [
        path("M35 62 Q52 67 69 63 L68 82 L62 78 L57 87 L51 80 L45 86 L42 79 L35 82Z", "#e3a467", 2.2),
        line("M36 66 Q52 70 68 66", "#b96f48", 2),
        line("M50 72 q4 -3 5 1 q-1 4 -5 2 q-3 -4 2 -7 q7 -2 8 4", "#a85f43", 1.8),
    ]
    greens = flower(33, 46, 3, 90) + flower(73, 50, 2.6, 96) + [
        line("M42 37 q-3 -8 1 -11 M45 39 q3 -7 8 -8", "#6c6f34", 2.4), blob(43, 25, 2.6, 4, "#e7c06b", 1.4, 3)]
    dome = posed(shell + arch + tree + lantern + banner + greens, 50, 80, sx=1, sy=1, spin=spin, spin_y=64, lean=roll, lift=abs(sin(f * pi / 2)) * 1.5 if state in (1, 2) else 0)
    extra = []
    if state == 5 and f in (1, 2) or state == 6 and f in (0, 1):
        for i in range(9):
            ang = i * 2 * pi / 9 + f * .3
            x, y = 50 + cos(ang) * 50, 62 + sin(ang) * 36
            extra.append(path(closed([(x, y - 6), (x + 4, y), (x, y + 5), (x - 3, y)]), "#e9c977", 1.6, opacity=.9))
    if state == 6 and f > 0:
        for i in range(8):
            x, y = 8 + (i * 29 + f * 11) % 100, 6 + (i * 17 + f * 23) % 66
            extra.append(blob(x, y, 3.2, 2.2, "#eeb2a6", 1.2, 100 + i, .25, 6))
    if state == 3 and f in (1, 2):
        extra += [line("M6 66 Q10 92 34 98 M94 52 Q102 76 86 94", "#d9c08c", 3)]
    lean, sx, sy, lift, dx = motion(state, f)
    lean *= .45
    drop = tuck * 8 if state != 3 else 4
    parts = (feet[:4] + [group(dome, f"translate(0 {drop:.1f})")] + feet[4:]
             + [group(head, f"translate(0 {drop*.4:.1f})")] + extra)
    return posed(posed(parts, 52, 100, lean, sx, sy, lift if state != 2 else lift * .4, dx), 52, 100, sx=.91, sy=.91)


# ---------------------------------------------------------------- Zombie
def hand(x, y, s=1.0, angle=0):
    return group([
        path("M-5 -4 Q2 -8 7 -3 L12 -2 Q14 1 10 1 L13 5 Q12 8 8 5 L9 10 Q6 12 4 7 L2 11 Q-2 12 -1 6 Q-7 4 -5 -4Z", "#a2a873", 2.2),
        line("M2 -2 L6 1 M1 1 L4 5", "#6f7650", 1.4),
    ], f"translate({x} {y}) rotate({angle}) scale({s})")


def zombie(state, f, blink=False):
    eyes = eyes_for(state, f, blink)
    a, b = legs(state, f, 8)
    wobble = sin(f * pi / 2)
    head_off = tw({7: [(-9, -6), (-6, -4), (-3, -1), (0, 0)], 8: [(7, 3), (3, 0), (-2, -3), (0, 0)],
                3: [(-3, 0), (6, 3), (5, 2), (1, 0)]}.get(state, [(wobble * 2 if state < 3 else 0, 0)] * 4), f)
    feet = []
    lurch, dip, tails = 0, 0, 0
    if state in (1, 2):
        fast = 1 if state == 1 else 1.45
        a = tw([13, 3, -9, 2], f) * fast
        b = tw([-8, -11, -3, 6], f) * fast
        lurch = tw([8, -2, -6, 3], f) * fast
        dip = tw([0, 4, 1, -1], f)
        tails = tw([-6, 4, 7, -2], f) * fast
    for x, k, shade in ((46, b, "#76503e"), (66, a, "#8a5c44")):
        lift = max(0, k) * .55
        if state in (1, 2):
            lift = (max(0, k) * .7) if x == 66 else (2 if f == 3 else 0)
        knee = x + k * .6 + 5
        foot = x + k
        leg = f"M{x} 70 L{knee} {83-lift*.5} L{foot} {95-lift}"
        feet += [line(leg, INK, 9), line(leg, shade, 5),
                 line(f"M{knee-3} {82-lift*.5} l5 2", "#a2a873", 3),
                 path(closed([(foot - 7, 94 - lift), (foot + 2, 92 - lift), (foot + 13, 96 - lift),
                              (foot + 11, 101 - lift), (foot - 7, 100 - lift)]), "#5e382f", 2.4),
                 line(f"M{foot-5} {99-lift} L{foot+10} {99-lift}", "#9c6a4c", 1.6)]
    coat = [
        path(f"M41 48 Q52 40 66 47 L69 62 Q68 72 {73+tails*.7} 86 L64 80 L62 70 L52 72 L47 70 Q42 82 {34+tails} {90-abs(tails)*.3} Q38 74 38 64Z", "#70394a"),
        path("M50 47 L62 48 L60 66 L51 66Z", "#c29a63", 2),
        path("M50 46 L45 49 L50 66 L54 56Z", "#8b4a57", 1.8), path("M63 47 L67 51 L60 66 L58 55Z", "#8b4a57", 1.8),
        blob(55, 57, 1.5, 1.5, "#f0d18a", 1, 2), blob(55, 63, 1.5, 1.5, "#f0d18a", 1, 3),
        line("M37 80 l3 -5 M68 76 l2 5", "#4e2836", 1.6),
    ]
    bow = [path("M56 46 Q47 39 45 46 Q45 54 55 49Z", "#b34e47", 2), path("M57 46 Q66 38 70 45 Q70 53 58 49Z", "#c25a4f", 2),
           blob(56.5, 47, 3.2, 3.4, "#8f3b3b", 1.8, 5)]
    hx, hy = 58 + head_off[0], 33 + head_off[1]
    skull = [
        path(f"M{hx-13} {hy-5} Q{hx-12} {hy-15} {hx+2} {hy-14} Q{hx+17} {hy-13} {hx+16} {hy+1} "
             f"Q{hx+17} {hy+10} {hx+8} {hy+13} L{hx+3} {hy+11} Q{hx-9} {hy+12} {hx-12} {hy+4}Z", "#a2a873"),
        path(f"M{hx-13} {hy-6} L{hx-19} {hy+3} L{hx-12} {hy+1} L{hx-15} {hy+9} L{hx-8} {hy+3} L{hx-8} {hy-7}Z", "#5d4238", 2),
        line(f"M{hx-7} {hy+2} l5 1 M{hx-5} {hy} l0 4", "#6f7650", 1.4),
    ]
    if eyes == "shut":
        skull += [line(f"M{hx+4} {hy-3} q5 3 9 0", INK, 2), line(f"M{hx-7} {hy-4} l6 1", INK, 2)]
    elif eyes == "hurt":
        skull += [line(f"M{hx+4} {hy-6} l9 7 M{hx+13} {hy-6} l-9 7", INK, 2.2), line(f"M{hx-7} {hy-3} l5 -1", INK, 2)]
    else:
        skull += [blob(hx + 8, hy - 3, 6.2 if eyes == "fierce" else 5.6, 6, "#f5d77d", 1.8, 7, .05),
                  blob(hx + 9, hy - 3, 1.6, 2, INK, 0, 8), blob(hx - 4, hy - 4, 2.6, 2.4, "#e3cf8a", 1.4, 9)]
    skull += [line(f"M{hx+1} {hy+7} q5 2 10 -2 M{hx+4} {hy+6} l0 3 M{hx+8} {hy+5} l1 3", INK, 1.6)]
    hat_up = tw({7: [10, 7, 3, 0], 3: [2, 9, 6, 1], 6: [0, 6, 9, 2], 8: [6, 3, 1, 0]}.get(state, [0, 0, 0, 0]), f)
    hat_tilt = {7: -20, 3: 16, 4: -6 if f == 0 else 14}.get(state, -5 + wobble * 3)
    hat = [group([
        path(f"M{hx-11} {hy-12} L{hx-9} {hy-30} Q{hx+2} {hy-35} {hx+14} {hy-29} L{hx+13} {hy-11}Z", "#553044"),
        path(f"M{hx-11} {hy-18} Q{hx+2} {hy-15} {hx+13} {hy-17} L{hx+13} {hy-12} Q{hx+1} {hy-9} {hx-11} {hy-13}Z", "#a8484a", 2),
        path(f"M{hx-19} {hy-12} Q{hx} {hy-4} {hx+22} {hy-12} Q{hx+20} {hy-16} {hx+13} {hy-14} Q{hx} {hy-9} {hx-11} {hy-14} Q{hx-18} {hy-16} {hx-19} {hy-12}Z", "#553044", 2.4),
        path(f"M{hx-10} {hy-15} L{hx-22} {hy-13} L{hx-18} {hy-9} L{hx-24} {hy-6} L{hx-9} {hy-12}Z", "#a8484a", 1.8),
    ], f"translate(0 {-hat_up}) rotate({hat_tilt:.1f} {hx} {hy-14})")]

    def arm(x1, y1, x2, y2, hx_, hy_, angle=0):
        d = f"M{x1} {y1} Q{(x1+x2)/2+3} {(y1+y2)/2+5} {x2} {y2}"
        return [line(d, INK, 9.4), line(d, "#70394a", 5.4), hand(hx_, hy_, 1, angle)]

    cane_pose = {4: [(34, 52, -55), (86, 52, -82), (96, 56, -90), (80, 68, -30)],
                 5: [(78, 40, -20), (60, 30, -55), (90, 52, -75), (80, 66, -20)],
                 6: [(78, 40, 0), (74, 22, 0), (84, 20, 10), (80, 66, 0)],
                 3: [(72, 60, 40), (50, 70, 80), (46, 74, 84), (78, 66, 10)]}.get(state)
    hx2, hy2, cane_angle = cane_pose[f] if cane_pose else (81 + a * .25, 65 + wobble, 0)
    cane = [group([
        line("M0 -4 L0 34", INK, 5.4), line("M0 -4 L0 34", "#8a5b41", 2.6),
        line("M0 -3 C0 -11 10 -11 9 -3", INK, 5.4), line("M0 -3 C0 -11 10 -11 9 -3", "#c29a63", 2.6),
    ], f"translate({hx2} {hy2}) rotate({cane_angle})")]
    far_hand = tw({5: [(28, 46), (20, 38), (14, 56), (30, 62)], 6: [(30, 40), (26, 20), (22, 18), (34, 56)],
                7: [(22, 48), (24, 54), (30, 62), (34, 66)]}.get(state, [(36 - b * .4, 68 + wobble)] * 4), f)
    back_arm = arm(45, 49, (45 + far_hand[0]) / 2 - 2, (49 + far_hand[1]) / 2 + 4, far_hand[0], far_hand[1], 95)
    detached = state == 5 and f in (1, 2)
    if detached:
        back_arm = [line("M45 49 Q36 56 34 62", INK, 9.4), line("M45 49 Q36 56 34 62", "#70394a", 5.4),
                    hand(16 if f == 1 else 8, 38 if f == 1 else 28, 1.15, -130)]
    front = arm(63, 50, 74, 62, hx2 + 1, hy2 + 1, 60)
    extra = []
    if state == 6:
        for i, x in enumerate((12, 30, 92, 106)):
            rise = tw([2, 13, 22, 10], f) * (1 - (i % 2) * .3)
            extra += [hand(x, 100 - rise, 1.1, -92), blob(x, 101, 9, 3.2, "#7a5a41", 1.8, 40 + i, .25)]
    if state == 8 and f < 2:
        extra += [line("M40 24 l-7 -6 M76 22 l6 -7", "#c7c08f", 2.4)]
    lean, sx, sy, lift, dx = motion(state, f)
    if state == 3:
        lean = tw([-14, 36, 46, 8], f)
    hunch = 5 if state < 3 else 0
    upper = back_arm + coat + bow + posed(skull + hat, 58, 46, lean=hunch + lurch * .6) + cane + front
    parts = back_arm[:0] + feet + posed(upper, 56, 72, lean=lurch, lift=-dip) + extra
    if state in (1, 2):
        lean, lift = (4 if state == 1 else 13), 0
    return posed(posed(parts, 56, 100, lean * .9, sx, sy, lift, dx), 56, 100, sx=.95, sy=.95)


# ---------------------------------------------------------------- Brick pieces
CLAY, DARK_CLAY, MOSS = "#93584a", "#6d3f39", "#7d7d3c"


def stone(seed, pts, rune):
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    cx, cy = sum(xs) / len(xs), sum(ys) / len(ys)
    face = "M" + " L".join(f"{x} {y}" for x, y in pts) + "Z"
    inner = "M" + " L".join(f"{cx+(x-cx)*.72:.1f} {cy+(y-cy)*.72-2:.1f}" for x, y in pts) + "Z"
    runes = {
        0: f"M{cx-5} {cy} q5 -9 10 0 q-4 9 -10 0 M{cx-1} {cy} l2 0",
        1: f"M{cx-4} {cy-6} l8 0 l-6 6 l7 6",
        2: f"M{cx+4} {cy-6} q-12 1 -6 7 q10 3 1 6 M{cx-2} {cy-2} l8 0",
        3: f"M{cx-5} {cy-5} l5 10 l6 -10 M{cx-3} {cy-1} l7 0",
    }
    out = [path(face, DARK_CLAY, 2.8), path(inner, CLAY, 0),
           line(f"M{min(xs)+6} {cy+7} l6 2 l1 5", DARK_CLAY, 1.6), blob(cx + 6, cy + 5, 2, 1.6, "#b57762", 0, seed)]
    if rune is not None:
        out += [line(runes[rune], "#e6a85c", 2.6)]
    return out


def brick_pieces():
    pieces = {
        "brick_s0": stone(1, [(5, 10), (21, 4), (32, 9), (33, 27), (20, 33), (7, 28)], 1) + [blob(12, 8, 9, 5, MOSS, 2, 2, .25)],
        "brick_s1": stone(2, [(6, 9), (18, 4), (33, 8), (31, 25), (23, 33), (8, 29), (4, 19)], 0),
        "brick_s2": stone(3, [(7, 6), (24, 5), (34, 17), (28, 31), (13, 33), (4, 21)], 3),
        "brick_s3": stone(4, [(4, 12), (17, 5), (31, 10), (34, 23), (21, 34), (9, 29)], 2),
        "brick_s4": stone(5, [(9, 5), (28, 8), (32, 22), (22, 33), (6, 26), (4, 14)], None),
        "brick_s5": stone(6, [(5, 8), (25, 4), (33, 15), (30, 28), (14, 32), (6, 22)], None) + [blob(24, 9, 8, 5, MOSS, 2, 8, .25)],
    }
    for name, parts in pieces.items():
        svg(name, 38, 38, "".join(parts))
    for i, pts in enumerate([[(3, 7), (10, 3), (13, 10), (6, 13)], [(2, 4), (12, 5), (9, 12), (4, 10)], [(4, 3), (13, 8), (7, 13), (2, 8)]]):
        svg(f"brick_p{i}", 16, 16, path("M" + " L".join(f"{x} {y}" for x, y in pts) + "Z", CLAY, 2))
    core = [
        path("M9 16 L19 7 L34 6 L45 17 L46 33 L36 45 L19 46 L7 33Z", "#4f3135"),
        blob(26, 26, 14, 14, "#8c4a37", 0, 12, .12), blob(26, 26, 10.5, 10.5, "#e59a44", 2, 13, .1),
        blob(26, 25.5, 6.8, 6.8, "#ffd477", 0, 14, .12), blob(24.5, 23.5, 2.4, 2, "#fff0bd", 0, 15),
    ]
    svg("brick_core", 52, 52, "".join(core))
    top = [blob(16, 19, 13, 7, MOSS, 2.2, 31, .25, 11), blob(27, 16, 9, 7, "#8e8d45", 2, 32, .25),
           line("M22 14 q-2 -7 4 -10", "#5f6531", 2.4), blob(29, 5, 5, 3, "#8e8d45", 1.6, 33, .15)] + flower(14, 10, 3.4, 34)
    svg("brick_flower", 40, 28, "".join(top))


def brick_static():
    """Assembled pose for portraits and the journal."""
    layout = [("s4", 33, 2), ("s0", 12, 14), ("s1", 52, 13), ("s2", 8, 42), ("s3", 56, 43), ("s5", 33, 62)]
    body = []
    for name, x, y in layout:
        inner = (DEST / f"brick_{name}.svg").read_text(encoding="utf-8")
        body.append(group([inner[inner.index(">") + 1:-6]], f"translate({x} {y})"))
    for name, x, y in [("core", 26, 26), ("flower", 30, -6)]:
        inner = (DEST / f"brick_{name}.svg").read_text(encoding="utf-8")
        body.append(group([inner[inner.index(">") + 1:-6]], f"translate({x} {y})"))
    svg("order_brick_portrait", 104, 108, group(body, "translate(1 8)"))
    sheet("order_brick", [[group(body, "translate(1 8)")]] * 4, 112, 112, 1)


# ---------------------------------------------------------------- Mole extended
def mole_sheet():
    source = Path("art_source/007a.py").read_text(encoding="utf-8").split("def write(")[0]
    env = {}
    exec(source, env)
    mole = env["mole"]

    def parts(t=0.0, blink=False, head=(0, 0), left=(0, 0, 0), right=(0, 0, 0)):
        p = mole(t, blink)
        body = p[0:8]
        face = group([p[8]], f"translate({head[0]} {head[1]})")
        la = group([p[9], p[11]], f"translate({left[0]} {left[1]}) rotate({left[2]} 42 56)")
        ra = group([p[10]], f"translate({right[0]} {right[1]}) rotate({right[2]} 70 56)")
        return body + [face, la, ra]

    def place(items, lean=0, sx=1.0, sy=1.0, lift=0, dx=0, spin=0):
        return posed(items, 46, 73, lean, sx, sy, lift, dx, spin, 48)

    def soil(x, y, w, seed):
        return [blob(x, y, w, w * .34, "#7c573c", 2, seed, .2, 11), blob(x - w * .25, y - w * .2, w * .5, w * .22, "#97704b", 0, seed + 1, .25),
                blob(x + w * .5, y - w * .15, w * .2, w * .16, "#8d8177", 1.4, seed + 2, .25, 6)]

    def flecks(seed, n=6, y=66, spread=34, size=2.6):
        r = Random(seed)
        return [blob(46 + r.uniform(-spread, spread), y - r.uniform(0, 26), size * r.uniform(.6, 1.4), size * r.uniform(.5, 1.1),
                     r.choice(["#8b6344", "#a57b52", "#6f4d38"]), 1.2, seed + i, .3, 6) for i in range(n)]

    def dust(x, y, s, seed):
        return [blob(x, y, s, s * .7, "#d6bd93", 1.4, seed, .22, 9, "#8d6f55"), blob(x - s, y + 2, s * .65, s * .5, "#c9ad84", 1.4, seed + 1, .22, 8, "#8d6f55")]

    def cycle(state, i):
        if state == 0:
            return place(parts(head=(0, tw([0, .8, 1.4, .5], i)), left=(0, 0, tw([0, 5, 9, 3], i)),
                               right=(0, 0, tw([0, -4, -7, -2], i)), blink=i == 3))
        fast = 1 if state == 1 else 1.6
        angle = i * pi / 2
        p = mole(0, False)
        feet = [group([p[k]], f"translate({gait(i, offset, 6 * fast, 0)[0]:.1f} {-gait(i, offset, 0, 7 * fast)[1]:.1f})")
                for k, offset in ((0, 0), (1, pi))]
        claw = 26 * fast * sin(angle)
        moved = parts(head=(sin(angle) * 2 * fast, -abs(cos(angle)) * 2), left=(sin(angle) * 6 * fast, -max(0, sin(angle)) * 6, -claw),
                      right=(-sin(angle) * 6 * fast, -max(0, -sin(angle)) * 6, -claw))
        waddle = sin(angle) * 8 + (0 if state == 1 else 10)
        return feet + place(moved[2:], lean=waddle, lift=abs(sin(angle)) * 3 * fast, sy=1 if state == 1 else .93, sx=1 if state == 1 else 1.06)

    sheet("order_mole_move", [[group(cycle(s, Phase(i / 2)), "translate(46 73) scale(.88) translate(-46 -73)")] if s == 2 else cycle(s, Phase(i / 2))
                              for s in range(3) for i in range(8)], 96, 84, cols=8)
    frames = [cycle(s, i) for s in range(3) for i in range(4)]
    # 3 Scramble: belly to the floor, claws alternating, goggles bouncing.
    for f in range(4):
        k = tw([1, -1, 1, -1], f)
        bounce = tw([-4, 2, -3, 1], f)
        frames.append(dust(6 - f, 68 - f, 7 + f % 2 * 2, 200 + f) + place(
            parts(head=(4, bounce), left=(k * 9, -max(0, k) * 6, -k * 22), right=(-k * 8 + 4, -max(0, -k) * 7, k * 24)),
            lean=9 + k * 2, sx=1.18, sy=.66, dx=3))
    # 4 Attack: wind back, rake across, follow through, recover.
    rake = [((-4, -5, -35), -12), ((6, -12, 20), 8), ((14, -1, 62), 16), ((5, 2, 18), 4)]
    for f, (arm, lean) in enumerate(rake):
        slash = []
        if f in (1, 2):
            slash = [line(f"M{70+f*3} {30+i*8} q18 6 {14-i*2} {24}", "#3f2a2c", 5.4) + line(f"M{70+f*3} {30+i*8} q18 6 {14-i*2} {24}", "#f0dbae", 2.6) for i in range(3)]
        frames.append(place(parts(right=arm, left=(0, 0, -arm[2] * .3)), lean=lean, sx=1.02 if f != 2 else 1.12, sy=1 if f != 2 else .92) + slash)
    # 5 Ability: rear up with both claws, slam the floor.
    for f, (ay, sy, lift) in enumerate([(-8, .92, 0), (-22, 1.12, 8), (8, .78, 0), (2, .94, 0)]):
        frames.append(place(parts(head=(0, -2 if f == 1 else 2), left=(-3, ay, -30 if f == 1 else 10), right=(3, ay, 30 if f == 1 else -10)),
                            sy=sy, sx=2 - sy, lift=lift) + (soil(46, 72, 28, 310) + flecks(311, 7) if f == 2 else []))
    # 6 Ultimate: gather, roar upward, pound, settle.
    for f, (ay, sy, lift) in enumerate([(6, .76, 0), (-24, 1.14, 12), (-18, 1.1, 8), (6, .84, 0)]):
        frames.append(place(parts(head=(0, -3 if f in (1, 2) else 3), left=(-6, ay, -45 if f in (1, 2) else 15), right=(6, ay, 45 if f in (1, 2) else -15)),
                            sy=sy, sx=2 - sy, lift=lift) + (flecks(400 + f, 9, 72, 42, 3.4) if f else []))
    # 7 Hurt.
    for f, lean in enumerate([-24, -16, -9, -3]):
        frames.append(place(parts(blink=f < 3, head=(-3 + f, 1), left=(-6 + f, -5 + f, -26), right=(5 - f, -6 + f, 24)), lean=lean, sy=.92 + f * .025, dx=-4 + f))
    # 8 Recover: shake the soil off.
    for f, lean in enumerate([13, -13, 9, 0]):
        frames.append(place(parts(blink=f < 3, head=(lean * .25, 0)), lean=lean, sx=1.08 - f * .025, sy=.93 + f * .023)
                      + (flecks(500 + f, 9 - f * 2, 52, 40) if f < 3 else []))
    # 9 Entry: crouch, leap, somersault, somersault.
    frames.append(place(parts(head=(0, 5), left=(-4, 4, 12), right=(4, 4, -12)), sx=1.2, sy=.68) + dust(14, 70, 7, 600) + dust(80, 71, 6, 602))
    frames.append(place(parts(head=(0, -3), left=(-5, -12, -34), right=(5, -13, 34)), sx=.9, sy=1.14, lift=16) + dust(46, 71, 10, 604))
    frames.append(place(parts(left=(10, 2, -40), right=(-10, 2, 40)), sx=.94, sy=.94, lift=17, spin=115))
    frames.append(place(parts(left=(6, -4, -20), right=(-6, -4, 20)), sx=.94, sy=.94, lift=19, spin=235))
    # 10 Headfirst dive, bulging arrival, eruption, landing.
    frames.append([group(place(parts(left=(8, 6, -8), right=(-8, 6, 8)), sy=1.1, sx=.9, lift=-6, spin=180), "translate(0 12) scale(1 .82) translate(0 4)")]
                  + soil(46, 74, 30, 700) + flecks(701, 9, 72, 30, 3))
    frames.append([group(parts(head=(0, -2))[8:9], "translate(2 30)")] + soil(46, 70, 34, 710) + soil(30, 74, 16, 714) + flecks(712, 4, 66, 24))
    frames.append(flecks(720, 13, 76, 40, 3.6) + place(parts(head=(0, -3), left=(-9, -13, -52), right=(9, -14, 52)), sx=.92, sy=1.13, lift=15) + soil(46, 75, 26, 722))
    frames.append(place(parts(blink=True, head=(0, 3), left=(-7, 3, 22), right=(7, 3, -22)), sx=1.2, sy=.74) + soil(18, 73, 10, 730) + soil(74, 73, 11, 733) + dust(10, 68, 6, 736))
    sheet("order_mole", frames, 96, 84)


# ---------------------------------------------------------------- Excavated earth
def earth():
    r = Random(7007)
    for i in range(4):
        pts = [(12 + cos(a * 2 * pi / 7) * r.uniform(5, 11), 11 + sin(a * 2 * pi / 7) * r.uniform(4, 9)) for a in range(7)]
        svg(f"dirt_clod{i}", 24, 22, path(closed(pts), "#8b6344", 2) + blob(10, 8, 4.5, 2.6, "#b08660", 0, 80 + i, .25, 6)
            + blob(15, 14, 3, 2, "#6c4a35", 0, 90 + i, .25, 6))
    for i, pts in enumerate([[(3, 14), (6, 5), (14, 3), (21, 10), (17, 18), (7, 19)], [(2, 12), (10, 4), (19, 6), (22, 15), (11, 19)],
                             [(5, 6), (16, 4), (21, 12), (14, 19), (4, 15)]]):
        face = "M" + " L".join(f"{x} {y}" for x, y in pts) + "Z"
        svg(f"dirt_stone{i}", 24, 22, path(face, "#8f857a", 2) + line(f"M{pts[0][0]+4} {pts[0][1]-3} l5 -4 l5 2", "#c4b9a5", 1.8))
    for i in range(3):
        body = [path(f"M4 46 C10 {30-i*3} 22 {34+i} 28 {22+i*2} C36 {8+i*3} 52 {20-i*2} 60 {14+i*2} C72 {7+i} 80 {28-i} 90 {25+i} C102 {22} 108 {38} 116 46 C96 {58+i} 28 {59-i} 4 46Z", "#80593e"),
                path(f"M16 45 C24 {34} 34 40 40 {28+i} C48 {18+i} 57 29 65 {24} C76 {20+i*2} 80 36 92 {34} Q101 37 104 45 C78 51 40 52 16 45Z", "#9c7450", 0),
                path(f"M30 36 q8 -12 17 -9 q-3 7 -17 9Z M67 30 q10 -5 17 6 q-9 3 -17 -6Z", "#b99065", 0),
                line(f"M14 48 q14 5 27 2 M62 53 q18 1 33 -6 M50 17 q3 9 -2 16 l7 8", "#5d3f30", 2.2)]
        for j in range(5):
            x, y = r.uniform(12, 106), r.uniform(36, 52)
            body.append(blob(x, y, r.uniform(3, 7), r.uniform(2.4, 4.6), r.choice(["#8b6344", "#a17a55", "#8f857a"]), 1.8, 120 + i * 9 + j, .25, 6))
        svg(f"dirt_mound{i}", 120, 62, "".join(body))
    for i in range(3):
        body = [blob(32, 16, 27, 10, "#7a5540", 0, 200 + i, .38, 13), blob(29 + i * 3, 14, 15, 6, "#93704f", 0, 210 + i, .35, 9)]
        for j in range(5):
            body.append(blob(r.uniform(8, 56), r.uniform(6, 27), r.uniform(1.8, 4), r.uniform(1.4, 2.8), "#a78059", 1.2, 220 + i * 7 + j, .3, 6))
        svg(f"dirt_patch{i}", 64, 32, "".join(body))
    for i in range(3):
        svg(f"dirt_dust{i}", 40, 32, blob(21, 18, 13, 9, "#d8c098", 1.6, 300 + i, .24, 11, "#8d6f55")
            + blob(11, 21, 8, 6, "#cdb189", 1.6, 310 + i, .24, 8, "#8d6f55") + blob(27, 11, 8, 6, "#e2ceaa", 1.4, 320 + i, .24, 8, "#8d6f55"))


# ---------------------------------------------------------------- World replacements
RUGS = {"inn": ("#86483c", "#d6b173", "#6f7a5c"), "kettle": ("#587066", "#d9bd83", "#3f5650"),
        "library": ("#87463a", "#d0a86c", "#64704f"), "shop": ("#744f5a", "#d8b47a", "#647a6c"),
        "workshop": ("#666243", "#cdb47a", "#4f5a4c")}


def rooms():
    r = Random(33)
    for name, (field, gold, rim) in RUGS.items():
        def ring(rx, ry, n=17, k=.055, dy=0):
            return closed([(652 + cos(i * 2 * pi / n) * rx * (1 + r.uniform(-k, k)) + (14 if 3 < i < 7 else 0),
                            462 + dy + sin(i * 2 * pi / n) * ry * (1 + r.uniform(-k, k))) for i in range(n)])
        body = [path(ring(308, 113), rim, 9), path(ring(281, 98), gold, 0), path(ring(264, 87), field, 4)]
        for i in range(15):
            side = -1 if i % 2 else 1
            y = 422 + (i // 2) * 12 + r.uniform(-3, 3)
            x = 652 + side * (304 - abs(y - 462) * .75)
            body.append(line(f"M{x} {y} q{side*13} {r.uniform(-4,4)} {side*24} {r.uniform(-2,7)}", gold, 5))
        # Worn weave strokes and a small stitched motif keep the centre hand made.
        for x, y, w in [(470, 436, 46), (540, 515, 62), (744, 418, 54), (792, 492, 34)]:
            body.append(line(f"M{x} {y} q{w/2} {r.uniform(-7,7)} {w} {r.uniform(-3,4)}", gold, 3, .34))
        body.append(line("M615 462 q17 -24 37 -5 q16 -22 35 1 q-13 27 -35 23 q-24 3 -37 -19", gold, 5, .55))
        # Window: a lopsided arch with leaning mullions replaces the drawn circle.
        frame = closed([(548, 250), (545, 160), (561, 92), (603, 51), (652, 45), (700, 62), (727, 106), (736, 176), (731, 251), (690, 263), (641, 256), (593, 265)])
        glass = closed([(570, 232), (568, 160), (581, 101), (613, 73), (652, 67), (690, 80), (709, 116), (714, 176), (710, 233), (666, 239), (620, 234)])
        body += [path(frame, "#6d3f34", 7), path(glass, "#fbd985", 5),
                 path("M580 228 L579 176 Q617 190 646 184 L645 233 Q610 228 580 228Z", "#f3c873", 0),
                 line("M642 70 Q636 138 648 235", "#6d3f34", 9), line("M570 164 Q626 150 712 160", "#6d3f34", 9),
                 line("M668 105 l13 -17", "#fff3c4", 7),
                 path("M537 252 Q640 244 741 250 L744 266 Q645 262 540 270Z", "#8a5540", 6),
                 line("M563 259 l24 -1 M690 257 l19 1", "#b17a55", 3)]
        svg(f"over_{name}", 1280, 720, "".join(body), 1)


def bells():
    for i, size in enumerate((13, 24, 18)):
        y = 70 - size
        body = [blob(52, 94, 30, 7, "#2a1c2655", 0, 400 + i, .12),
                path("M34 95 Q52 82 72 94 Q53 101 34 95Z", "#7a4636", 4),
                line(f"M52 {y+size} Q50 {y+size+10} 53 90", INK, 8), line(f"M52 {y+size} Q50 {y+size+10} 53 90", "#8a5a3e", 3.4),
                path(f"M{52-size*1.14} {y+size*.82} C{52-size*.84} {y+size*.2} {52-size} {y-size*.86} {53} {y-size*1.02} "
                     f"C{52+size*.98} {y-size*.92} {52+size*.82} {y+size*.14} {52+size*1.2} {y+size*.74} Q{54} {y+size*1.18} {52-size*1.14} {y+size*.82}Z", "#eda94c", 4.6),
                path(f"M{52+size*.3} {y-size*.8} Q{52+size*.9} {y-size*.2} {52+size*.94} {y+size*.7} Q{52+size*.5} {y+size*.86} {52+size*.2} {y+size*.8}Z", "#c97d3d", 0),
                line(f"M{52-size*.54} {y+size*.3} q{-size*.06} {-size*.7} {size*.38} {-size*.9}", "#ffe09a", 3.6),
                blob(52, y + size * .93, size * .26, size * .22, "#6d3f34", 3, 410 + i, .14),
                blob(53, y - size * 1.1, 4.4, 4, "#8a5a3e", 2.6, 420 + i, .18)]
        svg(f"bell{i}", 104, 112, "".join(body), 1)


def dummy():
    def one(tilt, sx, sy, face):
        body = [line("M40 70 Q38 60 41 46", INK, 9), line("M40 70 Q38 60 41 46", "#8a5b3e", 4.6),
                path("M22 74 Q30 66 41 70 Q52 65 60 73 Q50 77 41 75 Q31 78 22 74Z", "#7a4c36", 2.4),
                line("M20 44 Q40 40 62 45", INK, 7), line("M20 44 Q40 40 62 45", "#a8734a", 3.4),
                path(closed([(27, 44), (29, 32), (38, 27), (51, 30), (55, 42), (52, 54), (41, 58), (30, 55)]), "#d9b77a", 2.6),
                path(closed([(33, 43), (37, 35), (45, 35), (50, 42), (47, 50), (38, 51)]), "#b5604a", 1.8),
                path(closed([(39, 43), (42, 40), (46, 43), (43, 47)]), "#efd9a2", 1.4),
                path("M31 25 Q29 9 40 9 Q52 8 50 23 Q41 30 31 25Z", "#d9b77a", 2.4),
                line(face, INK, 2.2), line("M33 11 l-4 -6 M40 9 l0 -7 M47 11 l5 -5", "#b98d4e", 2.6),
                line("M20 44 l-6 -3 M21 45 l-5 5 M61 45 l7 -3 M60 46 l5 5", "#c99a52", 2.4),
                line("M29 33 l6 3 M46 52 l5 -3", "#8d6a45", 1.6)]
        return posed(body, 40, 74, tilt, sx, sy)
    idle = "M35 18 l3 1 M43 19 l3 -1"
    hurt = "M34 16 l5 5 M39 16 l-5 5 M42 16 l5 5 M47 16 l-5 5"
    frames = [(0, 1, 1, idle), (1.5, 1, 1.01, idle), (-1.5, 1.01, .99, idle), (-6, 1.04, .94, idle), (9, .96, 1.04, hurt), (15, 1.05, .93, hurt), (48, 1.05, .86, hurt)]
    body = "".join(group(one(*frame), f"translate({i*80} 0)") for i, frame in enumerate(frames))
    svg("training_dummy", 560, 80, body, 1)


def room_props():
    """Same pixel footprint as the sprites they replace, so placement is unchanged."""
    def gear(x, y, r, seed):
        pts = []
        for i in range(16):
            a = i * pi / 8 + seed * .3
            k = r * (1.0 if i % 2 else 1.24) * (1 + .05 * sin(i * 2.3 + seed))
            pts.append((x + cos(a) * k, y + sin(a) * k * .96))
        return [path(closed(pts), "#5a3b37", 2.4), blob(x, y, r * .68, r * .65, "#c88a46", 2, seed, .08),
                blob(x + .6, y + .4, r * .26, r * .25, "#e8d29a", 1.6, seed + 1, .12)]
    svg("prop_bed", 96, 88, "".join([
        path("M11 41 Q45 36 85 40 Q89 58 84 71 Q50 75 12 72 Q8 56 11 41Z", "#8a5a3f"),
        path("M14 40 Q47 35 83 40 Q84 52 81 62 Q48 66 15 63Z", "#e3cf9f", 2.2),
        path("M18 43 Q30 39 40 44 Q42 52 38 58 Q27 61 19 57 Q15 50 18 43Z", "#f3e3b6", 2),
        path("M44 39 Q64 36 83 41 Q86 54 81 65 Q63 70 45 66 Q50 52 44 39Z", "#a94a3d", 2.4),
        line("M55 41 q3 12 1 23 M68 40 q-2 14 2 26", "#d08a4c", 3),
        line("M12 72 l2 7 M84 71 l-1 8", INK, 5)]), 1)
    svg("prop_junk", 96, 88, "".join([
        path("M13 50 Q45 45 76 51 L78 74 Q46 79 12 75Z", "#8b5a3c"),
        line("M14 59 Q45 55 76 60 M13 67 Q45 64 77 68", "#5f3d30", 2), line("M24 51 l1 24 M65 51 l-1 25", "#6e4634", 2.4),
        *gear(33, 41, 14, 1), *gear(58, 55, 12, 4), *gear(56, 21, 9, 7)]), 1)
    svg("prop_map", 96, 88, "".join([
        path("M14 22 Q46 17 82 21 Q86 45 81 68 Q48 72 15 69 Q11 46 14 22Z", "#7b4f39"),
        path("M19 27 Q47 23 77 26 Q80 45 76 63 Q48 66 20 64 Q17 46 19 27Z", "#ead19c", 1.8),
        line("M27 34 Q40 40 56 39 Q50 46 36 52 Q48 58 66 55", "#4d7a70", 3.6),
        blob(64, 36, 5, 4.6, "#a94a3d", 1.8, 5, .14),
        line("M25 58 l4 -4 M30 59 l3 -5 M68 46 l5 2", "#9a7c52", 1.4),
        blob(48, 20, 2.6, 2.4, "#5a3b37", 1.4, 8, .15)]), 1)
    svg("prop_lamp", 96, 88, "".join([
        line("M48 78 Q46 58 49 39", INK, 8), line("M48 78 Q46 58 49 39", "#7d5038", 3.6),
        path("M38 79 Q47 73 58 78 Q53 83 41 82Z", "#5a3b37", 2),
        path("M39 22 Q48 19 57 23 Q58 32 55 40 Q48 42 41 39 Q38 31 39 22Z", "#5a3b37"),
        path("M43 25 Q49 23 53 26 Q54 32 51 36 Q47 37 44 35 Q42 30 43 25Z", "#f4cf72", 1.4),
        path("M34 23 Q42 17 47 11 Q53 16 62 22 Q50 25 34 23Z", "#6d4238", 2.2)]), 1)
    svg("prop_seat", 96, 88, "".join([
        blob(48, 53, 27, 13, "#7a4636", 2.6, 11, .07, 11), blob(47, 48, 26, 12, "#a94a3d", 2.4, 12, .08, 11),
        blob(47, 47, 18, 7.5, "#bb5c47", 1.2, 13, .1, 10, "#7a3a33"),
        *[blob(x, y, 2.5, 2, "#4a2c2c", 1, 20 + i, .15) for i, (x, y) in enumerate([(41, 45), (52, 44), (42, 51), (53, 50)])],
        line("M41 45 L53 50 M52 44 L42 51", "#e3cf9f", 1.3)]), 1)


if __name__ == "__main__":
    for hero, draw, cell in (("toaster", toaster, (112, 112)), ("turtle", turtle, (112, 112)), ("zombie", zombie, (112, 112))):
        frames = [draw(state, f, state == 0 and f == 3) for state in range(9) for f in range(4)]
        sheet("order_" + hero, frames, *cell)
        move_sheet("order_" + hero, draw, cell)
        svg(f"order_{hero}_portrait", 108, 108, group(draw(0, 0), "translate(-2 2)"))
    brick_pieces()
    brick_static()
    mole_sheet()
    earth()
    rooms()
    bells()
    dummy()
    room_props()
    print("007B art written")
