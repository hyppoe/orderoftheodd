"""007D movement cycles for Rat, Clown and Magician. The approved 007A contours
are reused part by part; legs, tail, gloves and cape now move on their own.
Rows: idle, walk, sprint. Portraits are left untouched."""
from pathlib import Path
from math import sin, cos, pi

source = Path("art_source/007a.py").read_text(encoding="utf-8").split("def write(")[0]
env = {}
exec(source, env)
path, line, group, INK, DEST = env["path"], env["line"], env["group"], env["INK"], env["DEST"]


def tw(seq, f):
    n = len(seq)
    lo = int(f) % n
    u = float(f) - int(f)
    return seq[lo] if u == 0 else seq[lo] + (seq[(lo + 1) % n] - seq[lo]) * u


def stroke(d, color, width):
    return [line(d, INK, width + 2.6), line(d, color, width)]


def step(phase, reach, rise):
    """A foot on a gait circle: planted while sweeping back, lifted coming forward."""
    return cos(phase) * reach, max(0, sin(phase)) * rise


def rat(state, f, blink):
    base = env["rat"](0, blink)
    body, hand, front, head, scarf = base[2], base[3], base[4], base[5], base[6:8]
    t = f * pi / 2
    if state == 0:
        flick = tw([0, 5, 8, 3], f)
        tail = stroke(f"M29 66 Q{16-flick*.4} {76} {12} {60-flick} Q{9} {46-flick*.5} {18+flick*.6} {42} Q{27} {39+flick*.4} {25} {50}", "#bf807c", 2.8)
        nod = tw([0, .6, 1.2, .4], f)
        return tail + [body, hand, front, group([head], f"translate(0 {nod})")] + scarf
    sprint = state == 2
    reach, rise = (10, 7) if sprint else (6, 5)
    bounce = -abs(sin(t)) * (3.5 if sprint else 2)
    # Tail lags the body and whips; flat and streaming at full speed.
    a, b = sin(t + 1.2), sin(t + 3.0)
    if sprint:
        tail = stroke(f"M29 {66+bounce} C18 {64+a*9} 11 {52+b*9} {0+a*2} {56+a*10}", "#bf807c", 2.8)
    else:
        tail = stroke(f"M29 {66+bounce} C14 {76+a*6} 6 {60+b*7} {15+a*4} {48+b*5} Q{22+a*4} {42+b*3} {26} {50+a*3}", "#bf807c", 2.8)
    paws = []
    for x, offset, color, far in ((34, pi, "#94636b", True), (58, pi * .5, "#94636b", True), (32, 0, "#c08584", False), (60, pi * 1.5, "#c08584", False)):
        dx, lift = step(t + offset, reach, rise)
        fx, fy = x + dx, (71 if far else 73) - lift
        paws.append((far, stroke(f"M{x} {65+bounce} Q{x+dx*.3+3} {69+bounce} {fx} {fy}", "#685361", 3.6)
                     + [path(f"M{fx-4} {fy} Q{fx} {fy-4} {fx+6} {fy} Q{fx+2} {fy+3} {fx-4} {fy}Z", color, 1.8)]))
    far = [p for is_far, parts in paws if is_far for p in parts]
    near = [p for is_far, parts in paws if not is_far for p in parts]
    lean = 9 if sprint else 3
    stretch = 1 + (cos(t * 2) * .05 if sprint else 0)
    upper = group([body, group([head], f"translate({sin(t)*1.2} {abs(cos(t))*1.6-.8})")] + scarf,
                  f"translate(0 {bounce}) rotate({lean} 46 64) translate(46 64) scale({stretch} {2-stretch}) translate(-46 -64)")
    return tail + far + [upper] + near


