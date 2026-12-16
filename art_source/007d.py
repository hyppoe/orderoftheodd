"""Original 007D contours: DJ, Necromancer, Hyppoe and their effects. SVG only.
Sheets are four frames per row: idle, walk, sprint, dodge, attack, ability,
ultimate, hurt, recover."""
import importlib.util
from math import sin, cos, pi, atan2
from pathlib import Path

spec = importlib.util.spec_from_file_location("base", Path(__file__).with_name("007b.py"))
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
path, line, group, closed, blob, svg, sheet, posed = (base.path, base.line, base.group, base.closed,
                                                      base.blob, base.svg, base.sheet, base.posed)
INK = base.INK


def mood(state, f, blink):
    if state == 7:
        return "hurt"
    if blink or state == 8 and f < 2:
        return "shut"
    if state in (4, 5) and f in (1, 2) or state == 6:
        return "fierce"
    return "open"


def pick(state, f, table, default=0):
    return base.tw(table[state], f) if state in table else default


def ribbon(a, b, c, d, width, fill):
    """A tapering cloth ribbon along a bezier: inked underlay, then colour."""
    curve = f"M{a[0]:.1f} {a[1]:.1f} C{b[0]:.1f} {b[1]:.1f} {c[0]:.1f} {c[1]:.1f} {d[0]:.1f} {d[1]:.1f}"
    return [line(curve, INK, width + 3.6), line(curve, fill, width)]


# ---------------------------------------------------------------- DJ
WHITE, LILAC, PLUM, VIOLET, BRASS, BRASS_DARK, RED = "#f6efe2", "#cbb4d6", "#4a2f4c", "#7a5590", "#e9b54d", "#b07c32", "#b6434e"


def note(x, y, s, color):
    return group([line("M3 8 L3 -6 q7 2 6 9", INK, 4.2), line("M3 8 L3 -6 q7 2 6 9", color, 2),
                  blob(0, 9, 4.4, 3.5, color, 1.6, 3)], f"translate({x:.1f} {y:.1f}) scale({s})")


def record(x, y, spin, squash=.62, tilt=-18):
    glint = (cos(spin), sin(spin))
    return group([
        blob(0, 0, 13.5, 13.5 * squash, "#3a2a36", 2.4, 4, .02, 12),
        line(f"M-10 0 C-10 {-7*squash*1.4:.1f} 10 {-7*squash*1.4:.1f} 10 0 C10 {7*squash*1.4:.1f} -10 {7*squash*1.4:.1f} -10 0", "#6d5668", 1.1),
        blob(0, 0, 4.6, 4.6 * squash, BRASS, 1.4, 5, .03),
        blob(glint[0] * 8, glint[1] * 8 * squash, 2.6, 1.4, "#a98fb0", 0, 6),
        blob(0, 0, 1.1, 1.1 * squash, INK, 0, 7),
    ], f"translate({x:.1f} {y:.1f}) rotate({tilt})")


def horn(x, y, angle, swell):
    """The gramophone bell: the DJ's crest, flaring up and back."""
    bell = f"M0 0 C-4 -10 -10 -16 -20 -18 C-{30+swell} -22 -{32+swell} -36 -{24+swell} -40 C-14 -{46+swell} 6 -{40+swell} 8 -28 C10 -20 8 -8 8 -2Z"
    return group([
        path(bell, BRASS),
        path(f"M-{27+swell} -37 C-18 -{44+swell} 2 -{38+swell} 4 -28 C-4 -22 -20 -24 -{27+swell} -37Z", "#6e4a2a", 1.8),
        path("M-20 -34 C-12 -38 -2 -34 0 -28 C-6 -26 -15 -28 -20 -34Z", "#4a2f2c", 0),
        line("M-18 -19 C-8 -20 -2 -14 2 -4 M-6 -25 C0 -20 4 -12 6 -4 M-28 -26 C-22 -18 -12 -14 -4 -6", BRASS_DARK, 1.6),
        line(f"M-{29+swell} -33 C-24 -{44+swell} -10 -{45+swell} 0 -38", "#f8dc8f", 2.4),
    ], f"translate({x:.1f} {y:.1f}) rotate({angle:.1f})")


def top_hat(x, y, angle):
    return group([
        path("M-11 0 L-10 -17 Q0 -21 11 -17 L10 0Z", PLUM),
        path("M-10.6 -8 Q0 -11 10.6 -8 L10.4 -2 Q0 -5 -10.4 -2Z", BRASS, 1.6),
        path("M2 -7 q7 -6 8 0 q-1 6 -8 1 q-7 6 -8 1 q1 -7 8 -2Z", BRASS, 1.3),
        path("M-18 1 Q0 -5 18 1 Q19 6 11 5 Q0 2 -11 5 Q-19 6 -18 1Z", PLUM),
        line("M-7 -15 Q-2 -17 3 -16", "#7d5a80", 1.6),
    ], f"translate({x:.1f} {y:.1f}) rotate({angle:.1f})")


