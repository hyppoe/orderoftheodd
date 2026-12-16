"""The City of Nowhere: one layout drives the painted ground, the placed scenery, the
collision the game loads, the map chart and a preview picture. Coordinates are world
pixels with the fountain near (0, 0); north is negative y.
    python art_source/nowhere.py
"""
import json
from math import cos, hypot, pi, sin
from random import Random

from nowhere_kit import (Pen, ROOT, spline, hew, oval, stones, lantern, vine, shrub, beam, INK, LEAF, PINE, STONE, WOOD, GOLD)
import nowhere_props as props

BOUNDS = (-2420, -1920, 4840, 3600)
CHUNK = 512

# The island's rim, clockwise from the west.
OUTLINE = [(-2170, -820), (-2080, -1040), (-1830, -1170), (-1640, -1470), (-1280, -1610), (-930, -1570), (-640, -1360), (-420, -1290), (-160, -1310),
           (250, -1300), (600, -1270), (880, -1420), (1180, -1580), (1700, -1590), (2010, -1390), (2070, -980), (1930, -760), (2140, -470), (2240, -40),
           (2250, 330), (2160, 640), (2070, 900), (1760, 1080), (1240, 1070), (820, 1210), (520, 1400), (150, 1440), (-100, 1220), (-520, 1110),
           (-1100, 1140), (-1520, 1010), (-1960, 870), (-2170, 610), (-2230, 160), (-2070, -150), (-2200, -470)]

STREAMS = [
    [(-810, -1660), (-930, -1420), (-1010, -1230), (-1130, -910), (-1070, -620), (-1100, -420), (-1140, -250), (-1190, -40), (-1345, 135), (-1500, 165), (-1700, 200), (-2000, 190), (-2290, 250)],
    [(960, -1570), (1070, -1260), (1025, -940), (1075, -700), (1190, -400), (1140, -120), (1150, 70), (1185, 190), (1155, 320), (1300, 440), (1545, 462), (1800, 475), (2040, 465), (2320, 500)],
]
STREAM_HALF = 44

PLAZA = (0, 40, 420, 275)
# Roads: half-width, then the way they wander.
PATHS = [
    (78, [(0, -180), (8, -340), (-4, -470), (-10, -640), (0, -780), (0, -885)]),
    (46, [(-590, -780), (-310, -752), (0, -765), (350, -716), (640, -610), (770, -590)]),
    (42, [(770, -590), (900, -660), (1072, -700), (1210, -760), (1330, -880), (1360, -960), (1440, -1030), (1500, -1070)]),
    (38, [(-590, -780), (-830, -800), (-1000, -880), (-1135, -905), (-1250, -930), (-1330, -1030), (-1350, -1150), (-1360, -1170)]),
    (36, [(-620, -790), (-740, -930), (-775, -1060), (-760, -1180)]),
    (30, [(-300, -755), (-335, -900), (-350, -1020), (-360, -1105)]),
    (46, [(-320, -140), (-590, -350), (-590, -560), (-580, -780)]),
    (46, [(330, -150), (555, -340), (580, -500), (610, -600)]),
    (54, [(-380, 40), (-640, 50), (-720, 0), (-900, -20), (-1060, -48), (-1185, -50), (-1360, -10), (-1470, 10), (-1560, -30)]),
    (38, [(-1380, -5), (-1600, -150), (-1800, -300), (-1890, -380), (-1820, -480), (-1760, -540)]),
    (38, [(-1470, 20), (-1500, 90), (-1500, 165), (-1500, 260), (-1500, 380)]),
    (42, [(-280, 230), (-540, 310), (-800, 390), (-920, 430), (-1140, 480)]),
    (58, [(390, 40), (700, 20), (880, 45), (1030, 58), (1150, 62), (1300, 84), (1450, 80)]),
    (44, [(1450, 90), (1640, 150), (1850, 240), (2000, 300), (2130, 300)]),
    (38, [(1500, 120), (1540, 250), (1545, 380), (1545, 462), (1570, 560), (1640, 700), (1665, 750)]),
    (38, [(330, 200), (620, 300), (870, 390), (900, 540), (880, 690), (760, 720), (630, 690)]),
    (66, [(300, 1400), (300, 1230), (250, 1050), (150, 880), (70, 700), (20, 500), (10, 390), (0, 260)]),
    (40, [(100, 800), (-60, 860), (-260, 870), (-420, 830), (-540, 800)]),
    (40, [(150, 830), (340, 760), (520, 700), (620, 680)]),
]

# Retaining walls: y, x0, x1, stair openings.
TERRACES = [
    (-470, -960, 940, [(-96, 96), (-655, -525), (515, 645)]),
    (390, -960, 1000, [(-92, 112), (-880, -725), (815, 945)]),
    (-1040, -1730, -1100, [(-1420, -1270)]),
    (-960, 1230, 1960, [(1290, 1440)]),
]
WALL_DROP = 54

# Footbridges: kind, x, y.
BRIDGES = [("bridge_h", -1185, -50), ("bridge_h", -1135, -905), ("bridge_v", -1500, 170), ("bridge_h", 1072, -700), ("bridge_h", 1150, 62), ("bridge_v", 1545, 462)]
# Crossings only some bodies can use: the city's water is otherwise closed.
CROSSINGS = [("gap", 1110, -440, 160, 74), ("shallow", -1160, -468, 118, 62)]

YARD = (-1890, 330, 760, 390)   # training ground x, y, w, h

# name, x, y, footprint half-widths (left, right), door offset
LANDMARKS = {
    "home": (-520, 770, 130, 140, -38), "odd_shop": (-1560, -60, 136, 150, -86), "workshop": (-740, -40, 142, 158, -18),
    "town_hall": (630, 640, 198, 212, -3), "clocktower": (0, -900, 170, 174, 0), "archive": (-570, -850, 118, 156, -42),
    "laboratory": (1505, -1105, 186, 186, -8), "inn": (780, -640, 172, 180, -4), "wardrobe": (700, -55, 100, 116, 46),
    "curiosity_shop": (1430, 30, 124, 138, -52), "observatory": (-1350, -1195, 130, 130, -16), "forgotten_well": (-1760, -600, 140, 150, 0),
    "locked_house": (1690, 720, 114, 132, -26), "lost_doorway": (-135, 540, 44, 44, 0),
}