def clown(state, f, blink):
    base = env["clown"](0, blink)
    left_shoe, right_shoe, torso, left_arm, right_arm, head = base[1], base[2], base[4:10], base[10], base[11], base[12]
    if state == 0:
        rock = tw([0, 3, 0, -3], f)
        return base[0:4] + [group(torso + [left_arm, right_arm, group([head], f"translate(0 {tw([0, 1, 2, 1], f)}) rotate({rock} 44 44)")], "")]
    t = f * pi / 2
    sprint = state == 2
    bounce = -abs(sin(t)) * (6 if sprint else 4)
    feet = []
    for shoe, hip, home, offset in ((left_shoe, (41, 61), (32, 69), pi), (right_shoe, (50, 61), (59, 69), 0)):
        dx, lift = step(t + offset, 15 if sprint else 10, 13 if sprint else 10)
        dy = -lift
        turn = -sin(t + offset) * (26 if sprint else 18)
        fx, fy = home[0] + dx, home[1] + dy
        knee = (hip[0] + dx * .35 + 4, (hip[1] + fy) / 2 - lift * .35)
        feet.append(stroke(f"M{hip[0]} {hip[1]+bounce} Q{knee[0]} {knee[1]} {fx} {fy-2}", "#73516b", 4.6))
        feet.append([group([shoe], f"translate({dx} {dy}) rotate({turn} {home[0]} {home[1]})")])
    swing = sin(t) * (34 if sprint else 24)
    lean = 11 if sprint else -4 * sin(t)
    upper = group([group([right_arm], f"rotate({-swing} 55 50)")] + torso + [group([left_arm], f"rotate({swing} 34 50)"),
                  group([head], f"translate(0 {abs(cos(t))*2-1}) rotate({sin(t + 2.2)*(12 if sprint else 8)} 44 44)")],
                  f"translate(0 {bounce}) rotate({lean} 46 60)")
    return [p for parts in feet for p in parts] + [upper]


def magician(state, f, blink):
    t = f * pi / 2
    sprint, moving = state == 2, state > 0
    hover = -tw([0, 2.4, 4, 1.8], f) - (3 if moving else 0)
    drag = (16 if sprint else 6) if moving else 0
    ripple = lambda i: sin(t + i * 1.9) * (5 if sprint else 3)
    cape = [
        path(f"M34 40 Q43 38 55 40 L63 49 Q{62-drag*.3} 60 {70-drag+ripple(0)} {70-drag*.25} Q{64-drag*.8} {69+ripple(1)*.5} "
             f"{59-drag*.7} {66+ripple(1)} L{59-drag*.8+ripple(2)} {73-drag*.2} Q{46-drag} {69+ripple(3)} {37-drag} {71} "
             f"L{25-drag*1.1+ripple(1)} {73-drag*.45} Q{27-drag*.4} 61 27 55Z", "#684962"),
        path(f"M38 45 Q45 49 54 45 L{57-drag*.4} {66+ripple(2)*.5} Q{50-drag*.5} 69 {39-drag*.5} 68 L{35-drag*.3} 64Z", "#9f554f", 1.6),
        path(f"M57 43 Q60 47 60 54 Q{63-drag*.3} 63 {68-drag*.6} 68 L{62-drag*.5} 66 56 58Z", "#b46a5b", 0),
        path("M47 49 L49 54 54 55 49 57 47 62 45 58 41 56 45 54Z", "#e9b56c", 1),
    ]
    lag = sin(t - 1.1) * (2.4 if moving else 1.4)
    tip = (-9 if sprint else -3 if moving else 0) + sin(t - .8) * 3
    crown = [
        path("M29 15 Q39 9 50 10 Q61 11 67 16 L62 28 60 36 Q64 38 73 35 Q80 33 78 38 Q73 45 61 46 L60 47 Q58 55 48 54 "
             "L38 52 35 47 Q22 46 21 41 Q19 36 32 34 30 23Z", "#594057"),
        path("M32 30 Q46 24 61 29 L60 35 Q44 31 33 35Z", "#a05450", 1.8),
        line("M41 20 L39 17 M59 21 L60 18", "#9c726c", 1.2),
    ]
    face = [path("M35 41 Q46 40 60 44 L59 47 Q57 54 48 53 L38 51Z", "#3e2a3c", 1.6),
            line("M25 39 Q34 33 43 36 Q58 42 70 39", "#846078", 2),
            line("M42 46 L44 46 M52 47 L54 47", "#f1cb89", 2.3) if blink else
            path("M42 43 Q45 42 45 46 Q45 51 42 50 Q40 49 42 43 M52 44 Q55 43 55 48 Q54 52 52 50 Q51 48 52 44", "#f6d18d", 0)]
    head = group(face + [group(crown, f"translate(0 {lag}) rotate({tip} 46 40)")], f"translate({3 if sprint else 0} {sin(t)*.8})")
    # Gloves circle on their own, trailing behind when moving fast.
    gl = env["magician"](0, False)
    lx, ly = cos(t) * 4 - drag * .7, sin(t) * 5 + (2 if sprint else 0)
    rx, ry = cos(t + pi) * 4 - drag * 1.5, sin(t + pi) * 5 + (7 if sprint else 0)
    gloves = [group([gl[1]], f"translate({lx} {ly}) rotate({sin(t)*18} 22 56)"),
              group([gl[2]], f"translate({rx} {ry}) rotate({-sin(t)*18} 70 56)")]
    lean = 12 if sprint else 4 if moving else 0
    return [group(cape + [head] + gloves, f"translate(0 {hover}) rotate({lean} 46 56)")]