def dj(state, f, blink=False):
    eyes = mood(state, f, blink)
    wave = sin(f * pi / 2)
    beat = base.tw([0, 1, 0, .5], f)
    hover = 9 + pick(state, f, {0: [0, 3, 0, 2], 3: [0, 9, 12, 3], 6: [0, 9, 14, 4], 7: [2, 4, 2, 0], 8: [-4, -2, 1, 0]}, beat * 4)
    lean = pick(state, f, {1: [5, 8, 5, 8], 2: [19, 23, 19, 23], 3: [-16, 30, 40, 8], 4: [-11, 9, 13, 2], 7: [-24, -16, -9, -3], 6: [0, -9, 8, 0]}, 0)
    trail = pick(state, f, {1: [7, 10, 7, 10], 2: [18, 23, 18, 22], 3: [-8, 24, 28, 9], 7: [-12, -8, -4, 0]}, 0)
    s = lambda i: sin(f * pi / 2 + i * 1.7) * (5 + (state == 2) * 3 + (state == 6) * 4)
    spin = f * 1.7 + state
    swell = pick(state, f, {0: [0, 1, 0, 0], 4: [-2, 4, 5, 1], 5: [-1, 5, 7, 2], 6: [2, 7, 9, 3]}, beat)
    tail = []
    for i, (ex, ey, w, color) in enumerate([(26, 84, 7, PLUM), (38, 96, 9, WHITE), (70, 94, 6, LILAC), (84, 78, 5, PLUM)]):
        tail += ribbon((56, 66), (50 - trail * .5 + s(i), 80), (ex - trail * .7 - s(i) * .7, 74 + i * 4),
                       (ex - trail * 1.5 + s(i + 1), ey - trail * .5 + s(i + 2) * .5), w, color)
    body = [path("M44 56 Q56 50 68 56 Q70 68 60 74 Q52 78 48 72 Q41 66 44 56Z", VIOLET),
            path("M50 58 L56 66 62 58 Q56 54 50 58Z", WHITE, 1.4),
            line("M47 66 q3 4 8 5 M66 62 q0 5 -4 8", PLUM, 1.6)]
    hx, hy = 56 + (wave * 2 if state == 1 else 0), 44 + pick(state, f, {0: [0, 1, 0, -1], 4: [-2, 2, 3, 0], 7: [-3, -1, 0, 0]}, 0)
    tilt = pick(state, f, {0: [-3, 4, -3, 2], 1: [-6, 6, -6, 6], 2: [8, 12, 8, 12], 4: [-10, 8, 11, 2], 7: [-18, -10, -4, 0], 6: [-8, 10, -12, 4]}, wave * 5)
    head = [path(f"M{hx-14} {hy+1} Q{hx-15} {hy-15} {hx+1} {hy-15} Q{hx+16} {hy-14} {hx+14} {hy+2} Q{hx+12} {hy+15} {hx} {hy+14} Q{hx-12} {hy+14} {hx-14} {hy+1}Z", WHITE),
            path(f"M{hx-13} {hy+3} Q{hx-8} {hy+12} {hx+2} {hy+12} Q{hx-7} {hy+16} {hx-11} {hy+9}Z", LILAC, 0)]
    if eyes == "shut":
        head.append(line(f"M{hx-7} {hy} q3 3 7 0 M{hx+5} {hy} q3 3 7 0", INK, 2.2))
    elif eyes == "hurt":
        head.append(line(f"M{hx-7} {hy-4} l6 4 l-6 3 M{hx+11} {hy-4} l-6 4 l6 3", INK, 2.3))
    else:
        h = 4.6 if eyes == "fierce" else 3.8
        head += [blob(hx - 2, hy - 1, 2.6, h, INK, 0, 3, .04), blob(hx + 8, hy - 1, 2.4, h - .3, INK, 0, 4, .04),
                 blob(hx - 2.8, hy - 2.6, .9, 1.1, WHITE, 0, 5), blob(hx + 7.2, hy - 2.6, .9, 1.1, WHITE, 0, 6)]
        if eyes == "fierce":
            head.append(line(f"M{hx-7} {hy-8} l7 3 M{hx+13} {hy-8} l-7 3", INK, 2.2))
    singing = state in (5, 6) or state == 4 and f in (1, 2) or state == 0 and f == 1
    head.append(blob(hx + 4, hy + 7, 2.6, 3.4 if singing else 1.2, "#5a2f42", 1.4, 8, .08))
    head.append(blob(hx - 7, hy + 5, 2.4, 1.4, "#e7a5a8", 0, 9))
    bow = group([path("M0 0 L-12 -6 Q-15 0 -12 7Z", RED), path("M0 0 L12 -6 Q15 0 12 7Z", RED),
                 line("M-9 -2 L-4 0 M9 -2 L4 0", "#8d2f3c", 1.3), blob(0, 0, 3.4, 4, "#cf5c62", 1.8, 2)],
                f"translate({hx+1} {hy+17}) rotate({tilt*.6:.1f})")
    # Ribbon arms: record in the rear hand, trumpet in the fore hand.
    rear = pick(state, f, {4: [(24, 50), (30, 62), (28, 66), (28, 58)], 5: [(30, 40), (24, 30), (22, 34), (26, 50)],
                            6: [(22, 36), (16, 22), (24, 16), (24, 40)], 7: [(20, 38), (22, 46), (26, 52), (28, 56)]},
                (27 - trail * .3, 58 + wave * 4))
    fore = pick(state, f, {4: [(76, 52), (92, 56), (96, 58), (84, 62)], 5: [(78, 46), (90, 38), (94, 42), (82, 56)],
                            6: [(80, 44), (94, 24), (88, 18), (84, 46)]}, (83 - trail * .2, 66 - wave * 3))
    arms = ribbon((48, 60), (38, 72), (rear[0] + 6, rear[1] + 14), rear, 5.4, WHITE)
    front = ribbon((64, 60), (74, 76), (fore[0] - 8, fore[1] + 14), fore, 5.4, WHITE)
    aim = pick(state, f, {4: [-14, 2, 6, -4], 5: [-20, -30, -26, -8], 6: [-30, -55, -68, -20]}, wave * 6)
    trumpet = group([line("M0 0 q-8 3 -10 10 q6 4 10 -2", BRASS_DARK, 3),
                     path("M-3 -2.6 L13 -3 Q17 -9 22 -10 Q26 0 22 10 Q17 9 13 3 L-3 2.6Z", BRASS),
                     blob(22, 0, 2.8, 9, "#7a522c", 1.6, 2, .02), blob(-4, 0, 3, 3.6, "#f8dc8f", 1.4, 3)],
                    f"translate({fore[0]:.1f} {fore[1]:.1f}) rotate({aim:.1f}) scale({1.08 if singing else 1})")
    notes = []
    if singing or state in (1, 2):
        count = 4 if state == 6 else (2 if singing else 1)
        for i in range(count):
            x = [88, 16, 94, 30][i] - (trail if i % 2 else 0)
            y = [30, 34, 12, 12][i] - (f * 3) % 9
            notes.append(note(x, y, .9, [RED, VIOLET, BRASS, WHITE][i]))
    crest = horn(hx - 8, hy - 2, pick(state, f, {1: [-4, 3, -4, 3], 2: [-14, -18, -14, -18], 4: [8, -8, -12, -2], 7: [-26, -18, -10, -2],
                                                  6: [4, -12, 10, 0]}, wave * 3), swell)
    hat = top_hat(hx + 8, hy - 13 - pick(state, f, {4: [0, 5, 2, 0], 6: [0, 8, 12, 3], 7: [9, 6, 3, 1]}, beat * 2), 12 + tilt)
    parts = tail + arms + [record(rear[0], rear[1] - 2, spin)] + [crest] + body + head + [bow, hat] + front + [trumpet]
    return posed(posed(parts, 56, 100, lean, lift=hover), 56, 100, sx=.81, sy=.81) + notes


