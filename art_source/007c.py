"""Original 007C contours: Pigeon, Moth, Mermaid, Ghost and their effects. SVG only.
Sheets are four frames per row: idle, walk, sprint, dodge, attack, ability,
ultimate, hurt, recover. Pigeon and Ghost add a tenth row (flight / possession)."""
import importlib.util
from math import sin, cos, pi
from pathlib import Path

spec = importlib.util.spec_from_file_location("base", Path(__file__).with_name("007b.py"))
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)
path, line, group, closed, blob, svg, sheet, posed = (base.path, base.line, base.group, base.closed,
                                                      base.blob, base.svg, base.sheet, base.posed)
INK = base.INK


def pick(state, f, table, default=0):
    return base.tw(table[state], f) if state in table else default


def mood(state, f, blink):
    if state == 7:
        return "hurt"
    if blink or state == 8 and f < 2:
        return "shut"
    if state in (4, 5) and f in (1, 2) or state == 6:
        return "fierce"
    return "open"


def rot(x, y, angle):
    a = angle * pi / 180
    return x * cos(a) - y * sin(a), x * sin(a) + y * cos(a)


# ---------------------------------------------------------------- Pigeon
GREY, GREY_DARK, CREAM, NAVY, NAVY_DARK, GOLD = "#9a93ab", "#726a86", "#f1e4cc", "#4b4a73", "#353255", "#d9a548"


def fleur(x, y, s):
    return [line(f"M{x} {y-s} l0 {s*2} M{x-s} {y-s*.2} q{s*.2} {s} {s} {s*.6} q{s*.8} {s*.4} {s} {-s*.6}", GOLD, 1.5)]


def wing(side, angle, spread, shade):
    """A feathered wing hinged at the shoulder; spread opens the primaries."""
    feathers = []
    for i in range(4):
        length = 17 + i * 3.4 + spread * 15
        tx, ty = rot(length * side, 0, side * (angle + i * (9 + spread * 7) - 8))
        nx, ny = rot(0, 5.5, side * angle)
        feathers.append(path(f"M0 0 Q{tx*.45+nx:.1f} {ty*.45+ny:.1f} {tx:.1f} {ty:.1f} Q{tx*.55-nx:.1f} {ty*.55-ny:.1f} 0 0Z",
                             shade if i % 2 else CREAM if i == 3 else GREY, 1.8))
    feathers.append(blob(side * 5, 1, 8, 6, GREY, 2, 5 + side, .1))
    return feathers