# ------------------------------------------------------------- action frames
# Rows: dodge, attack, ability, ultimate, hurt, recover. Four poses each:
# gather, strike, follow-through, settle.
def posed(parts, lean=0, sx=1.0, sy=1.0, lift=0, dx=0, x=46, y=73):
    return group(parts, f"translate({x+dx} {y-lift}) rotate({lean}) scale({sx} {sy}) translate({-x} {-y})")


def spark(x, y, s, color="#f6d18d"):
    return path(f"M{x} {y-s} L{x+s*.3} {y-s*.28} {x+s} {y} {x+s*.26} {y+s*.3} {x} {y+s} {x-s*.3} {y+s*.26} {x-s} {y} {x-s*.28} {y-s*.3}Z", color, 1)


def puff(x, y, s, color="#d9cbd8"):
    return path(f"M{x-s} {y+s*.3} Q{x-s*1.2} {y-s*.5} {x-s*.35} {y-s*.45} Q{x-s*.1} {y-s*1.1} {x+s*.45} {y-s*.6} "
                f"Q{x+s*1.25} {y-s*.45} {x+s*.95} {y+s*.2} Q{x+s} {y+s*.8} {x+s*.2} {y+s*.6} Q{x-s*.5} {y+s*.95} {x-s} {y+s*.3}Z", color, 1.5)


def streak(x, y, length, rise=0):
    return line(f"M{x} {y} q{-length*.5} {rise-2} {-length} {rise}", "#eadbc4", 1.8)


def rat_paw(x0, y0, x, y, far=False):
    color = "#94636b" if far else "#c08584"
    return stroke(f"M{x0} {y0} Q{(x0+x)/2+3} {(y0+y)/2+2} {x} {y}", "#685361", 3.6) + [
        path(f"M{x-4} {y} Q{x} {y-4} {x+6} {y} Q{x+2} {y+3} {x-4} {y}Z", color, 1.8)]