# ---------------------------------------------------------------- Necromancer
ROBE, ROBE_DARK, HAT, BONE, BONE_SHADE, TAG, SOUL, SOUL_PALE = "#5d3f4c", "#3f2a39", "#54384a", "#eadfc4", "#bfa98c", "#d8b274", "#b97fd0", "#f1d8f6"


def skull(x, y, s, fill=WHITE):
    return group([blob(0, -1, 6.4, 6, fill, 1.6, 4, .05), path("M-3.6 3 L3.6 3 3 8 1 6.4 0 8.4 -1 6.4 -3 8Z", fill, 1.4),
                  blob(-2.5, -.5, 1.8, 2.1, INK, 0, 2), blob(2.6, -.5, 1.8, 2.1, INK, 0, 3), path("M0 2 L-1 4 L1 4Z", INK, 0)],
                 f"translate({x:.1f} {y:.1f}) scale({s})")


def soulfire(x, y, s, f):
    k = base.tw([0, 3, -1, -3], f)
    return group([
        path(f"M-9 4 Q-13 -6 -6 -9 Q-8 -16 {-1+k} -22 Q{0+k} -13 5 -12 Q{9+k} -18 {9+k} -23 Q16 -12 11 -3 Q14 5 4 9 Q-4 10 -9 4Z", SOUL, 2),
        path(f"M-5 3 Q-8 -5 -1 -9 Q{k} -14 {1+k} -16 Q4 -9 8 -7 Q10 3 2 6 Q-3 7 -5 3Z", SOUL_PALE, 0),
        skull(0, -1, .9),
    ], f"translate({x:.1f} {y:.1f}) scale({s:.2f})")


def soul_lantern(x, y, angle, f, lit=1.0):
    return group([
        line("M0 -9 q-4 0 -4 4 M0 -9 q4 0 4 4", INK, 2),
        path("M-9 -5 Q0 -11 9 -5 L7 -2 L-7 -2Z", "#6b4a42", 1.8),
        path("M-7 -2 L-8 15 Q0 18 8 15 L7 -2Z", "#8e5c7e", 2),
        blob(0, 7, 5.6 * lit, 7.4 * lit, SOUL_PALE, 0, 5, .1), skull(0, 6 + base.tw([0, .8, 0, -.8], f), .66, "#fbeefc"),
        line("M-3 -2 L-3.6 16 M3 -2 L3.6 16", "#5d3c44", 1.3),
        path("M-9 15 Q0 19 9 15 L8 19 Q0 22 -8 19Z", "#6b4a42", 1.8),
    ], f"translate({x:.1f} {y:.1f}) rotate({angle:.1f})")


def hanging_tag(x, y, swing, long=11):
    return group([line("M0 0 L0 4", INK, 1.2), path(f"M-3 4 L3 4 L3.4 {4+long} L.4 {2.4+long} L-3.2 {4.4+long}Z", TAG, 1.5),
                  line(f"M-1 7 l2 2 M1 7 l-2 2 M0 {11} v3", "#8a5a3a", 1)], f"translate({x:.1f} {y:.1f}) rotate({swing:.1f})")