def pigeon(state, f, blink=False):
    eyes = mood(state, f, blink)
    wave = sin(f * pi / 2)
    lift = pick(state, f, {3: [2, 17, 24, 6], 5: [0, 10, 18, 2], 9: [6, 26, 18, 0], 6: [0, 5, 9, 1]},
                (abs(wave) * 2.5 if state == 1 else abs(wave) * 6 if state == 2 else 0))
    lean = pick(state, f, {3: [-12, 16, 20, 4], 4: [-9, 11, 17, 3], 9: [-18, -8, 38, 2], 7: [-20, -14, -8, -3],
                           8: [-5, 4, -3, 0]}, 0 if state == 0 else (3 * wave if state == 1 else 11 + 3 * wave))
    open_wing = pick(state, f, {3: [1, -46, 34, -8], 5: [20, -40, 18, 6], 6: [4, -52, -60, -10], 9: [-30, -62, -80, 30],
                                7: [-34, -22, -8, 8], 2: [-8, 14, -18, 8]}, 46 + wave * 3)
    spread = pick(state, f, {3: [.4, 1, 1, .2], 5: [.3, .9, .7, .1], 6: [.2, 1, 1, .3], 9: [.6, 1, .5, .3], 7: [.8, .5, .2, 0]},
                  .45 if state == 2 else 0)
    peck = pick(state, f, {4: [(-4, -3), (9, 13), (13, 20), (2, 4)], 7: [(-8, 2), (-6, 1), (-3, 0), (0, 0)],
                           6: [(0, 0), (-2, -5), (-2, -7), (0, -1)], 9: [(-3, -4), (0, -6), (10, 12), (0, 6)]},
                (0, 0))
    bob = (wave * 3, abs(wave)) if state == 1 else ((5 + wave * 2, 2) if state == 2 else (0, -1 if state == 0 and f == 1 else 0))
    hx, hy = 64 + peck[0] + bob[0], 36 + peck[1] + bob[1]
    flying = state < 3
    stroke = 0
    if flying:
        # Wing angle: raised, level, driven down, recovering.
        stroke = base.tw([-62, -16, 44, -8], f)
        lift = base.tw([6, 8, 11, 8], f) + (0 if state == 0 else 1) + (1 if state == 2 else 0)
        lean = (0, 12, 30)[state]
        open_wing = stroke
        spread = base.tw([1, .9, .75, .55], f)
        bob = (0, 0)
        hx, hy = 64 + (0, 2, 6)[state], 36 + base.tw([1, -1, -3, 0], f) + (0, 1, 3)[state]
    a, b = base.legs(state, f, 7)
    feet = []
    tucked = lift > 4
    for x, k in ((50, b), (66, a)):
        foot_x, foot_y = x + k * (.4 if tucked else 1), (91 if tucked else 98 - max(0, k) * .4)
        if flying:
            k = 0
            foot_x, foot_y = x - (6, 9, 15)[state] - base.tw([0, 1, 3, 1], f), 90 - base.tw([0, 1, 2, 1], f) - (0, 0, 3)[state]
        feet += [line(f"M{x} 80 L{x+k*.3} 89 L{foot_x} {foot_y}", INK, 5.4), line(f"M{x} 80 L{x+k*.3} 89 L{foot_x} {foot_y}", "#c8756f", 2.6),
                 line(f"M{foot_x} {foot_y} l9 2 M{foot_x} {foot_y} l6 -3 M{foot_x} {foot_y} l-5 2", INK, 4),
                 line(f"M{foot_x} {foot_y} l9 2 M{foot_x} {foot_y} l6 -3 M{foot_x} {foot_y} l-5 2", "#c8756f", 1.8)]
    swell = pick(state, f, {0: [2, 4, 7, 3], 1: [6, 11, 14, 8], 2: [12, 20, 24, 15], 3: [4, 14, 12, 3], 5: [2, 10, 8, 2], 6: [3, 12, 16, 4], 9: [6, 12, 2, 8]},
                 wave * 2 if state else 0)
    tail = [path(f"M38 72 Q{22-swell} {80} {13-swell} {93-lift*.2} L{26-swell*.5} {89} L{24} {97} L{36} {88} L{40} {93} L47 80Z", GREY_DARK),
            line(f"M38 78 L{20-swell} 90 M40 82 L30 92", NAVY_DARK, 1.6)]
    cloak = [
        path(f"M50 47 Q{34-swell} 53 {30-swell} {70-swell*.4} Q{27-swell} 82 {24-swell} {88-swell*.5} Q33 87 37 90 "
             f"Q44 85 50 89 Q58 85 65 89 Q71 83 78 86 Q81 68 73 49Z", NAVY),
        path(f"M50 47 Q{38-swell} 58 {34-swell} {84-swell*.4} Q42 80 45 84 Q43 66 54 52Z", NAVY_DARK, 0),
        line(f"M{27-swell} {85-swell*.5} Q37 83 38 86 Q44 81 51 85 Q58 81 65 85 Q70 79 76 82", GOLD, 2.6),
        *fleur(43 - swell * .3, 69, 4), *fleur(68, 74, 3.4),
    ]
    body = [path("M46 52 Q62 44 74 54 Q80 70 70 81 Q58 89 47 80 Q38 68 46 52Z", GREY),
            path("M58 52 Q70 52 72 62 Q72 76 62 83 Q69 68 58 52Z", CREAM, 0)]
    collar = [path("M44 50 Q48 43 56 45 Q66 40 72 47 Q80 49 76 56 Q80 61 73 62 Q73 69 67 64 Q64 71 59 65 Q54 70 52 62 "
                   "Q45 64 46 58 Q40 55 44 50Z", CREAM),
              line("M50 56 q3 3 6 1 M62 58 q3 3 6 0 M69 53 q2 2 5 1", "#c9b9a0", 1.5),
              line("M52 61 Q62 66 72 58", GOLD, 2.4), blob(63, 66, 5, 5.4, GOLD, 2, 3, .06), blob(63, 66, 2, 2.2, "#a8484a", 0, 4)]
    head = [path(f"M{hx-10} {hy+17} Q{hx-12} {hy+4} {hx-9} {hy-3} Q{hx-8} {hy-13} {hx+2} {hy-12} Q{hx+13} {hy-11} {hx+12} {hy+1} "
                 f"Q{hx+10} {hy+9} {hx+8} {hy+17}Z", GREY),
            path(f"M{hx-9} {hy+10} Q{hx} {hy+15} {hx+9} {hy+9} L{hx+8} {hy+16} L{hx-10} {hy+16}Z", "#7f9a93", 0)]
    open_beak = eyes == "fierce" or state == 4 and f == 2
    head.append(path(f"M{hx+10} {hy-2} Q{hx+18} {hy-2} {hx+23} {hy+3} L{hx+10} {hy+4}Z", "#4f4458", 1.8))
    if open_beak:
        head.append(path(f"M{hx+10} {hy+6} L{hx+20} {hy+8} L{hx+9} {hy+9}Z", "#4f4458", 1.8))
    head.append(blob(hx + 10, hy - 2.5, 3.4, 2.2, CREAM, 1.2, 9))
    if eyes == "shut":
        head.append(line(f"M{hx} {hy-1} q4 2.4 8 0", INK, 2))
    elif eyes == "hurt":
        head.append(line(f"M{hx} {hy-4} l7 3 l-7 3", INK, 2.2))
    else:
        head += [blob(hx + 4, hy - 1, 3.8, 3.8, "#e79a3c", 1.6, 11, .05), blob(hx + 4.6, hy - 1, 1.7, 1.8, INK, 0, 12),
                 line(f"M{hx-1} {hy-6.5 if eyes == 'open' else hy-8} L{hx+9} {hy-4.5 if eyes == 'open' else hy-3}", INK, 2.6)]
    # Monocle swings on its chain when the head jerks.
    drop = pick(state, f, {7: [9, 7, 3, 0], 4: [0, 2, 5, 1], 9: [2, 4, 7, 1]})
    head += [line(f"M{hx+4.5} {hy-1+drop} m-5.6 0 a5.6 5.6 0 1 0 11.2 0 a5.6 5.6 0 1 0 -11.2 0", GOLD, 1.8),
             line(f"M{hx-1} {hy+drop+1} Q{hx-7} {hy+11+drop} {hx-3} {hy+19}", GOLD, 1.1)]
    tilt = pick(state, f, {1: [-4, 3, -3, 5], 4: [-8, 10, 16, 2], 7: [-28, -20, -9, -2], 3: [4, -14, -18, 8],
                           9: [-6, -16, 18, 12], 8: [-12, 8, -3, 0], 6: [0, -5, 6, 0]}, -3 if state == 0 else wave * 4)
    hop = pick(state, f, {7: [6, 5, 2, 0], 9: [0, 3, 6, 1], 3: [0, 3, 4, 0]})
    crown = group([
        path(f"M{hx-9} {hy-10} L{hx-12} {hy-24} L{hx-5} {hy-17} L{hx} {hy-28} L{hx+5} {hy-17} L{hx+12} {hy-23} L{hx+9} {hy-9} Q{hx} {hy-12} {hx-9} {hy-10}Z", GOLD, 2.2),
        blob(hx - 12, hy - 25, 2.2, 2.2, "#f0d18a", 1.3, 1), blob(hx, hy - 29, 2.4, 2.4, "#f0d18a", 1.3, 2), blob(hx + 12, hy - 24, 2.2, 2.2, "#f0d18a", 1.3, 3),
        blob(hx, hy - 14, 2, 2.2, "#a8484a", .8, 4), line(f"M{hx-8} {hy-13} Q{hx} {hy-16} {hx+8} {hy-12}", "#9c6f30", 1.3),
    ], f"translate(0 {-hop}) rotate({tilt:.1f} {hx} {hy-11})")
    back_wing = group(wing(-1, -open_wing * .8, spread, GREY_DARK), "translate(50 58)")
    front_wing = group(wing(1 if state in (5, 6, 9) and f in (1, 2) else -1, open_wing, spread, GREY_DARK),
                       f"translate({66 if state in (5, 6, 9) and f in (1, 2) else 49} 60)")
    if flying:
        back_wing = group(wing(-1, stroke - 14, 1.15, GREY_DARK), "translate(62 52)")
        front_wing = group(wing(-1, stroke, max(spread, .7), GREY_DARK), "translate(50 58)")
    feathers = []
    if state in (7, 9) or state == 3 and f in (1, 2) or state == 4 and f == 2:
        for i, (x, y) in enumerate([(24, 36), (92, 58), (34, 24)][:3 if state == 7 else 2]):
            feathers.append(group([path("M0 0 Q5 -6 12 -3 Q7 3 0 0Z", CREAM, 1.4), line("M0 0 L10 -3", GREY_DARK, 1)],
                                  f"translate({x+f*(3 if i % 2 else -3)} {y+f*5}) rotate({i*70+f*35})"))
    parts = tail + [back_wing] + feet + cloak + body + collar + head + [crown, front_wing]
    squash = pick(state, f, {0: [1, 1.02, 1.01, 1], 8: [.82, .9, 1.05, 1], 9: [.8, 1.08, 1.12, .78], 4: [1.02, .98, .93, 1]}, 1)
    small = .88
    return posed(posed(parts, 56, 100, lean, 2 - squash if squash < 1 else 1, squash, lift), 56, 100, sx=small, sy=small) + feathers