def rat_frame(row, k):
    base = env["rat"](0, row in (3,) or (row == 7) or (row == 8 and k < 2))
    body, hand, front, head, scarf = base[2], base[3], base[4], base[5], base[6:8]
    jaws = [path("M62 49 Q72 50 81 47 Q80 58 72 61 Q64 60 62 49Z", "#4c2730", 2),
            path("M64 56 Q70 58 78 55 Q76 63 70 63 Q65 62 64 56Z", "#816773", 2),
            path("M68 49 L70 54 72 49.5Z M74 49 L75.5 53 77 48.5Z M69 58 L71 54 73 57.6Z", "#f4e8cb", 1)]
    def tail(d):
        return stroke(d, "#bf807c", 2.8)
    def whole(lean=0, sx=1.0, sy=1.0, lift=0, dx=0, neck=(0, 0, 0), tail_d="M29 66 C16 76 8 62 15 52 Q20 44 27 49",
              near=((32, 73), (60, 73)), far=((34, 71), (58, 71)), mouth=False, extra=()):
        skull = [head] + (jaws if mouth else [])
        neck_x, neck_y, neck_turn = neck
        upper = posed([body, group([group(skull, f"rotate({neck_turn} 46 40)")], f"translate({neck_x} {neck_y})")] + scarf,
                      lean, sx, sy, lift, dx, 46, 66)
        parts = tail(tail_d)
        for i, (fx, fy) in enumerate(far):
            parts += rat_paw((34, 58)[i] + dx, 65 - lift, fx, fy, True)
        parts.append(upper)
        for i, (fx, fy) in enumerate(near):
            parts += rat_paw((32, 60)[i] + dx, 66 - lift, fx, fy)
        return [posed(parts + list(extra), sx=.9, sy=.9)]
    if row == 3:  # scurry: coil, shoot forward flat, skid, rise
        return [
            whole(-6, 1.08, .84, dx=-6, neck=(-3, 4, -6), tail_d="M27 68 C16 74 8 66 10 54 Q14 46 22 50"),
            whole(14, 1.24, .74, lift=6, dx=7, neck=(5, 5, 6), tail_d="M27 62 C16 60 8 58 0 55", near=((20, 66), (78, 66)), far=((24, 62), (72, 62)), extra=(streak(16, 44, 16), streak(12, 62, 12))),
            whole(9, 1.18, .8, lift=2, dx=8, neck=(3, 3, 2), tail_d="M29 66 C18 62 10 66 2 62", near=((34, 74), (74, 73)), far=((30, 70), (68, 71)), extra=(puff(16, 70, 6, "#c9b08a"), streak(20, 50, 12))),
            whole(2, 1.04, .94, dx=2, neck=(0, 1, 0), tail_d="M29 66 C16 70 10 58 16 48 Q22 42 28 46"),
        ][k]
    if row == 4:  # gnaw: draw back, lunge open-mouthed, snap, settle
        return [
            whole(-14, .96, 1.04, dx=-5, neck=(-5, -2, -12), tail_d="M29 66 C16 72 6 62 12 50 Q18 40 26 46", mouth=True),
            whole(13, 1.14, .9, lift=3, dx=9, neck=(6, 2, 8), tail_d="M27 64 C16 68 8 64 2 52", near=((30, 73), (80, 60)), far=((34, 71), (72, 56)), mouth=True, extra=(streak(36, 30, 14), streak(34, 56, 12))),
            whole(10, 1.08, .93, dx=8, neck=(5, 4, 10), tail_d="M27 66 C16 74 6 68 6 56", near=((34, 73), (76, 72)), far=((36, 71), (68, 70)), extra=(line("M87 33 L91 29 M89 42 L95 42 M86 51 L91 55", "#f4e8cb", 2),)),
            whole(3, 1.02, .98, dx=2, neck=(1, 1, 2)),
        ][k]
    bottle = lambda x, y, r: group([path(f"M{x-6} {y-4} Q{x-9} {y+6} {x} {y+8} Q{x+10} {y+6} {x+7} {y-4} L{x+2} {y-7} L{x+2} {y-11} L{x-3} {y-11} L{x-3} {y-7}Z", "#8d9a4b", 2),
                                    path(f"M{x-4} {y-13} L{x+3} {y-12} L{x+2} {y-9} L{x-3} {y-10}Z", "#b98a55", 1.4),
                                    path(f"M{x-4} {y+1} Q{x} {y-2} {x+5} {y+2} Q{x+2} {y+6} {x-3} {y+4}Z", "#c6d16a", 0)], f"rotate({r} {x} {y})")
    if row == 5:  # a lob: rear up with the bottle, hurl, follow through, drop
        return [
            whole(-20, .95, 1.07, lift=3, dx=-3, neck=(-3, -3, -8), near=((32, 73), (40, 33)), far=((34, 71), (52, 30)), extra=(bottle(40, 25, -24),)),
            whole(12, 1.1, .92, dx=6, neck=(4, 1, 6), near=((30, 73), (80, 46)), far=((34, 71), (68, 58)), mouth=True, extra=(bottle(84, 34, 50), streak(76, 34, 14, 6))),
            whole(16, 1.1, .88, dx=7, neck=(4, 4, 10), near=((32, 73), (72, 66)), far=((34, 71), (62, 68)), tail_d="M29 66 C16 66 8 56 6 46"),
            whole(3, 1.0, 1.0, neck=(0, 1, 0)),
        ][k]
    if row == 6:  # infestation: a rearing shriek that calls the others
        motes = lambda lift: [puff(x, y - lift, 4.4, "#aebb62") for x, y in ((14, 40), (80, 24), (24, 20))] + [spark(70, 14 - lift / 2, 4, "#d9e27a"), spark(10, 62 - lift, 3, "#d9e27a")]
        return [
            whole(6, 1.14, .82, neck=(2, 5, 8), tail_d="M29 68 C18 78 6 72 8 60"),
            whole(-24, .92, 1.12, lift=7, neck=(-2, -5, -20), near=((32, 71), (78, 40)), far=((34, 69), (28, 34)), tail_d="M29 62 C12 60 6 40 14 26 Q18 20 24 24", mouth=True, extra=motes(0)),
            whole(-22, .94, 1.1, lift=8, neck=(-2, -5, -17), near=((32, 70), (80, 34)), far=((34, 68), (24, 30)), tail_d="M29 62 C10 56 8 36 20 26 Q26 22 30 28", mouth=True, extra=motes(6)),
            whole(0, 1.12, .9, neck=(0, 2, 0)),
        ][k]
    if row == 7:  # hurt
        lean, dx = ((-22, -7), (-17, -6), (-10, -3), (-4, -1))[k]
        return whole(lean, 1.04, .93, lift=max(0, 3 - k), dx=dx, neck=(-4 + k, -2 + k, -14 + k * 4), tail_d="M29 66 C18 58 12 44 20 34 Q24 30 28 34",
                     near=((28 + k, 73), (66 - k * 2, 62 + k * 4)), extra=(spark(76 - k * 3, 14 + k * 2, 5 - k), spark(32 + k * 4, 12, 4 - k * .7)) if k < 3 else ())
    squash = ((1.16, .8), (1.08, .9), (.96, 1.06), (1.0, 1.0))[k]
    return whole((-4, 5, -3, 0)[k], *squash, neck=(0, (5, 3, -2, 0)[k], (8, -10, 9, 0)[k]))


