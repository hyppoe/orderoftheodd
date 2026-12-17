"""The two new bosses, one drawing per pose. Used by dens.py."""
from math import cos, pi, sin

from dens_rooms import CAVE, GLASS, capfungus, framed, leaf, vine
from nowhere_kit import INK, oval, spline

POSES = ["idle", "idle2", "wind", "strike", "recover", "hurt", "phase", "defeat"]
BOX = (-132, -210, 264, 236)


def petal(a, cx, cy, angle, length, width, pal, w=2.2, torn=False):
    c, s = cos(angle), sin(angle)

    def at(u, v):
        return cx + c * u - s * v, cy + s * u + c * v
    pts = [at(length * .12, -width * .35) + (1,), at(length * .5, -width * .6), at(length * .86, -width * .42), at(length * 1.04, -width * .06) + (1,)]
    if torn:
        pts += [at(length * .82, width * .02) + (1,), at(length * .96, width * .22) + (1,)]
    pts += [at(length * .76, width * .5), at(length * .4, width * .56), at(length * .1, width * .32) + (1,)]
    a.shape(spline(pts, step=4), pal[0], pal[1], (-.06, -.1), w=w)
    a.stroke([at(length * .2, 0), at(length * .55, -width * .05), at(length * .84, width * .02)], pal[1], 3.0)


def fang(a, x, y, dx, dy, width=6):
    a.shape(spline([(x - width * .5, y, 1), (x + dx, y + dy, 1), (x + width * .5, y + 1, 1)], step=2), "#efe4c8", "#b8a890", w=1.4)


def mother_bloom(a, pose):
    """A carnivorous crown rooted in a split watering can, its stem thick as a waist."""
    pal = (("#b9446e", "#7e2a50"), ("#c85a62", "#8c3446"), ("#9c4480", "#6a2a5e"))
    if pose == "defeat":
        pal = (("#8a6a70", "#66505a"), ("#948070", "#6e5e54"), ("#7c6478", "#5a485a"))
    lean = {"idle": 0, "idle2": 3, "wind": -10, "strike": 12, "recover": 5, "hurt": -7, "phase": 0, "defeat": 22}[pose]
    lift = {"idle": 0, "idle2": -3, "wind": -12, "strike": 10, "recover": 6, "hurt": 2, "phase": -16, "defeat": 44}[pose]
    spread = {"idle": 1.0, "idle2": 1.04, "wind": .78, "strike": 1.2, "recover": 1.08, "hurt": .86, "phase": 1.3, "defeat": .72}[pose]
    gape = {"idle": 17, "idle2": 21, "wind": 8, "strike": 38, "recover": 24, "hurt": 30, "phase": 40, "defeat": 5}[pose]
    hx, hy = lean, -96 + lift
    # Root-limbs spilling over the floor.
    for k, pts in enumerate(([(-20, -18), (-58, -6), (-78, -18), (-96, 6)], [(20, -18), (56, -4), (80, -20), (100, 4)],
                             [(-14, -10), (-34, 12), (-62, 16)], [(14, -10), (38, 14), (66, 12)])):
        reach = 1.14 if pose == "strike" else 1.0
        vine(a, [(x * reach, y) for x, y in pts], 12 - k, GLASS["vine"])
    # Two lashing arms ending in toothed pods.
    for side in (-1, 1):
        ax = {"wind": 70, "strike": 104, "phase": 88, "defeat": 66}.get(pose, 80)
        ay = {"wind": -118, "strike": -26, "phase": -132, "defeat": 2, "idle2": -68}.get(pose, -62)
        tip = (side * ax, ay + side * 3)
        vine(a, [(side * 14, -40), (side * 52, -30 + lift * .3), (side * (ax - 6), ay + 30), tip], 10, "#6c8a3c")
        a.shape(spline([(tip[0] - 14, tip[1] + 6, 1), (tip[0] - 10, tip[1] - 12), (tip[0] + 8, tip[1] - 14), (tip[0] + 16 * side, tip[1] + 2, 1),
                        (tip[0] + 2, tip[1] + 2, 1), (tip[0] + 8, tip[1] + 12)], step=3), pal[1][0], pal[1][1], w=2.0)
        for k in (-7, 0, 7):
            fang(a, tip[0] + k, tip[1] + 1, side * 2, 8, 5)
    # The can it outgrew.
    a.shape(spline([(-40, 6, 1), (-46, -30), (-30, -42), (-8, -34, 1), (0, -44, 1), (10, -34, 1), (32, -42), (46, -28), (38, 8, 1), (0, 15)], step=4),
            "#8a8f86", "#5c625e", (-.14, -.06), w=2.6)
    a.shape(spline([(42, -24, 1), (66, -34), (72, -46, 1), (82, -40, 1), (70, -22), (44, -8, 1)], step=3), "#8a8f86", "#5c625e", w=2.0)
    a.stroke([(-34, -16), (-10, -10), (22, -12), (36, -18)], "#3c403c", 3.0)
    a.stroke([(-6, -34), (-12, -16), (-4, -4), (-10, 10)], INK, 2.6)
    # Stem and collar of leaves.
    vine(a, [(0, -30), (-8 + lean * .3, -52), (lean * .8, -70 + lift * .5), (hx, hy + 22)], 24, "#5d7a3a")
    for k, (t, ln) in enumerate(((pi + .35, 66), (-.3, 62), (pi - .45, 48), (.5, 50), (-pi / 2 - 1.1, 40))):
        droop = .5 if pose in ("defeat", "hurt") else 0.0
        leaf(a, lean * .4, -52 + lift * .3, ln, t + (droop if cos(t) > 0 else -droop), GLASS["leaf"][k % 3], w=2.0)
    # Petals behind, then the head, then petals in front.
    for k in range(7):
        t = -pi + k * 2 * pi / 7 + .2
        petal(a, hx, hy, t, (50 + (k % 3) * 9) * spread, 36 + (k % 2) * 8, pal[k % 3], torn=k in (1, 4) or (pose == "hurt" and k % 2 == 0))
    a.shape(oval(hx, hy, 40, 36), "#57223c", "#3c1630", w=2.6)
    if pose == "phase":
        a.glow(hx, hy, 76, 70, "#ffe27c", .7)
    # A lopsided maw with uneven fangs.
    mouth = spline([(hx - 29, hy - 4, 1), (hx - 12, hy - gape * .62), (hx + 6, hy - gape * .42), (hx + 27, hy - 8, 1),
                    (hx + 16, hy + gape * .66), (hx - 4, hy + gape), (hx - 20, hy + gape * .5)], step=3)
    a.shape(mouth, "#1c0a18", w=2.2)
    if gape > 12:
        a.glow(hx - 2, hy + gape * .25, 20, gape * .8, "#c8e050", .65)
        for k, (u, v, d) in enumerate(((-20, -.34, 13), (-7, -.54, 9), (7, -.4, 15), (19, -.3, 8))):
            fang(a, hx + u, hy + gape * v, 2 - k, d, 7)
        for k, (u, v, d) in enumerate(((-15, .66, -9), (-2, .92, -13), (13, .66, -10))):
            fang(a, hx + u, hy + gape * v, 1 - k, d, 7)
    else:
        a.stroke([(hx - 26, hy - 2), (hx - 8, hy + 4), (hx + 2, hy - 3), (hx + 14, hy + 5), (hx + 26, hy - 6)], "#efe4c8", 3.2)
    # Eyes set unevenly above, like seed pits lit from inside.
    shut = pose in ("defeat", "hurt")
    for u, v, r in ((-22, -22, 5.6), (-9, -29, 3.8), (16, -23, 6.6), (27, -13, 3.2)):
        if shut:
            a.stroke([(hx + u - r, hy + v), (hx + u + r, hy + v + 2)], "#d8c860", 2.6)
        else:
            a.glow(hx + u, hy + v, r * 2.6, r * 2.6, "#e8e070", .6)
            a.shape(oval(hx + u, hy + v, r, r * .82), "#f4ec9a", w=1.4)
            a.shape(oval(hx + u + 1, hy + v, r * .22, r * .72), "#2a1420", w=0)
    for k, t in enumerate((pi * .32, pi * .68, pi * .5)):
        petal(a, hx, hy + 14, t, (40 + k * 5) * spread, 28, pal[(k + 1) % 3], torn=k == 1)