# ---------------------------------------------------------------- Moth
FUR, FUR_SHADE, WING, WING_DARK, SPOT, BARK = "#f0ddb8", "#cfb48c", "#c76f70", "#7d4152", "#f4cfa8", "#6b3f3a"


def antenna(x, y, angle, side):
    d = f"M0 0 C{side*3} -12 {side*9} -22 {side*19} -26 C{side*15} -17 {side*11} -7 {side*4} -1Z"
    return group([path(d, "#a85d4c", 2),
                  line(f"M{side} -1 Q{side*7} -16 {side*17} -25", BARK, 1.6),
                  line(f"M{side*5} -11 l{side*6} -1 M{side*8} -17 l{side*6} -1 M{side*4} -7 l{-side*3} -5", BARK, 1.2)],
                 f"translate({x} {y}) rotate({angle:.1f})")


def moth_wing(side, open_amount, angle):
    upper = f"M0 0 C{side*14} -18 {side*36} -18 {side*38} -6 C{side*40} 6 {side*28} 12 {side*18} 9 C{side*10} 9 {side*3} 6 0 0Z"
    lower = f"M0 4 C{side*16} 6 {side*29} 20 {side*25} 34 L{side*19} 30 L{side*18} 39 L{side*12} 32 C{side*4} 28 {side*1} 16 0 4Z"
    return group([
        path(lower, WING_DARK), path(f"M{side*5} 11 C{side*16} 14 {side*23} 22 {side*20} 30 L{side*13} 28 C{side*8} 22 {side*6} 17 {side*5} 11Z", WING, 0),
        path(upper, WING), path(f"M{side*27} -12 C{side*36} -11 {side*39} 0 {side*31} 6 C{side*33} -2 {side*31} -8 {side*27} -12Z", WING_DARK, 0),
        blob(side * 22, -4, 7.5, 6.6, SPOT, 1.6, 3 + side, .1), blob(side * 23, -4, 3.6, 3.4, WING_DARK, 0, 4),
        blob(side * 16, 21, 3.4, 3.8, SPOT, 1.2, 5, .15), line(f"M{side*3} 0 Q{side*14} -9 {side*30} -12 M{side*3} 4 Q{side*11} 12 {side*16} 27", WING_DARK, 1.3),
    ], f"rotate({side*angle:.1f}) scale({open_amount:.2f} 1)")


def lantern(x, y, angle, bright=1.0):
    return group([
        line("M0 -12 L0 -2", INK, 2), path("M-7 0 Q0 -5 7 0 L6 3 L-6 3Z", "#6d4338", 2),
        path("M-7 3 Q-10 11 -6 18 Q0 21 6 18 Q10 11 7 3Z", "#f2b64c", 2.2),
        blob(0, 10.5, 4.6 * bright, 5.6 * bright, "#ffe49a", 0, 7, .1),
        line("M0 3 L0 19 M-7 7 Q-8 12 -5 17 M7 7 Q8 12 5 17", "#8a5236", 1.4),
        path("M-7 18 Q0 22 7 18 L5 23 Q0 25 -5 23Z", "#6d4338", 2),
    ], f"translate({x} {y}) rotate({angle:.1f})")