def clown_frame(row, k):
    base = env["clown"](0, row == 7 or (row == 8 and k < 2))
    left_shoe, right_shoe, torso, left_arm, right_arm, head = base[1], base[2], base[4:10], base[10], base[11], base[12]
    pants = base[0]
    def whole(lean=0, sx=1.0, sy=1.0, lift=0, dx=0, left=0, right=0, tilt=0, nod=0, shoes=((0, 0, 0), (0, 0, 0)), extra=(), behind=()):
        upper = posed([group([right_arm], f"rotate({right} 55 50)")] + torso + [group([left_arm], f"rotate({left} 34 50)"),
                      group([head], f"translate(0 {nod}) rotate({tilt} 44 44)")], lean, sx, sy, lift, dx, 46, 64)
        feet = []
        for shoe, hip, home, (mx, my, turn) in ((left_shoe, (41, 62), (32, 69), shoes[0]), (right_shoe, (50, 62), (59, 69), shoes[1])):
            feet += stroke(f"M{hip[0]+dx} {hip[1]-lift} Q{hip[0]+dx+mx*.4+4} {(hip[1]+home[1]+my)/2} {home[0]+mx} {home[1]+my-2}", "#73516b", 4.6)
            feet.append(group([shoe], f"translate({mx} {my}) rotate({turn} {home[0]} {home[1]})"))
        return [posed(list(behind) + [pants if not lift and not dx else ""] + feet + [upper] + list(extra), sx=.86, sy=.86)]
    ball = lambda x, y, color: path(f"M{x-6} {y} Q{x-6} {y-7} {x+1} {y-6} Q{x+7} {y-5} {x+6} {y+2} Q{x+4} {y+7} {x-2} {y+6} Q{x-6} {y+5} {x-6} {y}Z", color, 2)
    confetti = lambda lift: [path(f"M{x} {y-lift} l5 -2 1 5 -4 2Z", c, 1) for x, y, c in ((8, 26, "#e6bb71"), (82, 30, "#5f8f89"), (20, 8, "#b85d51"), (70, 10, "#e9d5aa"), (86, 52, "#a85054"))]
    if row == 3:  # slapstick: wind up, feet fly out, land on the seat, spring back
        return [
            whole(10, 1.08, .86, dx=3, left=40, right=-40, tilt=8),
            whole(-34, 1.0, 1.0, lift=14, dx=-8, left=120, right=-130, tilt=-18, shoes=((20, -16, -50), (14, -28, -64)), extra=(streak(30, 66, 14, 4),)),
            whole(-20, 1.14, .8, dx=-6, left=70, right=-70, tilt=14, nod=3, shoes=((14, -3, -34), (10, -8, -40)), extra=(puff(18, 72, 7, "#c9b08a"), spark(66, 8, 6), spark(26, 6, 4))),
            whole(6, .94, 1.08, lift=7, left=30, right=-30, shoes=((0, -6, 8), (0, -5, -8))),
        ][k]
    if row == 4:  # juggling act: cock back, fling, follow through, catch
        return [
            whole(-12, .98, 1.02, dx=-4, left=60, right=-112, tilt=-9, extra=(ball(46, 22, "#5f8f89"), ball(17, 40, "#e0a244"))),
            whole(12, 1.05, .95, dx=5, left=-58, right=-52, tilt=7, shoes=((-6, 0, 0), (7, 0, -6)), extra=(ball(84, 42, "#b85d51"), ball(72, 24, "#e0a244"), streak(78, 44, 16), streak(66, 26, 12, 4))),
            whole(16, 1.08, .92, dx=7, left=-130, right=24, tilt=11, shoes=((-8, 0, 4), (9, 0, -8)), extra=(ball(88, 52, "#b85d51"), ball(16, 30, "#5f8f89"))),
            whole(3, 1.0, 1.0, left=-20, right=-20, tilt=2, extra=(ball(26, 46, "#b85d51"),)),
        ][k]
    present = lambda x, y, r: group([path(f"M{x-11} {y-7} L{x+10} {y-9} {x+12} {y+9} {x-10} {y+11}Z", "#5f8f89", 2), path(f"M{x-3} {y-8} L{x+3} {y-9} {x+5} {y+10} {x-1} {y+10}Z", "#e6bb71", 1.2),
                                     path(f"M{x} {y-9} Q{x-9} {y-19} {x-9} {y-10} Q{x-4} {y-8} {x} {y-9} Q{x+8} {y-20} {x+9} {y-11} Q{x+4} {y-8} {x} {y-9}Z", "#b85d51", 1.6)], f"rotate({r} {x} {y})")
    if row == 5:  # a surprise parcel: hoist, slam it forward, let go, dust off
        return [
            whole(-8, .96, 1.06, left=152, right=-152, tilt=-6, nod=-1, extra=(present(45, 6, -8),)),
            whole(15, 1.08, .9, dx=4, left=-105, right=-48, tilt=10, shoes=((-7, 0, 0), (8, 0, -5)), extra=(present(82, 54, 14), streak(70, 30, 14, -8))),
            whole(9, 1.06, .93, dx=3, left=-70, right=-70, tilt=6, extra=(present(84, 62, 0), puff(70, 70, 5, "#c9b08a"), puff(94, 70, 4, "#c9b08a"))),
            whole(-4, 1.0, 1.0, left=34, right=-34, tilt=-8),
        ][k]
    if row == 6:  # grand finale: crouch, leap with arms flung wide, hang, land
        return [
            whole(0, 1.16, .78, left=-24, right=24, nod=4),
            whole(-7, .93, 1.1, lift=12, left=126, right=-126, tilt=-10, shoes=((-6, -10, 20), (6, -12, -20)), extra=confetti(0)),
            whole(8, .94, 1.08, lift=15, left=140, right=-140, tilt=11, shoes=((-10, -14, 30), (10, -9, -26)), extra=confetti(8) + [spark(44, 4, 6)]),
            whole(0, 1.12, .88, left=70, right=-70, extra=confetti(-14)),
        ][k]
    if row == 7:
        lean, dx = ((-24, -7), (-18, -6), (-11, -3), (-4, -1))[k]
        return whole(lean, 1.04, .93, lift=max(0, 3 - k), dx=dx, left=80 - k * 18, right=-90 + k * 20, tilt=-22 + k * 6,
                     shoes=((-4, -max(0, 5 - k * 2), 16), (0, 0, 0)), extra=(spark(72 - k * 4, 6 + k * 3, 5 - k), spark(16 + k * 5, 8, 4 - k)) if k < 3 else ())
    squash = ((1.18, .78), (1.08, .9), (.95, 1.08), (1.0, 1.0))[k]
    return whole((-4, 5, -3, 0)[k], *squash, left=(-30, 20, -12, 0)[k], right=(30, -20, 12, 0)[k], tilt=(9, -13, 10, 0)[k], nod=(5, 2, -2, 0)[k])