def spore_king(a, pose):
    """A tall, gaunt thing wearing its colony: a sagging crown-cap, ribbed stalk body, rooted hands."""
    stem = ("#c4b4b0", "#8a7c88")
    cap = ("#7a3c78", "#521f58")
    under = "#33204a"
    if pose == "defeat":
        stem, cap = ("#9a9094", "#706874"), ("#6a5468", "#4a3a4c")
    lift = {"idle": 0, "idle2": -5, "wind": -16, "strike": 14, "recover": 8, "hurt": 4, "phase": -12, "defeat": 56}[pose]
    lean = {"idle": 0, "idle2": 2, "wind": -9, "strike": 9, "recover": 3, "hurt": -10, "phase": 0, "defeat": 18}[pose]
    arms = {"idle": (58, -44), "idle2": (60, -52), "wind": (54, -132), "strike": (78, -4), "recover": (66, -16),
            "hurt": (40, -74), "phase": (80, -112), "defeat": (56, 8)}[pose]
    # Trailing mycelium skirt.
    for k, x in enumerate((-46, -30, -14, 2, 18, 34, 50)):
        vine(a, [(x * .4, -40 + lift * .4), (x * .8 + lean * .3, -18), (x * 1.15, 2 + (k % 3) * 5)], 9 - abs(k - 3), stem[1])
    a.shape(spline([(-30, -4, 1), (-24 + lean * .4, -52 + lift * .4), (-20 + lean, -96 + lift), (lean, -106 + lift), (20 + lean, -94 + lift),
                    (26 + lean * .4, -50 + lift * .4), (34, -2, 1), (14, -16, 1), (4, 2), (-12, -14, 1)], step=4), stem[0], stem[1], (-.18, -.04), w=2.6)
    for k in range(4):
        y = -76 + lift + k * 13
        a.stroke([(-17 + lean * .7, y - 3), (-4 + lean * .7, y + 4), (8 + lean * .7, y + 2), (19 + lean * .7, y - 6)], stem[1], 3.4)
    a.glow(lean * .7, -54 + lift * .7, 20, 26, CAVE["glow"], .75 if pose in ("wind", "phase") else .35)
    a.shape(spline([(lean * .7 - 7, -70 + lift * .7, 1), (lean * .7 + 8, -62 + lift * .7), (lean * .7 + 3, -40 + lift * .7, 1),
                    (lean * .7 - 6, -52 + lift * .7)], step=3), "#7ce8d4", "#3f9a92", w=1.8)
    # Long arms ending in root claws.
    for side in (-1, 1):
        hx, hy = side * arms[0], arms[1] + (-side * 4 if pose == "idle2" else side * 4)
        vine(a, [(side * 17 + lean, -86 + lift), (side * 46, -70 + lift * .5), (side * (arms[0] + 6), arms[1] - 14), (hx, hy)], 11, stem[1])
        for k, (dx, dy) in enumerate(((-10, 17), (1, 22), (12, 15), (17, 2))):
            vine(a, [(hx, hy), (hx + side * dx * .7, hy + dy * .5), (hx + side * dx, hy + dy)], 4.6 - k * .4, stem[0])
    # Small fungi growing from the shoulders.
    capfungus(a, -26 + lean, -82 + lift, 12, CAVE["cap"][1], CAVE["stem"], -6)
    capfungus(a, 28 + lean, -76 + lift, 9, CAVE["cap"][2], CAVE["stem"], 5)
    # The head: a narrow mask under the great cap.
    hx, hy = lean * 1.3, -116 + lift
    a.shape(spline([(hx - 19, hy - 14), (hx - 17, hy + 12), (hx - 6, hy + 26, 1), (hx + 2, hy + 19, 1), (hx + 9, hy + 27, 1),
                    (hx + 19, hy + 8), (hx + 18, hy - 16)], step=3), stem[0], stem[1], (-.2, -.1), w=2.4)
    for u, r in ((-9, 5.6), (9, 4.4)):
        if pose in ("defeat", "hurt"):
            a.stroke([(hx + u - 5, hy - 1), (hx + u + 5, hy + 2)], under, 3.0)
        else:
            a.shape(spline([(hx + u - r, hy - 4), (hx + u + r, hy - 2 - (2 if u > 0 else -1)), (hx + u + r * .4, hy + 5),
                            (hx + u - r * .7, hy + 3)], step=2), under, w=0)
            a.glow(hx + u, hy, r * 2.4, r * 2.2, CAVE["glow"], .85)
            a.shape(oval(hx + u, hy, 2.2, 2.6), "#e8fff8", w=0)
    a.stroke([(hx - 9, hy + 13), (hx - 3, hy + 16), (hx + 2, hy + 12), (hx + 7, hy + 16), (hx + 11, hy + 12)], under, 2.6)
    # The sagging crown, ragged along its rim, with tall spines of dead stalk.
    top = hy - 16
    tilt = lean * .8
    for x, h in ((-40, 30), (-14, 46), (12, 36), (36, 26)):
        rise = h * (1.25 if pose in ("phase", "wind") else (.6 if pose == "defeat" else 1.0))
        a.shape(spline([(hx + x - 7, top - 18, 1), (hx + x + tilt * .4 - 2, top - 18 - rise * .6),
                        (hx + x + tilt + (x * .12), top - 20 - rise, 1), (hx + x + 7, top - 17, 1)], step=3), "#d8c8b8", "#9c8c88", w=1.8)
        a.shape(oval(hx + x + tilt + x * .12, top - 21 - rise, 4.4, 4), CAVE["glow"], w=1.4)
    a.shape(spline([(hx - 74, top + 14, 1), (hx - 58, top - 16), (hx - 20, top - 34), (hx + 24, top - 32), (hx + 60, top - 14),
                    (hx + 78, top + 18, 1), (hx + 58, top + 4, 1), (hx + 44, top + 20, 1), (hx + 28, top + 3), (hx + 8, top + 15, 1),
                    (hx - 12, top + 2), (hx - 30, top + 18, 1), (hx - 44, top + 2), (hx - 60, top + 14, 1)], step=4), cap[0], cap[1], (-.07, -.14), w=2.8)
    for x, y, rx, ry in ((-44, -8, 10, 6), (-14, -22, 13, 8), (20, -18, 8, 6), (46, -4, 11, 6), (2, -6, 5, 4)):
        a.shape(oval(hx + x, top + y, rx, ry, turn=x), "#aef4e4" if pose == "phase" else "#c8a8c4", "#96749a", w=1.2)
    for x in (-52, -22, 16, 50):
        a.stroke([(hx + x, top + 8), (hx + x * .7, top - 4)], under, 2.4)


def build(out):
    for name, draw in (("bloom", mother_bloom), ("king", spore_king)):
        for pose in POSES:
            framed(out, f"{name}_{pose}", lambda a: draw(a, pose), BOX)
    return len(POSES) * 2