def necromancer(state, f, blink=False):
    eyes = mood(state, f, blink)
    wave = sin(f * pi / 2)
    step = wave if state in (1, 2) else 0
    bob = abs(step) * (2.5 if state == 1 else 4) if state else base.tw([0, .8, 1.2, .4], f)
    lean = pick(state, f, {1: [2, 3, 2, 3], 2: [14, 17, 14, 17], 3: [-10, 18, 24, 5], 4: [-9, 8, 12, 2], 5: [-4, -6, 7, 1],
                           6: [0, -8, -6, 0], 7: [-20, -14, -8, -3], 8: [4, 7, 2, 0]}, 0)
    flare = pick(state, f, {1: [2, 5, 2, 5], 2: [12, 17, 11, 16], 3: [-4, 16, 20, 7], 5: [0, 4, 9, 2], 6: [2, 12, 16, 6], 7: [-9, -6, -3, 0]}, wave * 1.5)
    swing = pick(state, f, {1: [-9, 2, 11, 2], 2: [20, 30, 22, 32], 3: [-22, 34, 28, 4], 4: [-18, 14, 20, 4], 7: [30, -20, 12, -6]}, wave * 4)
    hover = pick(state, f, {3: [0, 4, 5, 1], 6: [0, 5, 9, 3]}, 0) + (bob if state in (1, 2) else 0)
    boots = []
    reach = 13 if state == 2 else 8
    for x, k in ((47, -step), (66, step)):
        fx, lift = x + k * reach, max(0, k) * (6 if state == 2 else 4)
        boots += [line(f"M{x} 82 Q{x+k*4:.1f} 88 {fx:.1f} {93-lift:.1f}", INK, 8), line(f"M{x} 82 Q{x+k*4:.1f} 88 {fx:.1f} {93-lift:.1f}", ROBE_DARK, 4.6),
                  path(f"M{fx-4:.1f} {92-lift:.1f} Q{fx+9:.1f} {90-lift:.1f} {fx+10:.1f} {98-lift:.1f} L{fx-5:.1f} {99-lift:.1f}Z", "#6b4a42", 2.2)]
    hem = f"L{33-flare} {93-flare*.3} L{38-flare*.8} {85} L{44-flare*.5} {92} L{49} {86} L{55-flare*.4} {93} L{61} {86} L{68} {92} L{73} {85} L{80-flare*.2} {90}"
    robe = [path(f"M42 45 Q{30-flare} 62 {26-flare*1.3} {88-flare*.5} {hem} Q80 64 71 45Z", ROBE),
            path(f"M43 50 Q{35-flare} 66 {33-flare} {88} L{42-flare*.4} 82 Q40 66 49 54Z", ROBE_DARK, 0),
            line(f"M48 74 Q46 82 {47-flare*.3} 87 M66 72 Q68 80 {67} 86", ROBE_DARK, 1.8)]
    # Ritual ring with its hanging tags, carried behind the shoulders.
    cx, cy = 42 - flare * .1, 34
    ring = [line(f"M{cx-24} {cy+2} C{cx-24} {cy-30} {cx+16} {cy-34} {cx+22} {cy-6} C{cx+25} {cy+10} {cx+10} {cy+22} {cx-4} {cy+22} C{cx-17} {cy+22} {cx-25} {cy+13} {cx-24} {cy+2}", INK, 7),
            line(f"M{cx-24} {cy+2} C{cx-24} {cy-30} {cx+16} {cy-34} {cx+22} {cy-6} C{cx+25} {cy+10} {cx+10} {cy+22} {cx-4} {cy+22} C{cx-17} {cy+22} {cx-25} {cy+13} {cx-24} {cy+2}", "#8a5a46", 3.6),
            line(f"M{cx-19} {cy-13} l-6 -6 M{cx-2} {cy-23} l1 -7 M{cx+17} {cy-17} l7 -5 M{cx-24} {cy+8} l-7 2", "#8a5a46", 2.6)]
    tags = [hanging_tag(x, y, swing * k + flare, long) for x, y, k, long in
            [(cx - 20, cy - 10, 1, 13), (cx - 11, cy - 19, .7, 10), (cx + 3, cy - 22, .5, 9), (cx - 23, cy + 8, 1.2, 12), (cx + 18, cy - 14, .8, 9)]]
    front = [path("M50 46 L60 46 63 80 59 74 57 84 54 73 50 81 49 62Z", BONE, 2),
             line("M54 52 L55 70 M58 54 L59 68", BONE_SHADE, 1.4),
             path(f"M42 61 Q56 66 71 61 L71 66 Q56 71 42 66Z", "#7a5238", 1.8), blob(57, 66, 3.6, 3.6, BRASS, 1.5, 3)]
    ribs = []
    for i, (y, w) in enumerate([(46, 20), (51, 17), (56, 13)]):
        for side in (-1, 1):
            d = f"M57 {y} q{side*w*.55:.0f} {-4+i} {side*w} {3+i*1.5:.1f} q{-side*2} 4 {-side*5} 3"
            ribs += [line(d, INK, 4.6), line(d, BONE, 2.4)]
    ribs += [line("M57 43 L57 59", INK, 5), line("M57 43 L57 59", BONE, 2.6)]
    hx, hy = 58 + pick(state, f, {4: [-2, 3, 4, 1], 7: [-4, -3, -1, 0]}, 0), 31 + pick(state, f, {0: [0, .5, 1, .5], 7: [-2, -1, 0, 0]}, 0)
    mask = [path(f"M{hx-13} {hy+10} Q{hx-16} {hy-8} {hx} {hy-9} Q{hx+12} {hy-8} {hx+11} {hy+8} Q{hx} {hy+19} {hx-13} {hy+10}Z", ROBE_DARK),
            path(f"M{hx-3} {hy-6} Q{hx+11} {hy-8} {hx+15} {hy} Q{hx+27} {hy+4} {hx+31} {hy+17} Q{hx+22} {hy+11} {hx+12} {hy+11} Q{hx} {hy+12} {hx-4} {hy+5}Z", "#8d7b72"),
            path(f"M{hx+13} {hy+2} Q{hx+24} {hy+6} {hx+29} {hy+14} Q{hx+20} {hy+7} {hx+11} {hy+8}Z", "#b5a393", 0),
            line(f"M{hx+9} {hy+9} Q{hx+19} {hy+8} {hx+28} {hy+15} M{hx+12} {hy+4} l3 .6", INK, 1.3),
            blob(hx + 5, hy + 1, 4.6, 4.4, INK, 0, 2)]
    if eyes == "shut":
        mask.append(line(f"M{hx+2} {hy+1} l6 .5", BONE, 1.8))
    elif eyes == "hurt":
        mask.append(line(f"M{hx+2} {hy-2} l6 6 M{hx+8} {hy-2} l-6 6", "#f1c7f4", 1.8))
    else:
        mask.append(blob(hx + 5.4, hy + 1, 2.4 if eyes == "open" else 3.1, 2.4 if eyes == "open" else 2.8, "#fbf3e2" if eyes == "open" else SOUL_PALE, 0, 3, .03))
    tip = pick(state, f, {2: [-8, -12, -8, -12], 4: [6, -6, -9, -2], 6: [-4, -10, -14, -4], 7: [-22, -15, -8, -2], 8: [12, 8, 3, 0]}, -step * 3)
    hat = group([path(f"M{hx-14} {hy-7} Q{hx-13} {hy-24} {hx-1} {hy-23} Q{hx+11} {hy-22} {hx+11} {hy-7}Z", HAT),
                 path(f"M{hx-13.6} {hy-12} Q{hx} {hy-15} {hx+11} {hy-11} L{hx+11} {hy-7.5} Q{hx} {hy-11} {hx-14} {hy-8}Z", "#8a5a46", 1.5),
                 path(f"M{hx-26} {hy-3} Q{hx-14} {hy-12} {hx+2} {hy-10} Q{hx+18} {hy-10} {hx+24} {hy-2} Q{hx+10} {hy-5} {hx} {hy-4} Q{hx-12} {hy-3} {hx-26} {hy-3}Z", HAT),
                 line(f"M{hx-7} {hy-19} q5 -3 10 -1", "#7d5870", 1.5)], f"rotate({tip:.1f} {hx} {hy-9})")
    # Lantern hand (rear) and staff hand (fore).
    lan = pick(state, f, {4: [(28, 56), (26, 62), (26, 64), (28, 60)], 5: [(28, 48), (24, 36), (24, 32), (27, 52)],
                           6: [(24, 46), (18, 30), (22, 24), (26, 50)], 7: [(22, 52), (26, 58), (28, 62), (28, 64)]},
               (29 - flare * .3, 64 - step * 3))
    stf = pick(state, f, {4: [(80, 54), (92, 52), (95, 54), (86, 58)], 5: [(82, 50), (88, 40), (90, 42), (84, 56)],
                           6: [(82, 46), (80, 30), (84, 24), (82, 50)], 7: [(86, 56), (84, 58), (82, 60), (81, 60)]},
               (81 + step * 4, 60 + (step * 2 if state == 1 else 0)))
    staff_tilt = pick(state, f, {2: [16, 20, 16, 20], 4: [-16, 22, 30, 8], 5: [-8, -6, 8, 2], 6: [-4, 0, 4, 0], 7: [-14, -8, -4, -1]}, step * 6)
    staff = group([line("M2 36 Q-3 20 1 6 Q4 -8 -2 -20 Q-4 -27 0 -30", INK, 6.4), line("M2 36 Q-3 20 1 6 Q4 -8 -2 -20 Q-4 -27 0 -30", "#8a5a46", 3.2),
                   line("M-1 -24 q-8 -2 -8 -9 M0 -24 q8 -2 9 -9", "#8a5a46", 2.6), path("M-3 -16 L3 -16 3 -11 -3 -11Z", BRASS, 1.2),
                   soulfire(0, -34, 1.18 if state in (5, 6) or state == 4 and f in (1, 2) else .95, f)],
                  f"translate({stf[0]:.1f} {stf[1]:.1f}) rotate({staff_tilt:.1f})")
    sleeves = []
    for start, end in (((46, 49), lan), ((68, 49), stf)):
        d = f"M{start[0]} {start[1]} Q{(start[0]+end[0])/2:.0f} {max(start[1], end[1])+9:.0f} {end[0]:.1f} {end[1]:.1f}"
        sleeves.append([line(d, INK, 12), line(d, ROBE, 8.4)])
    hands = lambda p: blob(p[0], p[1], 3.6, 3.8, BONE, 1.8, 4, .1)
    wisps = []
    if state in (3, 5, 6):
        for i in range(2 + (state == 6) * 3):
            x, y = 18 + i * 19, 58 + sin(i * 2.1 + f) * 26 - f * 3
            wisps.append(path(f"M{x} {y} q7 -8 2 -16 q11 5 7 15 q-3 9 -9 1Z", SOUL, 1.6, opacity=.85))
    parts = (ring + tags + boots + robe + sleeves[0] + [soul_lantern(lan[0], lan[1] + 9, swing, f, 1.2 if state in (5, 6) else 1), hands(lan)]
             + front + ribs + mask + [hat] + sleeves[1] + [staff, hands(stf)])
    squash = pick(state, f, {3: [1, .8, .7, .94], 8: [.86, .93, 1.04, 1]}, 1)
    return posed(posed(parts, 56, 100, lean, 2 - squash if squash < 1 else 1, squash, hover), 56, 100, sx=.8, sy=.8) + wisps


