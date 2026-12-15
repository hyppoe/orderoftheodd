"""007D movement cycles for Rat, Clown and Magician. The approved 007A contours
are reused part by part; legs, tail, gloves and cape now move on their own.
Rows: idle, walk, sprint. Portraits are left untouched."""
from pathlib import Path
from math import sin, cos, pi

source = Path("art_source/007a.py").read_text(encoding="utf-8").split("def write(")[0]
env = {}
exec(source, env)
path, line, group, INK, DEST = env["path"], env["line"], env["group"], env["INK"], env["DEST"]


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
        flick = [0, 5, 8, 3][f]
        tail = stroke(f"M29 66 Q{16-flick*.4} {76} {12} {60-flick} Q{9} {46-flick*.5} {18+flick*.6} {42} Q{27} {39+flick*.4} {25} {50}", "#bf807c", 2.8)
        nod = [0, .6, 1.2, .4][f]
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
        rock = [0, 3, 0, -3][f]
        return base[0:4] + [group(torso + [left_arm, right_arm, group([head], f"translate(0 {[0, 1, 2, 1][f]}) rotate({rock} 44 44)")], "")]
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
    hover = -[0, 2.4, 4, 1.8][f] - (3 if moving else 0)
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


def write(name, draw):
    frames = [draw(state, f, state == 0 and f == 3) for state in range(3) for f in range(4)]
    if name == "clown":
        frames = [[group(parts, "translate(46 74) scale(.9) translate(-46 -74)")] for parts in frames]
    body = "".join(group(parts, f"translate({i%4*96} {i//4*84})") for i, parts in enumerate(frames))
    (DEST / f"order_{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="768" height="504" viewBox="0 0 384 252" '
        f'stroke-linecap="round" stroke-linejoin="round">{body}</svg>', encoding="utf-8")


for draw in (rat, clown, magician):
    write(draw.__name__, draw)
print("007D movement written")