HOUSES = [
    ("house_porch", -300, -575, 0), ("house_narrow", 300, -585, 0), ("house_tall", 390, -900, 0), ("house_bay", 610, -910, 1),
    ("house_round", -860, -620, 0), ("house_tower", 250, -1090, 0), ("house_wide", 620, -1110, 0), ("house_shed", -1020, -720, 0),
    ("house_arch", 920, -290, 0), ("house_porch", 1400, -460, 1), ("house_wide", 1620, -300, 1), ("house_narrow", 1900, -330, 0),
    ("house_tall", 1880, 90, 1), ("house_round", 900, 250, 1), ("house_turret", -600, 250, 0), ("house_green", -870, -255, 0),
    ("house_turret", 1340, -230, 1), ("house_boarded", -1930, -790, 0), ("house_shed", -1930, -110, 1), ("house_boarded", 1780, -720, 1),
    ("house_wide", -930, 910, 1), ("house_porch", -260, 1040, 0), ("house_narrow", 560, 1010, 1), ("house_boarded", 920, 940, 0),
    ("house_bay", 1230, 900, 0), ("house_shed", -1060, 790, 0),
]
# Half width of each house's footprint.
HOUSE_HALF = {"house_narrow": 50, "house_wide": 100, "house_turret": 82, "house_tall": 60, "house_boarded": 74, "house_round": 56,
              "house_porch": 80, "house_shed": 58, "house_bay": 80, "house_tower": 36, "house_arch": 100, "house_green": 74}

TREES = {
    "pine_a": [(-2040, -900), (-1960, -1000), (-1760, -1190), (-1640, -1330), (-1520, -1500), (-1120, -1530), (-1030, -1440), (-640, -1300), (500, -1220),
               (840, -1290), (1210, -1500), (1330, -1470), (1900, -1350), (1990, -1180), (1880, -860), (2040, -430), (2150, -120), (2080, 620), (1960, 850),
               (-2100, 560), (-1980, 780), (-2120, -430), (-190, -1240), (180, -1220), (-2000, -620), (1800, 1000), (-1200, -1540), (760, -1150)],
    "pine_b": [(-2080, -980), (-1890, -1070), (-1700, -1250), (-1160, -1440), (-560, -1290), (450, -1150), (930, -1350), (1420, -1510), (1600, -1520),
               (1980, -1040), (2000, -600), (2160, 40), (2180, 560), (1620, 1030), (-2150, 440), (-2140, -300), (-120, -1180), (300, -1250), (-1640, -1180),
               (870, -900), (-1500, -1420), (-960, -1330), (2000, -250)],
    "cypress": [(-190, -330), (200, -335), (-520, -930), (-760, 300), (470, -930), (-330, -840), (460, 560), (820, 560), (-1590, -1180), (-1120, -1170),
                (1260, -1080), (1760, -1100), (-230, 700), (120, 620)],
    "tree_green": [(-930, 580), (1080, 500), (1660, 990), (-1760, 910), (-1330, 850), (-460, -560), (740, -370), (1280, -330), (1760, -470), (-1780, 100), (-1000, 300), (-780, 690), (-1060, 990), (460, 1180), (-20, 1130),
                   (1420, 960), (1060, 790), (1310, 660), (-1720, -760), (740, 860), (-430, 180)],
    "tree_blossom": [(-1020, 640), (1180, 600), (-1540, -470), (-690, 560), (-330, 620), (340, -190), (-380, -350), (1520, -550), (880, -420), (-1380, -310), (1900, 640), (240, 690), (-640, 950)],
    "tree_autumn": [(1980, -150), (1620, -640), (-1880, 250), (-1180, 760), (1500, 760), (100, 1000), (930, -1100), (-1970, -350), (1350, 300), (-940, -370)],
    "tree_plum": [(-1700, -940), (-1440, -700), (1740, -870), (-850, -1150), (1280, -1250), (-1560, 850), (1760, 420), (460, 440), (-2000, -780)],
    "tree_bare": [(1540, 640), (1860, 830), (-1620, -780), (-1990, -500)],
}

# name, x, y, solid width (0 for none)
PROPS = [
    ("banner_a", -330, -150, 14), ("banner_b", 330, -155, 14), ("banner_b", -320, 250, 14), ("banner_a", 320, 250, 14),
    ("banner_a", -116, -485, 14), ("banner_b", 116, -485, 14), ("banner_a", -104, -860, 14), ("banner_b", 110, -860, 14),
    ("bench", -240, -185, 62), ("bench", 245, -190, 62), ("bench", -250, 270, 62), ("bench", 930, -30, 62), ("bench", 200, 1100, 62),
    ("stall_a", -340, -40, 108), ("stall_b", 355, -60, 108), ("cart", 320, 190, 66), ("barrels", -420, 150, 46), ("crates", 410, 150, 50),
    ("stall_b", 1270, -10, 108), ("barrels", 1010, -90, 46), ("cart", -950, 90, 66), ("crates", -900, -110, 50), ("barrels", -590, -90, 46),
    ("clothesline", 1700, -180, 0), ("clothesline", -760, 960, 0), ("garden", -700, 800, 104), ("garden", -330, 920, 104), ("garden", -760, 880, 104),
    ("mailbox", -430, 780, 12), ("mailbox", -200, 1045, 12), ("signpost", 120, 480, 16), ("signpost", -1060, 30, 16), ("signpost", 960, 130, 16),
    ("signpost", -640, -730, 16), ("signpost", -1700, 620, 16), ("rack", -1780, 390, 68), ("target", -1760, 660, 42), ("target", -1610, 690, 42),
    ("target", -1420, 680, 42), ("target", -1250, 670, 42), ("rack", -1220, 390, 68), ("training_arch", -1500, 344, 0),
    ("column", -330, 470, 34), ("broken_arch", 1860, -610, 0), ("column", -1900, -910, 34), ("column", 250, -1180, 34), ("broken_arch", -2050, 30, 0),
    ("tally_stone", 1540, 810, 40), ("plaque", 300, -790, 46), ("eye_stone", -1620, -520, 50), ("column", 1160, 620, 34),
    ("pillar", 214, 1400, 26), ("pillar", 392, 1396, 26), ("root_mouth", -360, -1125, 0), ("gate_woods", -760, -1195, 0), ("gate_dust", 2130, 300, 0),
    ("windmill", -880, -330, 90), ("garden", 1080, 750, 104), ("garden", 1190, 770, 104), ("bench", 1070, 620, 62), ("cart", -1900, 150, 66),
    ("crates", -1720, 40, 50), ("barrels", -1850, -20, 46), ("bench", -930, 690, 62), ("crates", -1010, 420, 50), ("barrels", 1800, -230, 46),
    ("clothesline", 1100, 880, 0), ("stall_a", -1330, -120, 108), ("bench", 1640, -520, 62), ("column", 1760, -620, 34),
]
LAMPS = [(-96, -200), (100, -330), (-90, -600), (92, -620), (-180, -790), (190, -800), (-470, -730), (560, -690), (-520, -250), (500, -250),
         (-520, 100), (520, 100), (-900, -90), (-1310, -95), (-1420, 90), (-1690, -110), (-1830, -430), (-1590, 290), (-1400, 290), (-1100, 420),
         (-540, 380), (90, 330), (-60, 460), (110, 560), (30, 830), (340, 950), (210, 1220), (390, 1270), (-300, 800), (420, 640), (820, 640),
         (980, 120), (1300, -10), (1640, 90), (1900, 330), (1620, 560), (960, -620), (1220, -830), (-960, -830), (-1420, -920), (-690, -1010), (830, 330)]