def magician_frame(row, k):
    blink = row == 7 or (row == 8 and k < 2)
    gl = env["magician"](0, False)
    def whole(lean=0, sx=1.0, sy=1.0, lift=2, dx=0, drag=0, flare=0, left=(0, 0, 0), right=(0, 0, 0), hat=(0, 0, 0), extra=(), behind=()):
        r = flare
        cape = [
            path(f"M34 40 Q43 38 55 40 L63 49 Q{62-drag*.3+r} 60 {70-drag+r*1.6} {70-drag*.25-r*.5} Q{64-drag*.8} {69+r*.2} "
                 f"{59-drag*.7} 66 L{59-drag*.8} {73-drag*.2} Q{46-drag} 69 {37-drag} 71 L{25-drag*1.1-r*1.6} {73-drag*.45-r*.5} Q{27-drag*.4-r} 61 27 55Z", "#684962"),
            path(f"M38 45 Q45 49 54 45 L{57-drag*.4+r*.5} 66 Q{50-drag*.5} 69 {39-drag*.5} 68 L{35-drag*.3-r*.5} 64Z", "#9f554f", 1.6),
            path("M47 49 L49 54 54 55 49 57 47 62 45 58 41 56 45 54Z", "#e9b56c", 1),
        ]
        crown = [
            path("M29 15 Q39 9 50 10 Q61 11 67 16 L62 28 60 36 Q64 38 73 35 Q80 33 78 38 Q73 45 61 46 L60 47 Q58 55 48 54 L38 52 35 47 Q22 46 21 41 Q19 36 32 34 30 23Z", "#594057"),
            path("M32 30 Q46 24 61 29 L60 35 Q44 31 33 35Z", "#a05450", 1.8),
            line("M41 20 L39 17 M59 21 L60 18", "#9c726c", 1.2),
        ]
        face = [path("M35 41 Q46 40 60 44 L59 47 Q57 54 48 53 L38 51Z", "#3e2a3c", 1.6), line("M25 39 Q34 33 43 36 Q58 42 70 39", "#846078", 2),
                line("M42 46 L44 46 M52 47 L54 47", "#f1cb89", 2.3) if blink else
                path("M42 43 Q45 42 45 46 Q45 51 42 50 Q40 49 42 43 M52 44 Q55 43 55 48 Q54 52 52 50 Q51 48 52 44", "#f6d18d", 0)]
        hx, hy, turn = hat
        head = group(face + [group(crown, f"translate({hx} {hy}) rotate({turn} 46 36)")])
        gloves = [group([gl[1]], f"translate({left[0]} {left[1]}) rotate({left[2]} 22 56)"), group([gl[2]], f"translate({right[0]} {right[1]}) rotate({right[2]} 70 56)")]
        return [posed(list(behind) + [posed(cape + [head] + gloves, lean, sx, sy, lift, dx, 46, 66)] + list(extra), sx=.88, sy=.88)]
    card = lambda x, y, r, c="#b85d51": group([path(f"M{x-6} {y-9} Q{x} {y-10.5} {x+6} {y-8.6} L{x+5.4} {y+9} Q{x} {y+10} {x-6.4} {y+8.6}Z", "#f3e4bd", 1.6),
                                               path(f"M{x} {y-4} L{x+3} {y} {x} {y+4.4} {x-3} {y}Z", c, 0)], f"rotate({r} {x} {y})")
    if row == 3:  # vanishing act: gather the cape, go up in smoke, step out of it
        smoke = [puff(32, 58, 12), puff(58, 62, 14), puff(46, 40, 13), puff(62, 42, 8), puff(26, 40, 7)]
        return [
            whole(-6, .9, 1.02, flare=-7, left=(20, -4, 40), right=(-22, -5, -40), hat=(0, 4, -6)),
            whole(0, .5, .86, flare=-12, left=(26, 2, 60), right=(-28, 2, -60), hat=(0, -8, 14), extra=smoke + [spark(14, 30, 4), spark(78, 66, 5)]),
            [posed([puff(34, 62, 9), puff(56, 66, 10), puff(46, 52, 7), group([path("M29 15 Q39 9 50 10 Q61 11 67 16 L62 28 60 36 Q73 33 78 38 Q73 45 61 46 Q44 52 22 45 Q19 36 32 34 30 23Z", "#594057"),
                   path("M32 30 Q46 24 61 29 L60 35 Q44 31 33 35Z", "#a05450", 1.8)], "translate(2 2) rotate(-14 46 36)"), spark(18, 24, 5), spark(72, 58, 4)], sx=.88, sy=.88)],
            whole(5, 1.08, .92, flare=8, left=(-4, -6, -20), right=(4, -8, 20), extra=(puff(20, 70, 6), puff(74, 72, 5))),
        ][k]
    if row == 4:  # pick a card: draw, flick a fan, follow through, palm the next
        return [
            whole(-12, .98, 1.02, dx=-4, flare=2, left=(-4, 2, -18), right=(-34, -22, -40), hat=(-1, 0, -7), extra=(card(36, 24, -30),)),
            whole(12, 1.04, .96, dx=5, drag=7, flare=4, left=(-8, 6, -30), right=(10, -10, 30), hat=(3, 1, 8), extra=(card(84, 34, 66), card(86, 47, 90, INK), card(82, 60, 112), streak(74, 36, 16), streak(72, 60, 14))),
            whole(15, 1.06, .94, dx=6, drag=9, left=(-10, 8, -36), right=(6, 6, 60), hat=(3, 2, 10), extra=(card(92, 40, 92), card(90, 62, 130, INK))),
            whole(3, 1.0, 1.0, left=(4, -2, 8), right=(-8, -6, -12), extra=(card(62, 44, 12),)),
        ][k]
    if row == 5:  # hat trick: doff, rap the brim, present it, put it back
        return [
            whole(-7, 1.0, 1.0, left=(8, -20, 40), right=(-12, -30, -30), hat=(-8, -5, -16)),
            whole(8, 1.04, .96, dx=3, flare=6, left=(30, -8, 70), right=(8, -14, 20), hat=(24, 2, 108), extra=(spark(86, 22, 6), spark(78, 8, 4), spark(92, 38, 3.4))),
            whole(10, 1.05, .95, dx=4, flare=9, left=(34, -10, 76), right=(10, -20, 34), hat=(26, -1, 116), extra=(puff(86, 26, 7), spark(80, 6, 5), spark(92, 46, 4), spark(68, 14, 3))),
            whole(-2, 1.0, 1.0, left=(2, -14, 20), right=(-14, -24, -20), hat=(1, -6, -5)),
        ][k]
    if row == 6:  # rabbitastrophe: cape wide, both hands to the sky, sparks raining
        rain = lambda drop: [spark(x, y + drop, s) for x, y, s in ((10, 18, 5), (26, 6, 4), (66, 4, 4.4), (84, 16, 5.4), (90, 44, 3.4), (6, 46, 3.4))]
        return [
            whole(0, 1.14, .84, flare=-6, left=(16, 8, 34), right=(-16, 8, -34), hat=(0, 4, 0)),
            whole(-6, .94, 1.1, lift=8, flare=14, left=(-2, -34, 130), right=(2, -34, -130), hat=(0, -5, -7), extra=rain(0)),
            whole(6, .96, 1.07, lift=10, flare=17, left=(-6, -30, 146), right=(6, -36, -116), hat=(0, -7, 8), extra=rain(9)),
            whole(0, 1.08, .92, flare=8, left=(-6, -6, 20), right=(6, -6, -20), extra=rain(30)),
        ][k]
    if row == 7:
        lean, dx = ((-15, -2), (-11, -2), (-7, -1), (-3, 0))[k]
        return whole(lean, 1.02, .95, lift=4, dx=dx, flare=8 - k * 2, left=(-8 + k * 2, -16 + k * 4, -50 + k * 12), right=(10 - k * 2, -20 + k * 5, 56 - k * 14),
                     hat=(-8 + k * 2, -12 + k * 3, -30 + k * 8), extra=(spark(78 - k * 4, 20 + k * 3, 5 - k), spark(20 + k * 4, 12, 4 - k)) if k < 3 else ())
    squash = ((1.14, .82), (1.06, .92), (.96, 1.06), (1.0, 1.0))[k]
    return whole((-4, 4, -3, 0)[k], *squash, lift=(0, 2, 5, 2)[k], left=(0, (6, 2, -4, 0)[k], 0),
                 right=(0, (6, 2, -4, 0)[k], 0), hat=(0, (6, 2, -3, 0)[k], (9, -8, 5, 0)[k]))