def moth(state, f, blink=False):
    eyes = mood(state, f, blink)
    wave = sin(f * pi / 2)
    hover = 8 + pick(state, f, {0: [0, 2, 3, 1], 3: [0, 9, 12, 3], 6: [0, 7, 13, 4], 7: [-2, -3, -2, 0], 8: [-6, -4, 1, 0]},
                     base.tw([0, 3, 7, 2], f) * (1.3 if state == 2 else 1))
    beat = pick(state, f, {0: [1.05, .86, .68, .92], 1: [1.15, .84, .56, .94], 2: [1.2, .8, .52, .9], 3: [.5, 1.1, .2, .9],
                           4: [.55, 1.05, 1.15, .9], 5: [.4, 1.1, 1.2, .95], 6: [.35, 1.15, 1.25, 1.0], 7: [.7, .5, .6, .8],
                           8: [.45, .6, .8, .9]}, 1)
    flare = pick(state, f, {0: [-6, 2, 14, 0], 1: [-30, -2, 36, 4], 2: [-22, 20, 52, 18], 3: [26, -30, 34, 0], 4: [18, -20, -26, -6],
                            5: [26, -28, -32, -10], 6: [30, -30, -40, -14], 7: [30, 36, 22, 8], 8: [30, 20, 8, 0]}, 0)
    lean = pick(state, f, {2: [24, 29, 26, 31], 3: [-16, 24, 30, 6], 4: [-10, 9, 12, 2], 7: [-18, -12, -7, -2]}, wave * 2 if state == 1 else 0)
    swing = pick(state, f, {1: [-10, 4, 14, -2], 2: [22, 30, 24, 32], 3: [-20, 40, 32, 6], 4: [-30, 14, 26, 8], 5: [-12, -46, -58, -18],
                            6: [0, -20, 24, 0], 7: [34, -24, 14, -6], 8: [-12, 8, -4, 0]}, wave * 5)
    droop = pick(state, f, {7: [32, 26, 14, 4], 8: [28, 16, 4, 0], 4: [-6, -14, -18, -4], 5: [-10, -18, -16, -6], 6: [-4, -22, -26, -8],
                            2: [26, 30, 26, 30], 3: [12, 34, 36, 8]}, base.tw((0, 5, 8, 3), f) if state == 0 else wave * 9)
    look = pick(state, f, {0: [0, 1, 2, 0]}, 0)
    wings = [group([moth_wing(-1, beat, flare)], "translate(52 56)"), group([moth_wing(1, beat * .92, flare)], "translate(60 56)")]
    legs = [line(f"M50 76 q{-2+wave*2} 7 {-5+wave*3} 11 M62 76 q{2-wave*2} 7 {5-wave*3} 11", INK, 4.6),
            line(f"M50 76 q{-2+wave*2} 7 {-5+wave*3} 11 M62 76 q{2-wave*2} 7 {5-wave*3} 11", "#7a4a40", 2.2)]
    abdomen = [path("M46 62 Q56 56 66 62 Q68 74 56 84 Q45 76 46 62Z", "#8a4e47"), line("M48 70 Q56 74 65 70 M50 77 Q56 80 61 77", BARK, 1.6)]
    fur = [path("M33 52 L39 49 L35 43 L45 45 L45 37 L52 43 L57 35 L62 43 L70 38 L69 46 L79 45 L74 51 L81 56 L73 58 L76 65 "
                "L67 62 L67 70 L60 64 L56 72 L51 64 L44 70 L45 62 L36 65 L39 58 L31 57Z", FUR),
           line("M40 56 q5 3 8 0 M66 56 q5 3 8 -1 M52 65 q4 3 8 0", FUR_SHADE, 1.8)]
    face = [path("M44 40 Q45 29 57 29 Q70 29 70 41 Q69 52 57 53 Q45 52 44 40Z", "#5a3438")]
    for x, r in ((51 + look, 4.6), (64 + look, 4.2)):
        if eyes == "shut":
            face.append(line(f"M{x-4} 41 q4 3 8 0", "#f2b64c", 2))
        elif eyes == "hurt":
            face.append(line(f"M{x-4} 38 l7 7 M{x+3} 38 l-7 7", "#f2b64c", 2.2))
        else:
            grow = 1.2 if eyes == "fierce" else 1
            face += [blob(x, 41, r * grow, r * 1.15 * grow, "#f2a93c", 1.6, 20 + int(x), .05), blob(x + .8, 40, r * .45, r * .55, "#ffe49a", 0, 2),
                     blob(x - 1, 39, 1.1, 1.1, "#fff6d8", 0, 3)]
    face.append(line("M55 49 q3 2 6 0", "#c98b62", 1.4))
    antennae = [antenna(50, 31, -droop, -1), antenna(63, 31, droop, 1)]
    arm = [line("M64 58 Q72 62 73 66", INK, 4.6), line("M64 58 Q72 62 73 66", "#7a4a40", 2.2)]
    held = arm + [lantern(75, 76, swing, 1.25 if state in (5, 6) or state == 4 and f in (1, 2) else 1)]
    motes = []
    if state in (3, 4, 5, 6):
        for i in range(3 + f):
            x, y = 56 + cos(i * 2.4 + f) * (22 + f * 8), 52 + sin(i * 2.4 + f) * (17 + f * 6)
            motes.append(path(f"M{x:.0f} {y-3:.0f} L{x+2:.0f} {y:.0f} L{x:.0f} {y+3:.0f} L{x-2:.0f} {y:.0f}Z", "#f6dd97", 1))
    parts = wings + legs + abdomen + fur + face + antennae + held
    return posed(posed(parts, 56, 100, lean, lift=hover), 56, 100, sx=.83, sy=.83) + motes


# ---------------------------------------------------------------- Mermaid
SEA, SEA_DARK, HAIR, HAIR_LIGHT, SKIN, PINK, GLOW = "#5573a8", "#3b4d80", "#2f456c", "#4d7497", "#b9c3da", "#d98fb4", "#f4eaa6"


def tendril(points, width, light=False):
    d = "M{} {} C{} {} {} {} {} {}".format(*[round(v, 1) for p in points for v in p])
    return [line(d, INK, width + 3.4), line(d, HAIR_LIGHT if light else HAIR, width)]