# ---------------------------------------------------------------- Hyppoe
CLOUD, CLOUD_SHADE, FROG, FROG_DARK, BELLY, WIZ, WIZ_DARK, RUNE, CRYSTAL = ("#f3e9dc", "#cdb6d0", "#8fae52", "#6d8a3d",
                                                                             "#e4d99a", "#6b4668", "#4c3050", "#f3a9cf", "#ee8fc0")


def crystal(x, y, s, angle):
    return group([path("M0 -9 L5 -1 L1 10 L-5 1Z", CRYSTAL, 1.8), path("M0 -9 L1 10 L-5 1Z", "#f9c3de", 0),
                  line("M0 -9 L1 10", "#c9619b", 1)], f"translate({x:.1f} {y:.1f}) rotate({angle:.0f}) scale({s})")


def rune(x, y, kind, color=RUNE):
    glyphs = ["M0 -4 L0 4 M-3 -1 L3 -1 M-2 3 L2 3", "M-3 -4 Q4 -2 -1 0 Q-5 3 3 4", "M-3 4 L0 -4 L3 4 M-2 1 L2 1",
              "M-3 -3 L3 3 M3 -3 L-3 3 M0 -5 L0 -3", "M-3 -3 Q4 -5 3 1 Q0 5 -3 1"]
    return group([line(glyphs[kind % 5], color, 1.6)], f"translate({x:.1f} {y:.1f})")


def cloud(f, stretch, rise, roll):
    """A rolling cushion of wisps: each puff circles on its own phase."""
    puffs = [(30, 86, 13, 9), (46, 90, 17, 11), (66, 90, 18, 11), (84, 85, 13, 9), (57, 84, 20, 10)]
    out = []
    for i, (x, y, rx, ry) in enumerate(puffs):
        dx, dy = cos(f * pi / 2 + i * 1.3) * roll, sin(f * pi / 2 + i * 1.3) * roll * .8
        out.append(blob(x + dx - stretch * (.9 if x < 57 else .1), y + dy - rise, rx + stretch * .25, ry - stretch * .08, CLOUD, 2.4, 11 + i, .07, 10))
    # Curls inside the cloud turn with it.
    for i, (x, y) in enumerate([(36, 88), (60, 91), (80, 87), (50, 83)]):
        dx = cos(f * pi / 2 + i) * roll
        out.append(line(f"M{x-6+dx-stretch*.5:.1f} {y-rise:.1f} q5 6 11 1 q2 -5 -3 -5 q-4 1 -2 4", CLOUD_SHADE, 1.8))
    for i in range(3):
        x = 22 - stretch * 1.2 - ((f + i) % 4) * (2 + stretch * .2)
        out.append(blob(x, 90 - rise - i * 5, 4.4 - i * .7, 3.2 - i * .5, CLOUD, 1.8, 30 + i, .1))
    return out