FLOWERS = [(-560, 800), (-470, 802), (-600, 760), (-640, 700), (470, 660), (800, 665), (-200, -30), (200, -30), (-130, 300), (135, 300), (-1330, 40),
           (-1800, -40), (-840, 60), (640, 60), (-650, -880), (-420, -860), (-1480, -1190), (-1210, -1200), (1330, -1100), (1680, -1095), (950, -650),
           (1310, 60), (560, 80), (-90, 1180), (-440, 960), (1130, 940), (-1010, 830), (1780, 760), (-260, -780), (250, -780)]

# Smoke rises from these chimney mouths.
SMOKE = [(-428, 500), (-1668, -302), (-836, -364), (668, -926), (884, -928)]


def smooth_line(points, step=14.0):
    return spline(points, False, step=step)


def near_line(x, y, line, reach):
    for (x1, y1), (x2, y2) in zip(line, line[1:]):
        dx, dy = x2 - x1, y2 - y1
        u = max(0.0, min(1.0, ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy or 1)))
        if hypot(x - x1 - dx * u, y - y1 - dy * u) < reach:
            return True
    return False


def inside(x, y, poly):
    hit = False
    for (ax, ay), (bx, by) in zip(poly, poly[1:] + poly[:1]):
        if (ay > y) != (by > y) and x < ax + (y - ay) * (bx - ax) / (by - ay):
            hit = not hit
    return hit


def banks(line, half, phase=0.0):
    left, right, run = [], [], 0.0
    for i, (x, y) in enumerate(line):
        a, b = line[max(0, i - 1)], line[min(len(line) - 1, i + 1)]
        tx, ty = b[0] - a[0], b[1] - a[1]
        size = hypot(tx, ty) or 1.0
        nx, ny = -ty / size, tx / size
        if i:
            run += hypot(x - line[i - 1][0], y - line[i - 1][1])
        wl = half * (1 + .1 * sin(run / 71 + phase) + .06 * sin(run / 29 + phase * 3))
        wr = half * (1 + .1 * sin(run / 63 + phase * 2 + 2) + .06 * sin(run / 33 + phase))
        left.append((x + nx * wl, y + ny * wl))
        right.append((x - nx * wr, y - ny * wr))
    return left, right