ACTIONS = {"rat": rat_frame, "clown": clown_frame, "magician": magician_frame}


def write(name, draw):
    frames = [draw(state, f, state == 0 and f == 3) for state in range(3) for f in range(4)]
    if name == "clown":
        frames = [[group(parts, "translate(46 74) scale(.9) translate(-46 -74)")] for parts in frames]
    frames += [ACTIONS[name](row, k) for row in range(3, 9) for k in range(4)]
    body = "".join(group(parts, f"translate({i%4*96} {i//4*84})") for i, parts in enumerate(frames))
    (DEST / f"order_{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="768" height="1512" viewBox="0 0 384 756" '
        f'stroke-linecap="round" stroke-linejoin="round">{body}</svg>', encoding="utf-8")
    # Eight-frame cycles, with genuine in-between poses.
    cycle = [draw(state, i / 2, state == 0 and i == 7) for state in range(3) for i in range(8)]
    if name == "clown":
        cycle = [[group(parts, "translate(46 74) scale(.9) translate(-46 -74)")] for parts in cycle]
    if name in ("rat", "magician"):
        # The streaming tail and gloves reach furthest at full speed.
        cycle = [[group(parts, "translate(46 74) scale(.86) translate(-46 -74)")] if i >= 16 else parts for i, parts in enumerate(cycle)]
    body = "".join(group(parts, f"translate({i%8*96} {i//8*84})") for i, parts in enumerate(cycle))
    (DEST / f"order_{name}_move.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="1536" height="504" viewBox="0 0 768 252" '
        f'stroke-linecap="round" stroke-linejoin="round">{body}</svg>', encoding="utf-8")


if __name__ == "__main__":
    for draw in (rat, clown, magician):
        write(draw.__name__, draw)
print("007D movement written")