def hyppoe(state, f, blink=False):
    eyes = mood(state, f, blink)
    wave = sin(f * pi / 2)
    hover = 5 + pick(state, f, {0: [0, 2, 3, 1], 3: [0, 8, 10, 2], 6: [2, 7, 12, 4], 7: [0, -2, -1, 0], 8: [-3, -1, 1, 0]}, abs(wave) * 3)
    stretch = pick(state, f, {1: [6, 9, 6, 9], 2: [17, 22, 17, 21], 3: [-6, 22, 26, 6], 7: [-7, -4, -2, 0]}, 0)
    lean = pick(state, f, {1: [3, 5, 3, 5], 2: [12, 15, 12, 15], 3: [-10, 20, 26, 5], 4: [-9, 8, 11, 2], 7: [-18, -12, -7, -2], 6: [0, -6, 6, 0]}, wave * 2)
    roll = pick(state, f, {0: [1.4, 1.4, 1.4, 1.4], 1: [2.4, 2.4, 2.4, 2.4], 2: [3, 3, 3, 3], 6: [3.4, 3.4, 3.4, 3.4]}, 2)
    sit = 66 + pick(state, f, {0: [0, .5, 1, .5], 4: [-2, 2, 3, 0], 7: [-4, -2, 0, 0], 8: [4, 3, 1, 0]}, wave)
    robe = [path(f"M38 {sit} Q56 {sit-10} 74 {sit} Q{80} {sit+14} 76 {sit+18} Q56 {sit+23} 36 {sit+18} Q{32-stretch*.3} {sit+10} 38 {sit}Z", WIZ),
            path(f"M50 {sit} Q56 {sit-3} 63 {sit} L61 {sit+17} Q56 {sit+19} 52 {sit+17}Z", BELLY, 1.8),
            path(f"M38 {sit} Q47 {sit-6} 52 {sit+2} L47 {sit+18} 40 {sit+17}Z", WIZ_DARK, 0),
            line(f"M50 {sit+1} L52 {sit+18} M63 {sit+1} L61 {sit+18}", BRASS, 2), blob(56.5, sit + 1, 3.8, 3.8, BRASS, 1.6, 4)]
    fy = sit - 14 + pick(state, f, {4: [-1, 1, 2, 0], 7: [-2, -1, 0, 0]}, 0)
    face = [path(f"M40 {fy} Q38 {fy-13} 49 {fy-13} Q57 {fy-17} 65 {fy-13} Q76 {fy-12} 74 {fy+1} Q74 {fy+14} 57 {fy+14} Q40 {fy+14} 40 {fy}Z", FROG),
            path(f"M43 {fy+5} Q57 {fy+13} 72 {fy+5} Q68 {fy+13} 57 {fy+13} Q47 {fy+13} 43 {fy+5}Z", BELLY, 0)]
    if eyes == "shut" or eyes == "open" and state == 0 and f < 2:
        face.append(line(f"M46 {fy-1} q4 -4 8 0 M62 {fy-1} q4 -4 8 0", INK, 2.4))
    elif eyes == "hurt":
        face.append(line(f"M46 {fy-5} l8 4 l-8 3 M70 {fy-5} l-8 4 l8 3", INK, 2.4))
    else:
        r = 4.4 if eyes == "fierce" else 3.8
        face += [blob(50, fy - 2, r, r + .4, "#f6f1d0", 1.8, 2, .04), blob(66, fy - 2, r, r + .4, "#f6f1d0", 1.8, 3, .04),
                 blob(51, fy - 1.4, 2, 2.4, INK, 0, 4), blob(67, fy - 1.4, 2, 2.4, INK, 0, 5),
                 blob(50.2, fy - 2.6, .8, .9, "#ffffff", 0, 6), blob(66.2, fy - 2.6, .8, .9, "#ffffff", 0, 7)]
    if state in (5, 6) or state == 4 and f in (1, 2):
        face.append(blob(58, fy + 7, 3.6, 3, "#8c4a4a", 1.5, 8, .08))
    else:
        face.append(line(f"M51 {fy+6} q7 4 13 0", INK, 1.8))
    face += [blob(44, fy + 4, 2.6, 1.6, "#d99a86", 0, 9), blob(71, fy + 4, 2.6, 1.6, "#d99a86", 0, 10)]
    hx, hy = 57, fy - 11
    flop = pick(state, f, {0: [0, 2, 3, 1], 1: [-3, -7, -3, -7], 2: [-11, -15, -11, -15], 3: [6, -14, -18, -5], 4: [8, -8, -12, -2],
                           6: [0, -7, 9, 2], 7: [-16, -11, -6, -2]}, wave * 3)
    hat = [path(f"M{hx-20} {hy-1} Q{hx-16} {hy-19} {hx-6} {hy-31} Q{hx+flop*.4} {hy-41} {hx-18+flop} {hy-40} "
                f"Q{hx-24+flop} {hy-39} {hx-26+flop} {hy-33} Q{hx-20+flop} {hy-49} {hx-2} {hy-43} Q{hx+14} {hy-34} {hx+20} {hy-1}Z", WIZ),
           path(f"M{hx+6} {hy-35} Q{hx+16} {hy-22} {hx+19} {hy-2} L{hx+9} {hy-3} Q{hx+12} {hy-20} {hx+6} {hy-35}Z", WIZ_DARK, 0),
           path(f"M{hx-19} {hy-9} Q{hx} {hy-17} {hx+18} {hy-9} L{hx+20} {hy-1} Q{hx} {hy-9} {hx-21} {hy-1}Z", WIZ_DARK, 1.8),
           rune(hx - 12, hy - 8, 0), rune(hx - 3, hy - 11, 1), rune(hx + 6, hy - 10.5, 2), rune(hx + 14, hy - 7, 4),
           path(f"M{hx-32} {hy+3} Q{hx-26} {hy-7} {hx-12} {hy-5} Q{hx} {hy-10} {hx+16} {hy-5} Q{hx+30} {hy-6} {hx+31} {hy+2} "
                f"Q{hx+18} {hy} {hx} {hy} Q{hx-17} {hy} {hx-32} {hy+3}Z", WIZ),
           line(f"M{hx-27} {hy} Q{hx-12} {hy-4} {hx} {hy-4} Q{hx+14} {hy-4} {hx+27} {hy-1}", BRASS, 1.6)]
    sway = pick(state, f, {1: [-9, 3, 10, 2], 2: [20, 28, 22, 30], 3: [-18, 30, 24, 4], 7: [28, -18, 10, -5]}, wave * 5)
    charms = []
    for x, y, long, k in [(hx - 27, hy + 1, 11, 1), (hx - 17, hy - 1, 8, .7), (hx + 26, hy - 1, 9, .8)]:
        charms.append(group([line("M0 0 L0 5", BRASS, 1.3), path(f"M-3.4 5 L3.4 5 L4 {5+long} L0 {8+long} L-4 {5+long}Z", "#e98fb8", 1.6),
                             rune(0, 5 + long * .55, int(x) % 5, "#fff0c8")], f"translate({x} {y}) rotate({sway*k:.0f})"))
    grip = pick(state, f, {4: [(80, 62), (90, 58), (93, 60), (84, 66)], 5: [(82, 56), (86, 42), (88, 40), (82, 60)],
                            6: [(80, 52), (82, 32), (84, 26), (82, 54)], 7: [(84, 62), (83, 64), (82, 66), (81, 68)]},
                (81 + (wave if state else 0), 68 - (abs(wave) if state else 0)))
    lean_staff = pick(state, f, {2: [18, 22, 18, 22], 4: [-14, 24, 32, 8], 5: [-8, -4, 8, 2], 6: [-6, 0, 6, 0], 7: [-16, -10, -5, -1]}, wave * 4)
    staff = group([line("M1 24 Q-4 10 1 -4 Q5 -16 -1 -24 Q-6 -32 3 -35 Q11 -36 9 -28", INK, 6.2),
                   line("M1 24 Q-4 10 1 -4 Q5 -16 -1 -24 Q-6 -32 3 -35 Q11 -36 9 -28", "#8f6040", 3),
                   line("M-3 -2 l6 3 M-3 2 l6 3 M-3 -20 l5 2", BRASS, 1.8)],
                  f"translate({grip[0]:.1f} {grip[1]:.1f}) rotate({lean_staff:.1f})")
    orbit = f * pi / 2 * .5
    gems = [crystal(grip[0] + cos(orbit + i * 2.1) * (13 + (state == 6) * 6) + lean_staff * .5,
                    grip[1] - 36 + sin(orbit + i * 2.1) * 7, [1.05, .8, .65][i], cos(orbit + i) * 24) for i in range(3)]
    arm = [line(f"M68 {sit+4} Q74 {sit+10} {grip[0]:.0f} {grip[1]:.0f}", INK, 9), line(f"M68 {sit+4} Q74 {sit+10} {grip[0]:.0f} {grip[1]:.0f}", WIZ, 5.6),
           blob(grip[0], grip[1], 4, 3.8, FROG, 1.8, 5, .08)]
    spare = pick(state, f, {5: [(36, 60), (28, 50), (26, 48), (34, 66)], 6: [(30, 56), (22, 38), (24, 32), (32, 60)],
                             4: [(34, 68), (30, 64), (30, 64), (34, 70)]}, (37, sit + 9))
    arm2 = [line(f"M44 {sit+4} Q38 {sit+12} {spare[0]} {spare[1]}", INK, 9), line(f"M44 {sit+4} Q38 {sit+12} {spare[0]} {spare[1]}", WIZ, 5.6),
            blob(spare[0], spare[1], 4, 3.8, FROG, 1.8, 6, .08)]
    motes = []
    if state in (3, 4, 5, 6):
        for i in range(3 + (state == 6) * 3):
            x, y = 56 + cos(i * 2.4 + f) * (30 + f * 6), 46 + sin(i * 2.4 + f) * (22 + f * 4)
            motes.append(rune(x, y, i + f, [RUNE, "#f6d27c", "#a8d8e8"][i % 3]))
    body = robe + arm2 + face + hat + charms + [staff] + arm + gems
    parts = [group(body, f"translate(0 {-hover*.25:.1f})")] + cloud(f, stretch, 0, roll)
    return posed(posed(parts, 56, 100, lean, lift=hover), 56, 100, sx=.78, sy=.78) + motes