class Painter:
    """Ground drawn as many small pieces, so it can be cut into tiles."""

    def __init__(self):
        self.items = []

    def add(self, draw):
        pen = Pen()
        draw(pen)
        if pen.parts:
            self.items.append((tuple(pen.box), pen.body()))

    def whole(self):
        return "".join(body for _, body in self.items)

    def tiles(self, folder):
        folder.mkdir(parents=True, exist_ok=True)
        for old in folder.glob("*.svg"):
            old.unlink()
        x0, y0, w, h = BOUNDS
        made = []
        for j in range((h + CHUNK - 1) // CHUNK):
            for i in range((w + CHUNK - 1) // CHUNK):
                left, top = x0 + i * CHUNK, y0 + j * CHUNK
                body = "".join(text for box, text in self.items if box[2] > left and box[0] < left + CHUNK and box[3] > top and box[1] < top + CHUNK)
                if not body:
                    continue
                name = f"g_{i}_{j}"
                (folder / f"{name}.svg").write_text(
                    f'<svg xmlns="http://www.w3.org/2000/svg" width="{CHUNK*2}" height="{CHUNK*2}" viewBox="{left} {top} {CHUNK} {CHUNK}">{body}</svg>\n',
                    encoding="utf-8", newline="\n")
                made.append([name, left, top])
        return made


# ------------------------------------------------------------------ painting
STONE_TONES = ("#c3a193", "#b79489", "#cbab9a", "#ad8d88", "#c6a69c", "#bb9b97")


def flag_stone(a, x, y, rx, ry, k, turn):
    form = ([(-1, -.6), (-.1, -1), (1, -.7), (.9, .65), (-.05, .9), (-.95, .6)], [(-.95, -.75), (.55, -.95), (1.05, -.15), (.7, .85), (-.8, .8), (-1.05, .05)],
            [(-.8, -.9), (.9, -.65), (.95, .8), (-.1, 1), (-1, .5)], [(-1, -.35), (-.35, -.95), (.8, -.85), (1.05, .4), (.2, .95), (-.85, .75)])[k % 4]
    c, s = cos(turn), sin(turn)
    pts = [(x + c * u * rx - s * v * ry, y + s * u * rx + c * v * ry) for u, v in form]
    shape = hew(pts, 1.2, 7)
    a.fill([(px + 1.4, py + 2.2) for px, py in shape], "#6c4a56", .55)
    a.fill(shape, STONE_TONES[k % len(STONE_TONES)])
    a.stroke([pts[0], pts[1], pts[2]], "#e2c8b8", 1.3, .1, .1, opacity=.75)


def tuft_mark(a, x, y, s, k):
    colour = ("#5d6346", "#666b49", "#8f925f")[k % 3]
    lean = (-.3, .25, -.1, .4)[k % 4]
    a.stroke([(x - s * .8, y - s * .8), (x - s * .25, y), ], colour, 2.0, .9, .2, straight=True)
    a.stroke([(x, y), (x + s * lean, y - s * 1.35)], colour, 2.2, .9, .2, straight=True)
    a.stroke([(x + s * .25, y), (x + s * .95, y - s * .72)], colour, 2.0, .9, .2, straight=True)


def paint_ground():
    p = Painter()
    rng = Random(7)
    rim = spline(OUTLINE, step=22)

    # The rock the city stands on, then its strata.
    p.add(lambda a: a.shape([(x, y + 235) for x, y in rim], "#4a2f48", w=3))
    p.add(lambda a: a.fill([(x, y + 186) for x, y in rim], "#5b3b52"))
    p.add(lambda a: a.fill([(x, y + 120) for x, y in rim], "#6b4658"))
    p.add(lambda a: a.fill([(x, y + 58) for x, y in rim], "#7d5560"))
    for i in range(0, len(rim), 2):
        x, y = rim[i]
        nx, ny = rim[(i + 3) % len(rim)]
        if nx - x > -4:      # only the faces we can see point south
            continue
        k = i // 2

        def face(a, x=x, y=y, k=k):
            tall = 70 + (k * 37) % 130
            a.stroke([(x, y + 8), (x - 4 + k % 9, y + tall * .5), (x + 2, y + tall)], "#3a2440", 3.4, .8, .1)
            a.stroke([(x + 6, y + 10), (x + 3 + k % 7, y + tall * .42)], "#96707a", 2.0, .3, .1)
            if k % 3 == 0:
                a.shape(hew([(x - 24, y + tall * .7), (x - 2, y + tall * .62), (x + 8, y + tall * .84), (x - 18, y + tall * .94)], 2), "#7a5262", "#5b3b52", w=1.1)
            if k % 4 == 1:
                vine(a, [(x, y + 2), (x - 7, y + 26), (x + 3, y + 50), (x - 4, y + 74 + k % 30)], PINE, 6)
        p.add(face)

    # Grass, in broad soft patches.
    p.add(lambda a: a.shape(rim, "#77775a", w=3.2))
    p.add(lambda a: a.within(rim, lambda: [a.fill(oval(x, y, rx, ry, turn=t), c, o) for x, y, rx, ry, c, o, t in
                                             [(rng.randint(-2200, 2200), rng.randint(-1550, 1350), rng.randint(130, 330), rng.randint(80, 190),
                                               ("#85845f", "#666a52", "#8a7a64", "#6d6d5c")[n % 4], .55, n * .7) for n in range(120)]]))
    for n in range(1500):
        x, y = rng.uniform(-2200, 2250), rng.uniform(-1600, 1430)
        if not inside(x, y, rim) or not inside(x, y - 14, rim):
            continue
        size = 4.5 + n % 4
        p.add(lambda a: [tuft_mark(a, x + d * 9, y + (d % 2) * 5, size, n + d) for d in range(2 + n % 3)])
    for n in range(420):
        x, y = rng.uniform(-2200, 2250), rng.uniform(-1600, 1430)
        if inside(x, y, rim):
            if n % 3 == 0:
                p.add(lambda a: [a.fill(oval(x + d * 11, y + (d * 7) % 13, 2.6, 2.1), ("#d9a0b0", "#e8d2a0", "#c4b0e0")[n % 9 // 3]) for d in range(4)])
            elif n % 3 == 1:
                p.add(lambda a: a.shape(oval(x, y, 5 + n % 6, 3 + n % 3), "#a18e96", "#806b7a", w=1.0))

    # The training ground: raked earth inside the fence.
    yx, yy, yw, yh = YARD
    floor = hew([(yx + 26, yy + 24), (yx + yw - 30, yy + 16), (yx + yw - 14, yy + yh - 30), (yx + 40, yy + yh - 18)], 14, 30)
    p.add(lambda a: a.shape(spline(floor, step=40), "#9a7c66", ink="#6c5448", w=2.0))
    p.add(lambda a: a.fill(oval(yx + yw * .5, yy + yh * .52, yw * .34, yh * .3), "#ad8f74", .6))
    for n in range(46):
        x, y = rng.uniform(yx + 60, yx + yw - 90), rng.uniform(yy + 50, yy + yh - 60)
        p.add(lambda a: a.stroke([(x, y), (x + 16 + n % 14, y - 3), (x + 34 + n % 20, y + 1)], "#7c6052", 2.0, .1, .1, opacity=.75))
    for rx, ry, r in ((yx + 230, yy + 230, 52), (yx + 520, yy + 190, 40)):
        p.add(lambda a: a.stroke([(rx - r, ry), (rx - r * .4, ry - r * .42), (rx + r * .5, ry - r * .4), (rx + r, ry + 4), (rx + r * .4, ry + r * .44), (rx - r * .5, ry + r * .4), (rx - r, ry)], "#e8d8c0", 3.0, .6, .3, opacity=.7))

    # Meadows: drifts of long grass and petals where no road goes.
    for mx, my in ((-930, 640), (-1010, 560), (1020, 540), (1120, 680), (1680, 940), (-1700, 880), (-1500, -420), (-1950, -260), (1750, -40), (420, 880), (-200, 1020),
                   (940, -470), (-750, -1050), (150, -1180), (1900, -560), (-1350, 850), (330, -860), (-260, -900), (1300, 560), (-380, 160)):
        p.add(lambda a: a.fill(oval(mx, my, 110, 56, turn=mx * .01), "#8c8c60", .5))
        for n in range(34):
            x, y = mx + rng.gauss(0, 52), my + rng.gauss(0, 24)
            if n % 3:
                p.add(lambda a: tuft_mark(a, x, y, 7 + n % 4, n))
            else:
                p.add(lambda a: [a.stroke([(x, y), (x + 1, y - 9)], "#565c42", 1.6), a.shape(oval(x + 1, y - 10, 3.4, 3), ("#dc9ab0", "#f0d490", "#c8b4ea")[(int(mx) + n // 9) % 3], w=.7)])

    # Water, under the roads so bridges and roads sit over it.
    lines = [smooth_line(s) for s in STREAMS]
    for n, line in enumerate(lines):
        for grow, colour in ((17, "#4c3a50"), (12, "#9c8494"), (3, "#5c4660"), (0, "#57839c")):
            left, right = banks(line, STREAM_HALF + grow, n * 2.0)
            p.add(lambda a: a.fill(left + right[::-1], colour))
        left, right = banks(line, STREAM_HALF * .55, n * 2.0 + 1)
        p.add(lambda a: a.fill(left + right[::-1], "#6f9db0", .8))
        for i in range(2, len(line) - 6, 5):
            x, y = line[i]
            x2, y2 = line[i + 4]
            off = (-18, 12, -4, 22)[i % 4]
            p.add(lambda a: a.stroke([(x + off, y), ((x + x2) * .5 + off + 3, (y + y2) * .5), (x2 + off, y2)], "#c2e2ea", 2.4, .1, .1, opacity=.75))
        left, right = banks(line, STREAM_HALF + 9, n * 2.0)
        for i in range(1, len(line) - 1, 3):
            for side in (left, right):
                x, y = side[i]
                k = i + n
                p.add(lambda a: a.shape(oval(x, y, 9 + k % 7, 6 + k % 4, turn=k), ("#a48e9e", "#b39ca6", "#8e7890")[k % 3], "#735e78", w=1.0))

    # Where each stream wells up: tumbled rock round its head.
    for hx, hy in ((-860, -1540), (985, -1500)):
        for dx, dy, rx, ry in ((-78, -6, 44, 36), (-52, -44, 40, 34), (60, -30, 46, 40), (86, 14, 36, 28), (0, -66, 52, 34), (-96, 34, 30, 22), (100, 46, 24, 18)):
            p.add(lambda a: a.shape(spline([(hx + dx - rx, hy + dy + ry * .5), (hx + dx - rx * .7, hy + dy - ry * .6), (hx + dx, hy + dy - ry), (hx + dx + rx * .8, hy + dy - ry * .5),
                                             (hx + dx + rx, hy + dy + ry * .4), (hx + dx + rx * .2, hy + dy + ry * .8), (hx + dx - rx * .6, hy + dy + ry * .85)], step=6),
                                     "#8c7084", "#66506a", (-.12, -.16), w=1.8))
            p.add(lambda a: a.stroke([(hx + dx - rx * .5, hy + dy - ry * .2), (hx + dx - rx * .1, hy + dy - ry * .55), (hx + dx + rx * .3, hy + dy - ry * .4)], "#b79cac", 2.2))
        p.add(lambda a: vine(a, [(hx - 60, hy - 50), (hx - 70, hy - 20), (hx - 58, hy + 10), (hx - 66, hy + 34)], PINE, 7))

    # Roads: a soft bed first, then fitted stones.
    roads = [(half, smooth_line(path)) for half, path in PATHS]
    for half, line in roads:
        for grow, colour, seed in ((13, "#6c6450", 1.0), (5, "#8d7268", 2.0)):
            left, right = banks(line, half + grow, seed)
            p.add(lambda a: a.fill(left + right[::-1], colour, .92))
    for half, line in roads:
        left, right = banks(line, half - 2, 3.0)
        p.add(lambda a: a.fill(left + right[::-1], "#a9877e"))
    px, py, prx, pry = PLAZA
    plaza = oval(px, py, prx, pry, (1.0, .97, 1.03, .96, 1.02, .98, 1.04, .97, 1.01, .95, 1.03, .98))
    p.add(lambda a: a.shape(oval(px, py, prx + 24, pry + 20), "#8a6a72", "#6c5060", w=2.0))
    p.add(lambda a: a.shape(plaza, "#b0908c", w=1.4))
    k = 0
    for half, line in roads:
        run = 0.0
        next_at = 6.0
        for i in range(1, len(line)):
            (x1, y1), (x2, y2) = line[i - 1], line[i]
            seg = hypot(x2 - x1, y2 - y1)
            while next_at <= run + seg:
                u = (next_at - run) / (seg or 1)
                x, y = x1 + (x2 - x1) * u, y1 + (y2 - y1) * u
                nx, ny = -(y2 - y1) / (seg or 1), (x2 - x1) / (seg or 1)
                turn = (y2 - y1) / (seg or 1) * (.0 if abs(x2 - x1) > abs(y2 - y1) else 0)
                across = -half + 13 + (k % 3) * 4
                while across < half - 8:
                    sx, sy = x + nx * across, y + ny * across
                    if ((sx - px) / prx) ** 2 + ((sy - py) / pry) ** 2 > 1.05 and inside(sx, sy, rim):
                        kk = k
                        p.add(lambda a: flag_stone(a, sx, sy, 10 + kk % 5, 7.5 + kk % 3, kk, turn + (kk % 5 - 2) * .11))
                    across += 25 + (k % 4) * 3
                    k += 1
                next_at += 21
            run += seg
    # The plaza is laid in rings round the fountain.
    for ring in range(1, 8):
        r = .14 + ring * .118
        count = int(10 + ring * 9)
        for i in range(count):
            t = i * 2 * pi / count + ring * .37
            sx, sy = px + cos(t) * prx * r, py + sin(t) * pry * r
            kk = ring * 5 + i
            p.add(lambda a: flag_stone(a, sx, sy, min(24, prx * r * pi / count * .9), 11 + kk % 4, kk, t + pi / 2))
    p.add(lambda a: [a.stroke([(px + cos(i * pi / 24) * prx * .93, py + sin(i * pi / 24) * pry * .93) for i in range(j, j + 11)], "#7c5a66", 3.0, .5, .5, opacity=.8) for j in (2, 16, 27, 39)])

    # Terraces: a wall face, its cap stones, and steps in the openings.
    for y, x0, x1, gaps in TERRACES:
        cuts = [x0] + [v for gap in gaps for v in gap] + [x1]
        cuts = [x0] + sorted(v for gap in gaps for v in gap) + [x1]
        for a0, a1 in zip(cuts[0::2], cuts[1::2]):
            if a1 - a0 < 20:
                continue
            p.add(lambda a: a.fill(hew([(a0, y + WALL_DROP - 4), (a1, y + WALL_DROP - 6), (a1 - 8, y + WALL_DROP + 34), (a0 - 14, y + WALL_DROP + 30)], 4), "#3a2440", .26))
            p.add(lambda a: a.shape(hew([(a0, y), (a1, y - 2), (a1 + 2, y + WALL_DROP), (a0 - 2, y + WALL_DROP + 2)], 3), "#806072", "#63485e", (0, -.12), w=1.8))
            for row, (dy, tall) in enumerate(((14, 17), (33, 19))):
                x = a0 + 4 + row * 13
                i = int(a0) % 5 + row
                while x < a1 - 14:
                    wide = min((26, 34, 22, 40, 30)[i % 5], a1 - x - 3)
                    sx, sw, ii = x, wide, i
                    p.add(lambda a: a.shape(hew([(sx, y + dy), (sx + sw - 3, y + dy - 1), (sx + sw - 4, y + dy + tall), (sx + 1, y + dy + tall + 1)], 1.6, 7),
                                              ("#9c7c8c", "#8d6e80", "#a88a94")[ii % 3], "#6e5268", (-.04, -.16), w=.9))
                    x += wide
                    i += 1
            p.add(lambda a: a.shape(hew([(a0 - 6, y - 9), (a1 + 6, y - 11), (a1 + 4, y + 9), (a0 - 4, y + 11)], 2), "#c4aab0", "#9a808e", (0, -.3), w=1.5))
            for n, x in enumerate(range(int(a0) + 30, int(a1) - 20, 74)):
                if n % 3 != 2:
                    p.add(lambda a: vine(a, [(x, y + 2), (x - 6, y + 20), (x + 2, y + 34), (x - 3, y + 44)], LEAF, 5))
            for x in (a0 + 4, a1 - 4):
                p.add(lambda a: [a.shape(hew([(x - 11, y + WALL_DROP + 6), (x - 10, y - 22), (x + 10, y - 23), (x + 11, y + WALL_DROP + 5)], 1.4), "#b09aa6", "#877084", (-.2, -.03), w=1.4),
                                   a.shape(oval(x, y - 28, 8, 7), "#c4aab0", "#9a808e")])
        for g0, g1 in gaps:
            p.add(lambda a: a.shape(hew([(g0 + 4, y - 8), (g1 - 4, y - 10), (g1 + 8, y + WALL_DROP + 8), (g0 - 8, y + WALL_DROP + 9)], 2), "#8a6c78", w=1.6))
            for i in range(6):
                sy = y - 6 + i * 11.6
                spread = i * 1.8
                p.add(lambda a: a.shape(hew([(g0 + 8 - spread, sy), (g1 - 8 + spread, sy - 1.5), (g1 - 7 + spread, sy + 8), (g0 + 7 - spread, sy + 9)], 1.4),
                                          ("#c9aca8", "#bfa0a0")[i % 2], "#9a7e88", (-.01, -.3), w=1.0))

    # A balustrade along the rim, broken where it has fallen or where a road leaves.
    post = 0
    for i in range(0, len(rim), 3):
        x, y = rim[i]
        post += 1
        if post % 11 in (7, 8) or any(near_line(x, y, line, half + 46) for half, line in roads) or any(near_line(x, y, line, 96) for line in lines):
            continue
        j = (i + 3) % len(rim)
        nx, ny = rim[j]
        fallen = post % 11 in (6, 9)

        def rail(a, x=x, y=y, nx=nx, ny=ny, fallen=fallen):
            ix, iy = x, y + 12
            jx, jy = nx, ny + 12
            if not fallen:
                a.stroke([(ix, iy - 19), ((ix + jx) * .5, (iy + jy) * .5 - 18), (jx, jy - 19)], "#3b2435", 8, .9, .9)
                a.stroke([(ix, iy - 19), ((ix + jx) * .5, (iy + jy) * .5 - 18), (jx, jy - 19)], "#b49ca8", 5, .9, .9)
            h = 26 if post % 4 else 34
            if fallen:
                h = 13
            a.shape(hew([(ix - 6, iy), (ix - 5, iy - h), (ix + 5, iy - h - 1), (ix + 6, iy)], 1), "#a68e9e", "#80687c", (-.2, -.03), w=1.3)
            if post % 4 == 0 and not fallen:
                lantern(a, ix, iy - h - 12, .75)
        p.add(rail)

    return p


def paint_bridges(p):
    for kind, x, y in BRIDGES:
        def bridge(a, kind=kind, x=x, y=y):
            a.parts.append(f'<g transform="translate({x} {y})">')
            inner = Pen()
            props.PROPS[kind](inner)
            a.parts.append(inner.body() + "</g>")
            x0, y0, x1, y1 = inner.box
            a.see([(x + x0, y + y0), (x + x1, y + y1)])
        p.add(bridge)
    for kind, x, y, w, h in CROSSINGS:
        if kind == "gap":
            def stubs(a, x=x, y=y, w=w, h=h):
                for side, ox in ((1, x - 4), (-1, x + w + 4)):
                    a.shape(spline([(ox - side * 30, y + 8, 1), (ox + side * 18, y + 10, 1), (ox + side * 8, y + h * .34), (ox + side * 26, y + h * .52, 1),
                                    (ox + side * 6, y + h * .66), (ox + side * 16, y + h - 6, 1), (ox - side * 30, y + h - 4, 1)], step=3), "#a5704e", "#7e4e3e", w=1.8)
                    for k in range(3):
                        a.stroke([(ox - side * 28, y + 24 + k * 16), (ox + side * 4, y + 22 + k * 16)], "#5f3c36", 1.6)
                    beam(a, ox - side * 24, y + 12, ox - side * 23, y - 22, 7)
                    beam(a, ox - side * 24, y + h - 2, ox - side * 23, y + h - 36, 7)
            p.add(stubs)
        else:
            for i in range(7):
                sx, sy = x + 12 + i * 16, y + 22 + (i % 3) * 12
                p.add(lambda a: [a.shape(oval(sx, sy, 11 + i % 3, 7 + i % 2), "#a9b8b4", "#84989c", w=1.1),
                                   a.stroke([(sx - 14, sy + 9), (sx, sy + 12), (sx + 13, sy + 8)], "#d4eef2", 1.8, .1, .1, opacity=.8)])


# ------------------------------------------------------------------ placement
def placements():
    out = [["fountain", 0, 46, 0]]
    for name, (x, y, _, _, _) in LANDMARKS.items():
        out.append([name, x, y, 0])
    for name, x, y, flip in HOUSES:
        out.append([name, x, y, flip])
    for name, spots in TREES.items():
        for i, (x, y) in enumerate(spots):
            out.append([name, x, y, i % 2])
    for name, x, y, _ in PROPS:
        out.append([name, x, y, 0])
    for i, (x, y) in enumerate(LAMPS):
        out.append(["lamppost_twin" if i % 7 == 3 else "lamppost", x, y, 0])
    rng = Random(21)
    for i, (x, y) in enumerate(FLOWERS):
        out.append([("flowers_a", "flowers_b", "flowers_c")[i % 3], x, y, i % 2])
    # Undergrowth gathers round trunks and house corners.
    anchors = [spot for spots in TREES.values() for spot in spots] + [(x + (i % 2 * 2 - 1) * (HOUSE_HALF[n] + 18), y) for i, (n, x, y, _) in enumerate(HOUSES)]
    roads = [(half, smooth_line(path)) for half, path in PATHS]
    water = [smooth_line(s) for s in STREAMS]
    rim = spline(OUTLINE, step=30)
    for i, (x, y) in enumerate(anchors):
        dx, dy = rng.randint(24, 54) * (1 if i % 3 else -1), rng.randint(4, 24)
        px, py = x + dx, y + dy
        if not inside(px, py + 10, rim) or any(near_line(px, py, line, half + 18) for half, line in roads) or any(near_line(px, py, line, 70) for line in water):
            continue
        out.append([("bush_a", "tuft", "bush_b", "rocks", "tuft", "bush_c", "tuft")[i % 7], px, py, i % 2])
    for line in water:
        left, right = banks(line, STREAM_HALF + 22)
        for i in range(4, len(line) - 4, 9):
            x, y = (left if i % 2 else right)[i]
            if inside(x, y + 12, rim) and not any(near_line(x, y, road, half + 40) for half, road in roads):
                out.append(["reeds", round(x), round(y), i % 2])
    return out


# ------------------------------------------------------------------ collision
def collision():
    segments, rects = [], []
    rim = spline(OUTLINE, step=60)
    for (x1, y1), (x2, y2) in zip(rim, rim[1:] + rim[:1]):
        segments.append([x1, y1, x2, y2])
    decks = []
    for kind, x, y in BRIDGES:
        if kind == "bridge_h":
            decks.append((x - 92, y - 52, 184, 84))
            rects.append([x - 74, y - 66, 148, 12])
            rects.append([x - 74, y + 26, 148, 12])
        else:
            decks.append((x - 50, y - 80, 100, 160))
            rects.append([x - 62, y - 72, 12, 144])
            rects.append([x + 50, y - 72, 12, 144])
    closed = decks + [(x, y, w, h) for _, x, y, w, h in CROSSINGS]

    def covered(x, y):
        return any(r[0] < x < r[0] + r[2] and r[1] < y < r[1] + r[3] for r in closed)
    for line in STREAMS:
        fine = smooth_line(line, 8.0)
        for side in banks(fine, STREAM_HALF):
            for (x1, y1), (x2, y2) in zip(side, side[1:]):
                if not covered((x1 + x2) * .5, (y1 + y2) * .5):
                    segments.append([x1, y1, x2, y2])
    for y, x0, x1, gaps in TERRACES:
        cuts = [x0] + sorted(v for gap in gaps for v in gap) + [x1]
        for a0, a1 in zip(cuts[0::2], cuts[1::2]):
            if a1 - a0 >= 20:
                rects.append([a0 - 8, y - 6, a1 - a0 + 16, WALL_DROP])
    for name, (x, y, left, right, _) in LANDMARKS.items():
        if name == "forgotten_well":
            for ox in (-136, -72, -42, 46, 77, 139):
                rects.append([x + ox - 12, y - 30, 24, 20])
            rects.append([x - 46, y - 40, 92, 56])
        elif name == "lost_doorway":
            rects.append([x - 44, y - 16, 22, 18])
            rects.append([x + 22, y - 16, 22, 18])
        else:
            rects.append([x - left, y - 62, left + right, 62])
    for name, x, y, _ in HOUSES:
        half = HOUSE_HALF[name]
        if name == "house_arch":
            rects.append([x - 88, y - 40, 48, 40])
            rects.append([x + 40, y - 40, 56, 40])
        else:
            rects.append([x - half, y - 46, half * 2, 46])
    for spots in TREES.values():
        for x, y in spots:
            rects.append([x - 11, y - 14, 22, 16])
    for name, x, y, wide in PROPS:
        if wide:
            rects.append([x - wide / 2, y - 16, wide, 18])
    for x, y in LAMPS:
        rects.append([x - 7, y - 10, 14, 12])
    # The fountain basin.
    k = props.FOUNTAIN
    ring = [(x * k, 46 + y * k) for x, y in ((-104, -24), (-70, -58), (0, -68), (72, -56), (106, -20), (84, 34), (20, 52), (-48, 48), (-96, 22))]
    for (x1, y1), (x2, y2) in zip(ring, ring[1:] + ring[:1]):
        segments.append([x1, y1, x2, y2])
    for x0 in (-86, 62):
        rects.append([-760 + x0 - 14, -1195 - 24, 28, 26])
    rects.append([-846, -1240, 172, 30])          # the choked road
    rects.append([-452, -1175, 184, 46])          # roots round the stair
    rects.append([2118, 244, 30, 20])
    rects.append([2118, 324, 30, 20])
    for x in (-1562, -1438):
        rects.append([x - 14, 330, 28, 16])
    # Training yard fences, with gates north and east.
    x, y, w, h = YARD
    for x0, x1 in ((x, -1562), (-1438, x + w)):
        rects.append([x0, y - 8, x1 - x0, 12])
    rects.append([x, y + h - 8, w, 12])
    rects.append([x - 6, y, 12, h])
    rects.append([x + w - 6, y, 12, 110])
    rects.append([x + w - 6, y + 200, 12, h - 200])
    return [[round(v, 1) for v in s] for s in segments], [[round(v, 1) for v in r] for r in rects]


def yard_fences():
    x, y, w, h = YARD
    out = []
    for x0, x1 in ((x, -1562), (-1438, x + w)):
        n = max(1, round((x1 - x0) / 84))
        out += [["fence_h", round(x0 + (i + .5) * (x1 - x0) / n), y, 0] for i in range(n)]
    n = round(w / 84)
    out += [["fence_h", round(x + (i + .5) * w / n), y + h, 0] for i in range(n)]
    for side, spans in ((x, [(y, y + h)]), (x + w, [(y, y + 110), (y + 200, y + h)])):
        for y0, y1 in spans:
            n = max(1, round((y1 - y0) / 36))
            out += [["fence_v", side, round(y0 + (i + 1) * (y1 - y0) / n), 0] for i in range(n)]
    return out


# ------------------------------------------------------------------ shadows
def shadow(p, x, y, wide, tall, tree=False):
    """A long cast shadow falling to the lower left, drawn as a shape."""
    run, drop = min(190, tall * .62), min(62, tall * .2)
    half = wide * .5
    if tree:
        pts = [(x + half * .6, y - 6, 1), (x + half * .2, y + 10), (x - run * .45, y + drop * .7 + 14), (x - run * .7, y + drop + 24), (x - run - half * .7, y + drop + 16),
               (x - run - half, y + drop - 6), (x - run - half * .4, y + drop - 24), (x - run * .6, y + drop * .3 - 18), (x - run * .3, y - 4), (x - half * .4, y - 14)]
    else:
        pts = [(x + half, y - 8, 1), (x + half * .7, y + 8), (x + half * .5 - run * .7, y + drop + 6), (x - run * .8, y + drop + 14), (x - run - half * .9, y + drop),
               (x - run - half * .7, y + drop - 30), (x - half - 10, y - 24, 1), (x, y - 30)]
    shape = spline(pts, step=10)
    p.add(lambda a: a.fill(shape, "#3c2348", .26))


def paint_shadows(p, art):
    for name, (x, y, left, right, _) in LANDMARKS.items():
        shadow(p, x + (right - left) / 2, y, left + right, art[name][3])
    for name, x, y, _ in HOUSES:
        shadow(p, x, y, HOUSE_HALF[name] * 2, art[name][3])
    for name, spots in TREES.items():
        for x, y in spots:
            shadow(p, x, y, art[name][2] * .7, art[name][3], True)
    shadow(p, 0, 80, 200, 150)
    for x, y in LAMPS:
        p.add(lambda a: [a.fill(spline([(x + 3, y), (x - 40, y + 16), (x - 66, y + 24), (x - 70, y + 20), (x - 42, y + 9), (x - 3, y - 3)], step=6), "#3c2348", .24),
                           a.glow(x, y - 6, 92, 46, "#ffd890", .2, grow=True)])
    for name, x, y, wide in PROPS:
        if wide > 30:
            p.add(lambda a: a.fill(spline([(x + wide * .5, y - 6), (x + wide * .2, y + 7), (x - wide * .9, y + 22), (x - wide * 1.2, y + 12), (x - wide * .5, y - 8)], step=6), "#3c2348", .22))


def inline(name, art, x, y, flip=0, scale=1.0):
    """A saved piece placed inside a larger picture, its IDs kept apart."""
    text = (ROOT / "assets" / "nowhere" / f"{name}.svg").read_text(encoding="utf-8")
    body = text[text.index(">") + 1:text.rindex("</svg>")]
    mirror = f" scale(-{scale} {scale})" if flip else (f" scale({scale})" if scale != 1.0 else "")
    return f'<g transform="translate({x} {y}){mirror}">{body}</g>'


def map_chart(ground_items, art):
    """The city as the map draws it: the same island, water and roads, with little buildings."""
    x0, y0, w, h = BOUNDS
    p = Painter()
    rim = spline(OUTLINE, step=40)
    p.add(lambda a: a.shape([(x, y + 150) for x, y in rim], "#5b3b52", w=9))
    p.add(lambda a: a.shape(rim, "#9a9270", w=12))
    for line in STREAMS:
        left, right = banks(smooth_line(line), STREAM_HALF + 16)
        p.add(lambda a: a.shape(left + right[::-1], "#6f9fb8", w=6))
    for half, path in PATHS:
        left, right = banks(smooth_line(path), half * .8)
        p.add(lambda a: a.fill(left + right[::-1], "#e0c4a0"))
    p.add(lambda a: a.fill(oval(PLAZA[0], PLAZA[1], PLAZA[2], PLAZA[3]), "#e0c4a0"))
    for y, a0, a1, gaps in TERRACES:
        cuts = [a0] + sorted(v for gap in gaps for v in gap) + [a1]
        for u0, u1 in zip(cuts[0::2], cuts[1::2]):
            p.add(lambda a: a.shape(hew([(u0, y - 8), (u1, y - 10), (u1, y + 34), (u0, y + 36)], 3), "#806072", w=5))
    for kind, x, y in BRIDGES:
        w2, h2 = (95, 40) if kind == "bridge_h" else (44, 80)
        p.add(lambda a: a.shape(hew([(x - w2, y - h2), (x + w2, y - h2 - 4), (x + w2, y + h2), (x - w2, y + h2 + 3)], 4), "#a5704e", w=7))
    things = [(y, inline(name, art, x, y, flip)) for name, x, y, flip in
              [["fountain", 0, 46, 0]] + [[n, v[0], v[1], 0] for n, v in LANDMARKS.items()] + [list(h) for h in HOUSES]]
    for name, spots in TREES.items():
        things += [(y, inline(name, art, x, y)) for x, y in spots]
    body = p.whole() + "".join(t for _, t in sorted(things, key=lambda t: t[0]))
    (ROOT / "assets" / "nowhere" / "map.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w//6}" height="{h//6}" viewBox="{x0} {y0} {w} {h}">{body}</svg>\n', encoding="utf-8", newline="\n")


def build(art, preview=None, rooms=None):
    ground = paint_ground()
    paint_shadows(ground, art)
    paint_bridges(ground)
    tiles = ground.tiles(ROOT / "assets" / "nowhere_ground")
    placed = placements() + yard_fences()
    segments, rects = collision()
    map_chart(ground.items, art)
    data = {"bounds": list(BOUNDS), "chunk": CHUNK, "tiles": tiles, "sprites": [[n, round(x), round(y), f] for n, x, y, f in placed],
            "segments": segments, "rects": rects, "rooms": rooms or {}, "smoke": SMOKE, "lamps": LAMPS,
            "landmarks": {n: [v[0], v[1], v[4]] for n, v in LANDMARKS.items()}}
    (ROOT / "resources" / "world" / "nowhere_city.json").write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")
    if preview:
        x0, y0, w, h = BOUNDS
        things = "".join(inline(n, art, x, y, f) for n, x, y, f in sorted(placed, key=lambda s: s[2]) if n in art)
        sky = f'<rect x="{x0}" y="{y0}" width="{w}" height="{h}" fill="#3c2a4e"/>'
        preview.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{x0} {y0} {w} {h}">{sky}{ground.whole()}{things}</svg>\n', encoding="utf-8")
    return data