def mermaid(state, f, blink=False):
    eyes = mood(state, f, blink)
    wave = sin(f * pi / 2)
    turn = cos(f * pi / 2)
    hover = 6 + pick(state, f, {0: [0, 2, 3, 1], 3: [0, 5, 8, 2], 5: [0, 3, 6, 1], 6: [2, 6, 12, 4], 7: [0, -2, -1, 0], 8: [-4, -2, 1, 0]}, abs(wave) * 3)
    lean = pick(state, f, {1: [4, 7, 4, 7], 2: [20, 24, 20, 24], 3: [-12, 34, 46, 10], 4: [-9, 7, 10, 2], 6: [0, -6, 5, 0], 7: [-18, -12, -7, -2]}, 0)
    flick = pick(state, f, {0: [0, 4, 0, -4], 1: [9, 0, -9, 0], 2: [15, 0, -15, 0], 3: [-12, 18, 10, 0], 4: [6, -8, -10, 0],
                            5: [-6, 10, 14, 2], 6: [0, 16, -16, 4], 7: [14, 10, 6, 2], 8: [-8, -4, 2, 0]}, 0)
    drift = pick(state, f, {1: [6, 8, 6, 9], 2: [15, 19, 15, 18], 3: [-6, 20, 24, 8], 6: [-4, -8, -12, -2], 7: [12, 9, 5, 2]}, 0)
    rise = pick(state, f, {5: [0, 5, 9, 2], 6: [2, 14, 20, 6]}, 0)
    back = []
    for i, (x, y, ex, ey, w) in enumerate([(46, 30, 24, 70, 8), (50, 28, 33, 84, 7), (64, 28, 86, 66, 7), (66, 32, 79, 80, 6), (45, 34, 14, 52, 6)]):
        s = sin(f * pi / 2 + i * 1.6) * (5 + (state == 2) * 3)
        back += tendril([(x, y), (x + (ex - x) * .2 - 12 + s - drift * .4, y + 14), (ex + 12 - s - drift, ey - 14 - rise), (ex + s - drift * 1.4, ey - rise * 1.6)],
                        w, i % 2 == 0)
    f1 = flick
    tail = [path(f"M47 56 C44 68 {50+f1*.5:.0f} 74 {52+f1*.6:.0f} 82 C{52+f1:.0f} 88 {40+f1:.0f} 90 {35+f1:.0f} 91 "
                 f"L{39+f1:.0f} 97 C{52+f1:.0f} 98 {66+f1*.7:.0f} 92 {67+f1*.5:.0f} 80 C{68+f1*.3:.0f} 72 67 66 64 56Z", SEA),
            path(f"M58 60 C62 70 {62+f1*.4:.0f} 80 {52+f1*.8:.0f} 90 C{62+f1*.6:.0f} 88 {66+f1*.4:.0f} 82 {65+f1*.3:.0f} 72 Z", SEA_DARK, 0),
            line(f"M50 66 q6 4 13 0 M{52+f1*.4:.0f} 74 q5 4 11 0 M{52+f1*.6:.0f} 83 q4 3 9 -1", "#7d9ad0", 1.5)]
    fx, fy = 37 + flick, 93
    fin = [group([
        path("M0 0 C-8 -10 -20 -12 -26 -6 C-18 -4 -19 0 -24 3 C-15 3 -16 8 -19 12 C-9 9 -4 9 0 5Z", PINK),
        path("M0 2 C-2 10 -10 14 -5 19 C0 14 3 15 6 18 C8 10 7 6 4 2Z", "#b77bbd", 2),
        line("M-2 1 Q-12 -6 -21 -5 M-2 3 Q-10 3 -17 8 M2 5 Q1 11 -3 15", "#f2c3d3", 1.4),
    ], f"translate({fx} {fy}) rotate({-flick*1.4:.0f})"),
        path(f"M{66+flick*.4:.0f} 72 q13 -2 16 {8+wave*3:.0f} q-9 -2 -15 1Z", PINK, 1.8)]
    torso = [path("M47 42 Q55 38 64 42 Q62 50 65 57 Q56 61 46 57 Q49 50 47 42Z", SKIN),
             path("M47 47 Q52 43 56 49 Q52 54 47 51Z", "#7f86bd", 1.6), path("M57 49 Q61 43 65 47 Q65 53 60 53Z", "#7f86bd", 1.6),
             line("M46 56 Q55 60 65 56", GLOW, 1.6)]
    reach = pick(state, f, {4: [(40, 50), (78, 44), (84, 42), (66, 56)], 5: [(42, 48), (80, 36), (86, 30), (68, 50)],
                            6: [(36, 44), (30, 26), (24, 20), (38, 42)], 7: [(34, 40), (36, 46), (42, 52), (44, 56)]},
                 base.tw([(62, 60), (64, 61), (63, 62), (61, 61)], f))
    far = (112 - reach[0] + 4, reach[1]) if state == 6 else (42 - drift * .5, 58 + wave * 2)
    arms = [line(f"M48 45 Q42 52 {far[0]:.0f} {far[1]:.0f}", INK, 6.4), line(f"M48 45 Q42 52 {far[0]:.0f} {far[1]:.0f}", SKIN, 3.4)]
    front_arm = [line(f"M63 45 Q70 54 {reach[0]} {reach[1]}", INK, 6.4), line(f"M63 45 Q70 54 {reach[0]} {reach[1]}", SKIN, 3.4)]
    nod = pick(state, f, {0: [0, 1, 0, -1], 5: [2, -2, -3, 0], 6: [3, -3, -4, 0], 7: [-3, -2, -1, 0]}, 0)
    face = [path("M45 27 Q46 17 56 18 Q67 18 66 28 Q65 39 56 41 Q46 39 45 27Z", SKIN)]
    singing = state in (5, 6) or state == 4 and f in (1, 2) or state == 0 and f == 2
    if eyes == "hurt":
        face.append(line("M50 27 l5 4 l-5 3 M63 27 l-5 4 l5 3", INK, 2))
    elif eyes == "shut" or singing:
        face.append(line("M49 30 q3.4 3 7 0 M59 30 q3 3 6 0", INK, 2))
    else:
        face += [blob(52.5, 30, 2.4, 3.2, "#f3f6ff", 1.4, 3), blob(61.5, 30, 2.2, 3, "#f3f6ff", 1.4, 4),
                 blob(53, 30.5, 1.1, 1.6, SEA_DARK, 0, 5), blob(62, 30.5, 1.1, 1.6, SEA_DARK, 0, 6)]
    face.append(blob(57, 36, 2.6, 3.2 if state == 6 else 2.4, "#7a3b55", 1.2, 8, .08) if singing else line("M55 36 q2.6 2 5 0", "#8a5570", 1.6))
    face += [blob(48.5, 34, 1.8, 1.2, PINK, 0, 9), blob(64, 34, 1.6, 1.1, PINK, 0, 10)]
    fringe = []
    for i, (x, ex, ey) in enumerate([(47, 38, 50), (65, 74, 48), (50, 44, 38)]):
        s = sin(f * pi / 2 + i * 2.1) * 3
        fringe += tendril([(x, 22), (x - 6 + s, 28), (ex + 6 - s - drift * .5, ey - 12), (ex + s - drift * .7, ey - rise * .5)], 4.6, i == 2)
    pulse = pick(state, f, {0: [1, 1.04, 1.07, 1.03], 6: [1, 1.14, 1.22, 1.08], 5: [1, 1.1, 1.14, 1.04]}, 1 + .03 * wave)
    crown = [group([
        path("M36 22 C36 6 46 0 56 0 C68 0 77 8 76 22 Q71 18 68 23 Q63 17 59 22 Q54 17 50 22 Q45 18 43 23 Q40 19 36 22Z", "#4fa7ae"),
        path("M40 17 C42 7 49 4 56 4 C64 4 70 8 72 15 C62 9 50 10 40 17Z", "#84ced0", 0),
        *[blob(x, y, r, r * .86, GLOW, 1.3, int(x), .1) for x, y, r in [(45, 13, 3.6), (56, 9, 4.4), (67, 13, 3.4), (51, 17, 2), (63, 18, 2.2)]],
        line(f"M40 23 q{-2+wave*3:.1f} 7 {1-wave*2:.1f} 12 M72 22 q{3-wave*3:.1f} 7 {wave*2:.1f} 13", "#84ced0", 2.4),
    ], f"translate(56 {20+nod}) scale({pulse:.2f} {2-pulse:.2f}) translate(-56 -20)")]
    lights = [blob(x, y, 1.6 * pulse, 1.6 * pulse, GLOW, 0, i) for i, (x, y) in enumerate([(52, 70), (58 + flick * .3, 78), (54 + flick * .6, 86), (28, 62), (80, 62)])]
    notes = []
    if singing and state:
        for i in range(2 if state < 6 else 4):
            x, y = 80 + (i % 2) * 12 - (i // 2) * 66, 30 - i * 4 - f * 4
            notes += [line(f"M{x+3} {y} L{x+3} {y-10} q6 1 5 6", GLOW, 2), blob(x, y + 1, 3.2, 2.6, GLOW, 1, 30 + i)]
    bubbles = [line(f"M{x} {y} m-{r} 0 a{r} {r} 0 1 0 {2*r} 0 a{r} {r} 0 1 0 -{2*r} 0", "#cfe8ee", 1.3)
               for x, y, r in [(22, 92 - f * 7, 2.6), (90, 80 - f * 5, 1.8)]]
    parts = back + arms + tail + fin + torso + front_arm + face + fringe + crown + lights
    return posed(posed(parts, 56, 100, lean, lift=hover), 56, 100, sx=.87, sy=.87) + notes + bubbles


# ---------------------------------------------------------------- Ghost
CLOTH, CLOTH_SHADE, CLOTH_DARK, IRON = "#d3b08b", "#a88266", "#6f4b45", "#7a5a52"


def chain(points, links=8):
    """Linked oval rings strung along a bezier so the chain can swing."""
    out = []
    (x0, y0), (x1, y1), (x2, y2) = points
    for i in range(links):
        t = i / (links - 1)
        x = (1 - t) ** 2 * x0 + 2 * t * (1 - t) * x1 + t * t * x2
        y = (1 - t) ** 2 * y0 + 2 * t * (1 - t) * y1 + t * t * y2
        dx, dy = 2 * (1 - t) * (x1 - x0) + 2 * t * (x2 - x1), 2 * (1 - t) * (y1 - y0) + 2 * t * (y2 - y1)
        from math import atan2
        angle = atan2(dy, dx) * 180 / pi
        wide = 3.6 if i % 2 else 2.0
        d = f"M-4.2 0 C-4.2 {-wide} 4.2 {-wide} 4.2 0 C4.2 {wide} -4.2 {wide} -4.2 0Z"
        out.append(group([line(d, INK, 3.8), line(d, IRON, 1.6)], f"translate({x:.1f} {y:.1f}) rotate({angle:.0f})"))
    return out


def ghost(state, f, blink=False):
    eyes = mood(state, f, blink)
    wave = sin(f * pi / 2)
    hover = 7 + pick(state, f, {0: [0, 2, 3, 1], 3: [0, 7, 9, 2], 6: [2, 8, 13, 4], 7: [3, 6, 3, 0], 8: [-4, -2, 1, 0]}, abs(wave) * 3)
    lean = pick(state, f, {1: [3, 6, 3, 6], 2: [17, 21, 17, 21], 3: [-14, 26, 32, 7], 4: [-13, 11, 15, 3], 7: [-24, -17, -10, -3],
                           9: [6, 22, -20, -6]}, 0)
    flow = pick(state, f, {1: [5, 9, 5, 9], 2: [15, 20, 14, 19], 3: [-4, 18, 22, 8], 7: [-10, -7, -4, 0], 9: [4, 14, -12, -4]}, wave * 3)
    swing = pick(state, f, {1: [-7, 0, 9, 1], 2: [10, 18, 12, 20], 4: [-16, 12, 22, 4], 5: [-10, -24, 20, 6], 6: [0, -22, 24, 0],
                            7: [20, -16, 10, -4], 9: [0, -20, 18, 0]}, wave * 5)
    fright = state == 7 or state == 8 and f == 0
    ragged = f"M{30-flow} 76 L{37-flow*.8} 90 L{43-flow*.5} 80 L{48-flow*.6} 95 L55 82 L{62-flow*.4} 93 L68 80 L{78-flow*.3} 88 L82 70"
    feet = [line(f"M47 80 L{46+wave*3:.0f} 94 M64 80 L{66-wave*3:.0f} 92", INK, 7),
            line(f"M47 80 L{46+wave*3:.0f} 94 M64 80 L{66-wave*3:.0f} 92", CLOTH_DARK, 3.6)]
    cape = [path(f"M40 40 Q{24-flow} 54 {30-flow} 76 L{37-flow*.8} 90 L{43-flow*.5} 80 L{48-flow*.6} 95 L55 82 L{62-flow*.4} 93 L68 80 "
                 f"L{78-flow*.3} 88 L82 70 Q84 50 72 40Z", CLOTH),
            path(f"M40 44 Q{28-flow} 58 {33-flow} 76 L{38-flow*.8} 84 Q{38-flow*.3} 62 49 48Z", CLOTH_SHADE, 0),
            line(f"M{40-flow*.3} 66 l5 2 M{40-flow*.3} 70 l6 -1 M72 74 l-6 3", INK, 1.4),
            line("M70 50 Q74 62 72 78", CLOTH_DARK, 1.6)]
    rear_chain = chain(((38, 46), (16 - swing, 64), (24 - swing * 1.6, 90)), 8)
    ear = pick(state, f, {7: [-20, -14, -8, -2], 8: [-16, -8, -2, 0], 6: [4, 14, 20, 6], 3: [0, -16, -20, -4]}, wave * 5)
    shiver = (f % 2) * 4 - 2 if fright else 0
    hood = [
        group([path("M0 0 Q-9 -4 -13 2 Q-17 8 -12 11 Q-11 4 -2 9Z", CLOTH), blob(-12.5, 11, 3, 3.4, CLOTH_SHADE, 1.6, 2)],
              f"translate(39 20) rotate({ear:.0f})"),
        group([path("M0 0 Q9 -4 13 2 Q17 8 12 11 Q11 4 2 9Z", CLOTH), blob(12.5, 11, 3, 3.4, CLOTH_SHADE, 1.6, 3)],
              f"translate(73 20) rotate({-ear:.0f})"),
        path("M36 36 Q34 12 54 9 Q61 3 64 11 Q80 17 78 40 Q78 50 70 52 L66 47 L60 54 L53 47 L45 53 L41 47 Q36 45 36 36Z", CLOTH),
        path("M66 14 Q77 22 76 40 Q75 47 70 49 Q74 30 66 14Z", CLOTH_SHADE, 0),
        line("M55 10 Q56 16 54 22 M52 13 l6 2 M51 18 l6 1 M39 40 l5 -1 M41 37 l1 6", INK, 1.5),
    ]
    face = []
    if eyes == "shut":
        face += [line("M43 31 q5 4 11 0 M60 31 q5 4 11 0", INK, 2.6)]
    elif eyes == "hurt":
        face += [line("M43 25 l11 6 l-11 6 M71 25 l-11 6 l11 6", INK, 2.8)]
    else:
        big = 1.22 if eyes == "fierce" or fright else 1
        face += [blob(49, 31, 7.4 * big, 7.6 * big, "#7a4a48", 2.4, 4, .06), blob(66, 31, 6.6 * big, 6.8 * big, "#8a5248", 2.4, 5, .06),
                 line(f"M{49-3} 31 l6 0 M49 28 l0 6 M47 29 l4 4 M51 29 l-4 4", "#f0c27c", 1.3),
                 line("M63 28 l6 6 M69 28 l-6 6", "#f0c27c", 1.8)]
    face.append(blob(58, 44, 3, 4.4, "#3a2528", 0, 6, .12) if fright else line("M51 43 l13 0 M54 41 l0 4 M58 41 l0 4 M61 41 l0 4", INK, 1.6))
    front_chain = chain(((74, 46), (58 + swing * .4, 78), (38, 54)), 9) + chain(((74, 48), (90 + swing, 66), (80 + swing * 1.5, 88)), 6)
    reach = pick(state, f, {4: [(70, 62), (90, 52), (98, 54), (80, 62)], 5: [(66, 52), (88, 38), (94, 42), (78, 58)],
                            6: [(64, 56), (86, 32), (90, 28), (76, 56)], 9: [(70, 56), (96, 48), (44, 58), (62, 62)]}, (62 + swing * .2, 65 + wave))
    arm = [line(f"M70 50 Q{(70+reach[0])/2+4:.0f} {(50+reach[1])/2+6:.0f} {reach[0]:.0f} {reach[1]:.0f}", INK, 8),
           line(f"M70 50 Q{(70+reach[0])/2+4:.0f} {(50+reach[1])/2+6:.0f} {reach[0]:.0f} {reach[1]:.0f}", CLOTH, 4.6)]
    lit = 1.25 if state in (4, 5, 6) and f in (1, 2) else 1
    lamp = [group([base_part for base_part in [lantern(0, 0, 0, lit)]], f"translate({reach[0]:.0f} {reach[1]+9:.0f}) rotate({swing:.0f}) scale(1.12)")]
    wisps = []
    if state in (3, 4, 5, 6, 9):
        for i in range(2 + (state in (6, 9)) * 2):
            x, y = 22 + i * 22 - f * 4 if state != 6 else 14 + i * 28, 46 + sin(i * 2 + f) * 20
            wisps.append(path(f"M{x} {y} q6 -10 2 -16 q10 6 6 16 q-2 8 -8 0Z", "#cfe3cf", 1.4, opacity=.8))
    parts = rear_chain + feet + cape + arm + [group(hood + face, f"translate({shiver} 0)")] + front_chain + lamp
    squash = pick(state, f, {8: [.82, .92, 1.05, 1], 9: [.92, .78, .66, .96]}, 1)
    return posed(posed(parts, 56, 100, lean, 1 if squash >= 1 else 2 - squash, squash, hover), 56, 100, sx=.9, sy=.9) + wisps


# ---------------------------------------------------------------- Effects
def effects():
    for i, turn in enumerate((0, 1)):
        svg(f"fx_feather{i}", 20, 12, path("M2 7 Q8 0 18 3 Q12 11 2 7Z", CREAM if not turn else GREY, 1.6)
            + line("M2 7 L15 4", GREY_DARK, 1))
    for i, up in enumerate((-1, 1)):
        body = [path(f"M15 17 Q9 {17+up*12} 2 {17+up*13} Q8 {17+up*5} 12 18Z", GREY_DARK, 1.8),
                path("M8 18 Q16 10 27 15 Q31 17 28 21 Q18 27 8 18Z", GREY), path("M8 18 L1 15 L3 21 L1 25Z", GREY_DARK, 1.6),
                blob(27, 14, 5.4, 5, GREY, 1.8, 3), path("M31 13 L37 15 L31 17Z", GOLD, 1.2), blob(28.5, 13, 1.1, 1.1, INK, 0, 4),
                path("M23 9 L24 4 L27 7 L29 3 L31 9Z", GOLD, 1.3),
                path(f"M20 17 Q26 {17+up*13} 34 {17+up*11} Q28 {17+up*3} 24 18Z", CREAM, 1.8)]
        svg(f"fx_bird{i}", 40, 34, "".join(body))
    svg("fx_bubble", 56, 56, path(closed([(28, 3), (44, 9), (53, 26), (47, 45), (29, 53), (11, 46), (3, 29), (10, 11)]), "#bfe0e8", 2.4, "#6c93b8", .45)
        + line("M13 20 Q17 11 27 9 M40 45 Q45 41 47 35", "#f4fbff", 3) + blob(17, 26, 2.2, 2.6, "#f4fbff", 0, 2))
    svg("fx_note0", 20, 26, line("M9 19 L9 3 q8 2 8 9", INK, 4.4) + line("M9 19 L9 3 q8 2 8 9", GLOW, 2) + blob(6, 20, 5, 4, GLOW, 1.6, 3))
    svg("fx_note1", 26, 26, line("M8 19 L9 4 L21 2 L21 17", INK, 4.4) + line("M8 19 L9 4 L21 2 L21 17", GLOW, 2)
        + blob(6, 20, 4.4, 3.6, GLOW, 1.6, 4) + blob(18, 18, 4.4, 3.6, GLOW, 1.6, 5))
    svg("fx_wisp0", 24, 32, path("M12 30 Q3 27 5 18 Q7 10 14 2 Q13 10 18 15 Q23 27 12 30Z", "#cfe3cf", 1.8, "#5d7a72", .92) + blob(10, 21, 1.4, 2, INK, 0, 1) + blob(15, 21, 1.4, 2, INK, 0, 2))
    svg("fx_wisp1", 24, 32, path("M11 30 Q2 24 7 16 Q11 11 9 3 Q18 9 19 17 Q22 28 11 30Z", "#b9d7c6", 1.8, "#5d7a72", .92))
    svg("fx_dust", 28, 24, "".join(blob(x, y, r, r * .8, c, 0, i, .2, 7, opacity=.85) for i, (x, y, r, c) in
                                    enumerate([(11, 13, 8, "#cdaf86"), (19, 11, 6, "#e3c99a"), (8, 9, 4, "#e9d5a8")]))
        + "".join(path(f"M{x} {y-2.4} L{x+1.6} {y} L{x} {y+2.4} L{x-1.6} {y}Z", "#fbe9b0", 0) for x, y in [(16, 7), (23, 16), (6, 18)]))
    petals = "".join(group([path("M0 -6 Q7 -15 0 -23 Q-7 -15 0 -6Z", "#f6dd97", 1.8)], f"translate(28 28) rotate({i*60+8*sin(i*3):.0f})") for i in range(6))
    svg("fx_orb", 56, 56, petals + blob(28, 28, 10, 10, "#f2b64c", 2.4, 5, .08) + blob(27, 27, 5.6, 5.4, "#ffeeb8", 0, 6, .12))


HEROES = (("pigeon", pigeon, 10), ("moth", moth, 9), ("mermaid", mermaid, 9), ("ghost", ghost, 10))

# (scale, dx) for rows that need it; see contain() in 007b.
FIT = {"moth": {2: (1.0, -7.0), 3: (1.0, -6.0), 6: (0.971, 0)}, "pigeon": {2: (1.0, -6.0), 3: (0.961, 0)}}

if __name__ == "__main__":
    for hero, draw, rows in HEROES:
        frames = [draw(state, f, state == 0 and f == 3) for state in range(rows) for f in range(4)]
        sheet("order_" + hero, base.contain(frames, FIT.get(hero, {})), 112, 112)
        base.move_sheet("order_" + hero, draw, fit=FIT.get(hero, {}))
        svg(f"order_{hero}_portrait", 108, 108, group(draw(0, 0), "translate(-2 4)"))
    effects()
    print("007C art written")