# ---------------------------------------------------------------- Effects
def bolt(points, color, width):
    d = "M" + " L".join(f"{x} {y}" for x, y in points)
    return line(d, INK, width + 3) + line(d, color, width)


def effects():
    svg("fx_vinyl", 30, 30, record(15, 15, .6, 1, 0))
    svg("fx_horn_note", 24, 28, note(5, 10, 1.1, BRASS))
    for i, color in enumerate((RED, VIOLET)):
        svg(f"fx_beat{i}", 24, 28, note(5, 10, 1.1, color))
    # A sound ripple drawn as three tapering brush arcs.
    svg("fx_ripple", 40, 64, "".join(line(f"M{8+i*9} {10-i*3} Q{22+i*9} 32 {8+i*9} {54+i*3}", INK, 6 - i) +
                                     line(f"M{8+i*9} {10-i*3} Q{22+i*9} 32 {8+i*9} {54+i*3}", c, 3.2 - i * .5)
                                     for i, c in enumerate((VIOLET, "#c58fd0", BRASS))))
    svg("fx_booth", 56, 68, group([
        path("M6 26 Q28 18 50 26 L47 46 Q28 52 9 46Z", PLUM), path("M6 26 Q28 18 50 26 Q28 33 6 26Z", VIOLET),
        record(19, 25, 1.2, .45, 0), record(38, 25, 3.1, .45, 0), path("M14 36 L42 36 41 41 15 41Z", BRASS, 1.6),
        horn(34, 24, 30, -6)], "translate(0 16)"))
    for i in (0, 1):
        svg(f"fx_soul{i}", 30, 40, soulfire(15, 27, 1.0, i * 2))
    hand = (path("M14 38 Q11 30 13 25 L7 17 Q5 13 9 13 L15 19 L14 7 Q15 3 18 6 L20 18 L23 5 Q26 2 27 7 L25 19 L31 10 Q35 9 34 13 L27 25 Q28 32 25 38Z", "#c9b7a4", 2.2)
            + line("M14 30 q6 3 12 0 M17 24 l3 2", "#8d7566", 1.5))
    soil = blob(20, 39, 17, 5, "#7a5a48", 2.2, 9, .18, 11) + blob(9, 40, 4, 3, "#94705a", 1.6, 3, .2) + blob(32, 41, 3.4, 2.6, "#94705a", 1.6, 4, .2)
    svg("fx_grave_hand", 40, 46, hand + soil)
    svg("fx_miasma", 44, 34, "".join(blob(x, y, r, r * .8, c, 2, i, .16, 9, opacity=.9) for i, (x, y, r, c) in
                                     enumerate([(13, 20, 10, "#7d5b85"), (27, 16, 12, "#8f6b97"), (33, 23, 8, "#6f4f7a"), (21, 25, 9, "#86639a")]))
        + line("M10 19 q5 -6 10 -2 M24 14 q6 -4 10 2", "#c3a3cc", 1.8))
    svg("fx_mark", 24, 24, skull(12, 11, 1.25, SOUL_PALE))
    # Elements: each has its own silhouette, so colour is never the only cue.
    svg("fx_fire", 32, 40, path("M16 38 Q3 34 5 23 Q6 16 12 12 Q10 20 15 20 Q11 9 21 2 Q19 11 25 16 Q31 23 27 31 Q24 38 16 38Z", "#d9593c", 2.4)
        + path("M16 35 Q9 32 11 25 Q14 21 16 25 Q16 17 21 14 Q20 22 23 25 Q26 32 16 35Z", "#f2a03d", 0)
        + path("M17 34 Q13 32 15 28 Q17 26 18 23 Q22 29 20 32Z", "#ffe08a", 0))
    svg("fx_water", 30, 40, path("M15 3 Q18 13 24 21 Q30 31 22 36 Q14 41 8 34 Q3 27 9 19 Q14 12 15 3Z", "#5f9ccf", 2.4)
        + path("M10 27 Q11 34 18 35 Q9 37 8 30Z", "#4576ab", 0) + line("M19 22 q4 5 2 9", "#d5f0fb", 2.6))
    svg("fx_spark", 30, 40, path("M19 2 L6 22 L14 21 L9 38 L26 15 L17 17 L24 3Z", "#f4cc4f", 2.6) + line("M18 7 L11 18", "#fff3b8", 2))
    svg("fx_rock", 34, 30, path("M5 22 L8 10 L17 4 L27 8 L31 19 L25 27 L11 27Z", "#8f7360", 2.6)
        + path("M8 10 L17 4 L19 13 L11 17Z", "#b59a7f", 0) + path("M19 13 L27 8 L31 19 L23 21Z", "#6f574a", 0)
        + line("M11 17 L19 13 L23 21 M19 13 L17 4", INK, 1.4) + line("M7 24 q5 2 9 1", "#5c483e", 1.4))
    star = "M16 2 Q19 12 30 16 Q19 20 16 30 Q13 20 2 16 Q13 12 16 2Z"
    svg("fx_arcane", 32, 32, path(star, "#d27bc4", 2.4) + path("M16 9 Q17 15 23 16 Q17 18 16 23 Q14 17 9 16 Q14 14 16 9Z", "#fbd5ee", 0))
    svg("fx_crystal", 30, 44, group([crystal(0, 0, 2.0, 0)], "translate(15 23)"))
    svg("fx_vine", 34, 46, line("M14 45 Q4 32 16 24 Q28 16 18 4", INK, 8) + line("M14 45 Q4 32 16 24 Q28 16 18 4", "#6f8f45", 4.4)
        + path("M14 26 Q2 24 3 15 Q13 16 14 26Z", "#93ad55", 1.8) + path("M20 20 Q31 22 32 11 Q22 10 20 20Z", "#93ad55", 1.8)
        + path("M17 6 Q13 1 19 1 Q25 2 21 7Z", "#e98fb8", 1.6))
    svg("fx_rain", 14, 22, path("M7 2 Q9 9 12 13 Q14 20 7 20 Q0 20 2 13 Q5 9 7 2Z", "#a6d5c0", 1.8) + line("M9 13 q1 3 -1 4", "#effff6", 1.6))
    svg("fx_phoenix", 56, 40, path("M28 34 Q20 30 22 22 Q12 24 3 12 Q14 16 17 13 Q9 10 8 3 Q22 12 27 15 Q30 7 36 9 Q40 11 37 16 L42 16 37 20 Q48 14 53 3 Q53 13 44 17 Q54 16 55 13 Q48 27 34 25 Q36 33 28 34Z", "#e0663a", 2.4)
        + path("M27 30 Q23 24 29 18 Q34 16 33 22 Q34 28 27 30Z", "#ffd36b", 0) + blob(33.6, 13.4, 1.4, 1.4, INK, 0, 2))
    svg("fx_rift", 40, 56, path("M22 2 Q14 14 18 22 Q8 28 16 36 Q12 46 20 54 Q27 44 24 37 Q34 31 24 23 Q30 14 22 2Z", "#2f1f3f", 2.6)
        + line("M21 8 Q17 16 21 22 Q14 29 19 35 Q17 44 20 48", "#d27bc4", 2.6) + line("M11 12 l4 3 M31 40 l5 2 M32 13 l-3 4 M8 42 l5 -2", "#fbd5ee", 2))
    for i, color in enumerate((CLOUD, "#d8cbe0")):
        svg(f"fx_puff{i}", 36, 26, "".join(blob(x, y, r, r * .8, color, 2.2, 40 + i + k, .1, 9) for k, (x, y, r) in
                                           enumerate([(11, 16, 8), (22, 12, 9), (27, 18, 7)])) + line("M9 16 q4 5 8 0", CLOUD_SHADE, 1.6))


HEROES = (("dj", dj, 9), ("necromancer", necromancer, 9), ("hyppoe", hyppoe, 9))

# (scale, dx) for rows that need it; see contain() in 007b.
FIT = {"dj": {3: (1.0, -4.0), 4: (1.0, -7.0), 6: (0.9, 0), 7: (1.0, 10.0)}, "necromancer": {2: (1.0, -12.0), 3: (1.0, -1.0), 4: (0.902, -15.3), 5: (0.971, 0), 6: (0.818, 0)}, "hyppoe": {2: (0.965, 3.9), 3: (0.965, 1.9), 4: (0.94, -6.1), 6: (0.9, 0), 7: (1.0, 1.0)}}

if __name__ == "__main__":
    for hero, draw, rows in HEROES:
        frames = [draw(state, f, state == 0 and f == 3) for state in range(rows) for f in range(4)]
        sheet("order_" + hero, base.contain(frames, FIT.get(hero, {})), 112, 112)
        base.move_sheet("order_" + hero, draw, fit=FIT.get(hero, {}))
        svg(f"order_{hero}_portrait", 108, 108, group(draw(0, 0), "translate(-2 3)"))
    effects()
    print("007D art written")
