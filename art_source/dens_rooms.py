"""Room paintings, doorways and props for the two new descents. Used by dens.py."""
from math import cos, pi, sin
from random import Random

from nowhere_kit import INK, Pen, hew, oval, spline

W, H = 640, 360
ROOMS = ["hall", "nest", "lamp", "spores", "mill", "gate", "chimes", "tin", "box", "accountant", "lost", "garden"]

GLASS = {"void": "#141a1e", "floor": ("#566055", "#50594f", "#5d675a"), "seam": "#3a433c", "moss": "#647540",
         "wall": ("#7a4f46", "#5a3836"), "frame": ("#8a8f86", "#5c625e"), "pane": ("#4a7478", "#35585e"),
         "leaf": (("#4f7a46", "#35552f"), ("#6c8a3c", "#4a6128"), ("#3f6a58", "#2a483e")), "vine": "#5d7a3a",
         "bloom": ("#b9517a", "#86365a"), "glow": "#ffe2a0"}
CAVE = {"void": "#110e1c", "floor": ("#453a52", "#41364d", "#4a3e58"), "seam": "#2f2740", "moss": "#2f5a5e",
        "wall": ("#5a4c6c", "#3f3450"), "rock": (("#514563", "#372e47"), ("#645577", "#453a58")),
        "cap": (("#8a4f86", "#603460"), ("#3f8a8c", "#2a5f66"), ("#a8667a", "#76445a")), "stem": ("#c8bcae", "#948a88"),
        "glow": "#7ce8d4"}


def blob(cx, cy, rx, ry, n=9, seed=0, wob=.16):
    rng = Random(int(seed))
    pts = []
    for k in range(n):
        t = k * 2 * pi / n
        r = 1 + rng.uniform(-wob, wob)
        pts.append((cx + cos(t) * rx * r, cy + sin(t) * ry * r))
    return spline(pts, step=4)


def leaf(a, x, y, length, angle, pal, w=1.4):
    c, s = cos(angle), sin(angle)

    def at(u, v):
        return x + c * u - s * v, y + s * u + c * v
    pts = spline([at(0, 0) + (1,), at(length * .3, -length * .27), at(length * .72, -length * .2), at(length, length * .04) + (1,),
                  at(length * .66, length * .24), at(length * .28, length * .22)], step=3)
    a.shape(pts, pal[0], pal[1], (-.06, -.12), w=w)
    a.stroke([at(length * .08, 0), at(length * .5, -length * .03), at(length * .86, length * .02)], pal[1], 1.6)


def vine(a, pts, w, colour):
    a.stroke(pts, INK, w + 3.0, .75, .25)
    a.stroke(pts, colour, w, .75, .25)


def capfungus(a, x, y, size, pal, stem, lean=0.0, lit=None):
    """A heavy, lopsided cap on a ringed stalk with torn gills: nothing to smile at."""
    top = y - size * 1.25
    a.shape(spline([(x - size * .24, y, 1), (x - size * .12 + lean * .5, y - size * .6), (x - size * .18 + lean, top + size * .2),
                    (x + size * .18 + lean, top + size * .18), (x + size * .14 + lean * .5, y - size * .6), (x + size * .28, y, 1)], step=3),
            stem[0], stem[1], (-.2, -.04), w=1.5)
    cx = x + lean
    a.shape(spline([(cx - size, top + size * .3, 1), (cx - size * .62, top - size * .22), (cx + size * .08, top - size * .42),
                    (cx + size * .74, top - size * .12), (cx + size * 1.05, top + size * .38, 1), (cx + size * .5, top + size * .2),
                    (cx + size * .16, top + size * .36, 1), (cx - size * .28, top + size * .18), (cx - size * .6, top + size * .34, 1)], step=3),
            pal[0], pal[1], (-.1, -.14), w=1.8)
    for k, u in enumerate((-.5, -.12, .3, .62)):
        a.shape(oval(cx + size * u, top - size * (.12 - .03 * (k % 2)), size * (.1 - .012 * k), size * .07, turn=k), pal[1] if lit is None else lit, w=.6 if lit else 0)
    for u in (-.45, -.1, .28):
        a.stroke([(cx + size * u, top + size * .22), (cx + size * u * .5, top + size * .05)], pal[1], 1.6)


def floor(a, pal, seed, cave):
    rng = Random(seed)
    a.fill([(0, 0), (W, 0), (W, H), (0, H)], pal["void"])
    ring = [(34, 98), (110, 74), (220, 82), (320, 76), (430, 84), (540, 72), (606, 100), (616, 180), (604, 258), (612, 310),
            (540, 336), (420, 328), (320, 338), (210, 330), (96, 340), (30, 306), (40, 240), (26, 170)]
    shape = spline(ring, step=6)
    a.shape(shape, pal["floor"][0], w=2.4)

    def paint():
        if cave:
            for k in range(30):
                a.fill(blob(rng.uniform(30, 610), rng.uniform(80, 340), rng.uniform(16, 60), rng.uniform(10, 28), seed=seed + k, wob=.3), pal["floor"][1 + k % 2], .8)
            for k in range(20):
                x, y = rng.uniform(50, 590), rng.uniform(100, 320)
                pts = [(x, y)]
                for i in range(4):
                    x += rng.uniform(8, 24) * (1 if k % 2 else -1)
                    y += rng.uniform(-10, 10)
                    pts.append((x, y))
                a.stroke(pts, pal["moss"], 2.2, .7, .1, opacity=.55)
            for k in range(130):
                x, y = rng.uniform(40, 600), rng.uniform(86, 332)
                a.fill(oval(x, y, rng.uniform(.8, 2.6), rng.uniform(.6, 1.8)), "#6a5c7e" if k % 5 else pal["glow"], .7)
        else:
            gy = 74
            while gy < 344:
                tall = rng.uniform(26, 38)
                gx = 20 + rng.uniform(0, 30)
                while gx < 620:
                    wide = rng.uniform(34, 72)
                    if rng.random() > .14:
                        pts = hew([(gx + rng.uniform(0, 4), gy + rng.uniform(0, 3)), (gx + wide - 3, gy + rng.uniform(-1, 3)),
                                   (gx + wide - rng.uniform(1, 6), gy + tall - 3), (gx + rng.uniform(0, 5), gy + tall - rng.uniform(1, 5))], 1.6, 9)
                        a.shape(pts, pal["floor"][rng.randrange(3)], ink=pal["seam"], w=.9)
                        if rng.random() < .16:
                            a.stroke([(gx + wide * .2, gy + 4), (gx + wide * .5, gy + tall * .5), (gx + wide * .45, gy + tall - 5)], pal["seam"], 1.3)
                    gx += wide + 2
                gy += tall + 2
            for k in range(46):
                x, y = rng.uniform(40, 600), rng.uniform(86, 332)
                edge = min(x - 34, 606 - x, y - 78, 334 - y)
                if edge > 60 and k % 3:
                    continue
                a.fill(blob(x, y, rng.uniform(7, 24), rng.uniform(4, 11), seed=seed + k * 3, wob=.4), pal["moss"], .75)
            for k in range(40):
                x, y = rng.uniform(50, 590), rng.uniform(96, 324)
                a.fill(hew([(x, y), (x + 5, y - 2), (x + 8, y + 1), (x + 3, y + 3)], .8), "#8a7a3c" if k % 3 else "#96544a", .9)
    a.within(shape, paint)
    # The floor darkens into the walls.
    a.stroke(ring + [ring[0]], "#0f0c14", 26, .2, .2, opacity=.3)


def glass_walls(a, pal, seed):
    # Broken greenhouse arches along the back.
    x = 30
    k = 0
    while x < 600:
        wide = (74, 92, 66, 84)[k % 4]
        top = (6, 14, 2, 10)[(k + seed) % 4]
        pts = spline([(x, 86, 1), (x + 2, top + 30), (x + wide * .5, top), (x + wide - 2, top + 30), (x + wide, 86, 1)], step=4)
        a.shape(pts, pal["pane"][1], w=1.6)
        a.fill(spline([(x + 6, 80, 1), (x + 8, top + 32), (x + wide * .44, top + 8), (x + wide * .42, 80, 1)], step=4), pal["pane"][0], .8)
        for u in (.33, .68):
            a.stroke([(x + wide * u, 86), (x + wide * u + 1, top + 12)], pal["frame"][0], 4.2, .1, .1)
        a.stroke([(x + 3, 46 + k % 3 * 4), (x + wide - 3, 44 + (k + 1) % 3 * 4)], pal["frame"][0], 3.6, .1, .1)
        a.stroke([(x, 86), (x + 2, top + 30), (x + wide * .5, top), (x + wide - 2, top + 30), (x + wide, 86)], pal["frame"][1], 6, .1, .1)
        if (k + seed) % 3 == 1:
            a.shape(hew([(x + wide * .45, top + 22), (x + wide * .62, top + 38), (x + wide * .55, top + 60), (x + wide * .38, top + 44)], 3, 6), pal["void"], w=1.0)
        x += wide
        k += 1
    for x0 in range(20, 600, 46):
        a.shape(hew([(x0, 76), (x0 + 42, 75), (x0 + 43, 96), (x0 + 1, 97)], 1.2), pal["wall"][0], pal["wall"][1], (-.03, -.2), w=1.3)


def growth(a, pal, seed, density=1.0):
    """Aggressive vegetation pressing in from the sides and the near edge."""
    rng = Random(seed)
    spots = [(x, y, 0 if x < 320 else pi) for y in (110, 150, 262, 300) for x in (20, 620)]
    spots += [(x, 352, -pi / 2) for x in (34, 100, 168, 232, 412, 478, 546, 608)]
    for i, (x, y, face) in enumerate(spots):
        for k in range(int(3 * density)):
            leaf(a, x + rng.uniform(-14, 14), y + rng.uniform(-12, 12), rng.uniform(30, 56), face + rng.uniform(-.8, .8), pal["leaf"][(i + k) % 3], w=1.6)
    for k in range(6):
        side = -1 if k % 2 else 1
        x = 320 + side * (300 + rng.uniform(-10, 20))
        y = 60 + k * 44
        vine(a, [(x + side * 30, y - 30), (x, y), (x - side * 20, y + 26), (x - side * 8, y + 52)], 7, pal["vine"])
    for k in range(int(7 * density)):
        x = rng.choice((rng.uniform(12, 46), rng.uniform(594, 628)))
        y = rng.uniform(90, 320)
        a.shape(oval(x, y, 6, 5, turn=k), pal["bloom"][0], pal["bloom"][1], w=1.2)
        a.shape(oval(x + 1, y + 1, 2, 2), "#2a1420", w=0)
    for x in (96, 214, 446, 560):
        vine(a, [(x, 0), (x + rng.uniform(-10, 10), 34), (x + rng.uniform(-14, 14), 58 + rng.uniform(0, 26))], 5, pal["vine"])


def cave_walls(a, pal, seed, density=1.0):
    rng = Random(seed)
    x = 0
    k = 0
    while x < 650:
        wide = rng.uniform(56, 96)
        a.shape(spline([(x - 10, 92, 1), (x, 40 + k % 3 * 8), (x + wide * .4, 8 + k % 2 * 18), (x + wide * .8, 30), (x + wide + 10, 90, 1)], step=4),
                pal["rock"][k % 2][0], pal["rock"][k % 2][1], (-.14, -.1), w=1.8)
        x += wide * .82
        k += 1
    for x0 in (60, 170, 268, 372, 470, 578):
        length = rng.uniform(22, 52)
        a.shape(spline([(x0 - 9, 0, 1), (x0 - 3, length * .6), (x0 + 1, length, 1), (x0 + 5, length * .5), (x0 + 11, 0, 1)], step=3),
                pal["rock"][1][0], pal["rock"][1][1], w=1.5)
    for side in (0, 1):
        for y in range(108, 350, 58):
            x = 6 if side == 0 else 634
            a.shape(blob(x, y, 30, 36, seed=seed + y + side, wob=.22), pal["rock"][(y // 58) % 2][0], pal["rock"][(y // 58) % 2][1], (-.14, -.12), w=1.8)
    for i, x0 in enumerate((44, 128, 500, 596, 232, 408)):
        if i >= int(6 * density):
            break
        size = rng.uniform(17, 27)
        a.glow(x0, 70, size * 2.4, size * 2, pal["glow"], .22)
        capfungus(a, x0, 90 + rng.uniform(-4, 10), size, pal["cap"][i % 3], pal["stem"], rng.uniform(-6, 6))
    for x0, y0 in ((22, 210), (618, 150), (28, 318), (614, 300), (70, 350), (560, 352), (150, 354), (470, 354)):
        size = rng.uniform(13, 20)
        a.glow(x0, y0 - size, size * 2.2, size * 1.8, pal["glow"], .18)
        capfungus(a, x0, y0, size, pal["cap"][int(x0 + y0) % 3], pal["stem"], (320 - x0) * .02)
    for x0 in range(36, 620, 90):
        for dx in (0, 7, 13):
            a.stroke([(x0 + dx, 356), (x0 + dx - 3, 340), (x0 + dx + 2, 328 + dx)], pal["glow"], 2.4, .6, .2, opacity=.7)


# ------------------------------------------------------------------ what each room is for
def plate(a, x, y, rx, ry, pal, edge):
    a.shape(blob(x, y, rx, ry, 11, x, .05), pal[0], pal[1], (0, -.12), w=1.8)
    a.stroke([(x - rx * .8, y), (x - rx * .3, y + ry * .62), (x + rx * .5, y + ry * .55), (x + rx * .8, y)], edge, 2.0)


def features(a, pal, room, cave):
    rng = Random(len(room) * 13 + ord(room[0]))
    light = pal["glow"]
    if room == "hall":
        for i, w in enumerate((70, 58, 46)):
            a.shape(hew([(320 - w, 322 - i * 9), (320 + w, 321 - i * 9), (320 + w - 6, 330 - i * 9), (320 - w + 6, 331 - i * 9)], 1.2),
                    pal["wall"][0], pal["wall"][1], w=1.3)
        a.glow(320, 300, 110, 60, light, .2)
    elif room == "nest":
        for x, y in ((110, 128), (520, 122), (540, 288)):
            a.shape(blob(x, y, 46, 20, 10, x, .14), "#3a2c34", "#2a1f28", w=1.6)
            for k in range(6):
                ex, ey = x + rng.uniform(-30, 30), y + rng.uniform(-10, 4)
                a.shape(oval(ex, ey, 8, 10, turn=k), "#9cc8c0" if cave else "#b8b478", "#68949a" if cave else "#86844e", (-.2, -.15), w=1.3)
                a.stroke([(ex - 2, ey - 4), (ex + 1, ey + 1), (ex - 1, ey + 5)], "#4a3a44", 1.2)
    elif room == "spores":
        for x, y in ((120, 130), (500, 132), (150, 292), (490, 290)):
            a.shape(blob(x, y, 40, 15, 9, x + y, .12), "#2a2030", w=1.6)
            for k in range(5):
                sx = x - 26 + k * 13
                if cave:
                    capfungus(a, sx, y + 4, 8 + k % 3, pal["cap"][k % 3], pal["stem"], (k - 2) * .8)
                else:
                    leaf(a, sx, y + 2, 18 + k % 3 * 4, -pi / 2 + (k - 2) * .24, pal["leaf"][k % 3], w=1.2)
    elif room == "mill":
        if cave:
            a.shape(spline([(70, 150, 1), (90, 118), (150, 108), (200, 122), (216, 150, 1), (150, 140)], step=4), pal["cap"][0][0], pal["cap"][0][1], w=2.0)
            a.shape(hew([(140, 144), (162, 142), (176, 200), (158, 204)], 2), pal["stem"][0], pal["stem"][1], w=1.6)
        else:
            a.shape(oval(130, 132, 46, 34), pal["frame"][0], pal["frame"][1], w=2.0)
            a.shape(oval(130, 128, 30, 21), "#2c3c40", w=1.6)
            for pts in ([(168, 140), (206, 150), (214, 186), (244, 196)], [(96, 148), (68, 168), (74, 204)]):
                vine(a, pts, 11, pal["frame"][1])
        a.shape(blob(500, 270, 44, 18, 9, 5, .2), "#2f4a50" if cave else "#33504c", w=1.6)
        a.stroke([(478, 266), (494, 262), (512, 266)], light, 2.0, opacity=.7)
    elif room == "lamp":
        a.glow(320, 200, 170, 110, "#ffcf8a", .3)
        plate(a, 320, 208, 112, 56, ("#6a5460", "#4c3c48"), "#8a7480")
        for x, y in ((170, 140), (466, 262)):
            a.shape(blob(x, y, 30, 12, 8, x, .15), "#8a6a70", "#66505a", w=1.4)
    elif room == "chimes":
        for i, x in enumerate((158, 320, 482)):
            plate(a, x, 232, 44, 22, ("#77707e", "#56505e"), "#9a92a0")
            for k in range(i + 1):
                a.shape(oval(x - i * 6 + k * 12, 248, 3.4, 3.4), light, w=1.0)
        line = pal["moss"] if cave else pal["vine"]
        vine(a, [(158, 212), (176, 150), (300, 128), (320, 106)], 6, line)
        vine(a, [(482, 212), (466, 148), (350, 132), (320, 106)], 6, line)
    elif room == "tin":
        a.glow(322, 196, 90, 60, light, .32)
        plate(a, 322, 214, 74, 34, ("#8a7868", "#655848"), "#b8a088")
    elif room == "box":
        a.shape(hew([(238, 176), (402, 172), (416, 246), (226, 250)], 2.4), "#74404c", "#542c38", (0, -.1), w=1.8)
        for x0 in range(248, 400, 26):
            a.stroke([(x0, 246), (x0 - 3, 260)], "#c8a070", 2.4)
        a.stroke([(252, 188), (390, 186)], "#c8a070", 2.4, .3, .3)
    elif room == "accountant":
        plate(a, 320, 204, 96, 44, ("#6a6470", "#4a4652"), "#8a8490")
        for x in (150, 490):
            a.shape(hew([(x - 26, 116), (x + 26, 112), (x + 24, 170), (x - 24, 172)], 2), pal["wall"][0], pal["wall"][1], (-.2, -.03), w=1.6)
            for y in (128, 142, 156):
                a.stroke([(x - 16, y), (x - 2, y - 2), (x + 15, y + 1)], INK, 1.8)
    elif room == "lost":
        a.glow(320, 190, 100, 80, light, .3)
        for k in range(9):
            t = k * 2 * pi / 9 + .3
            x, y = 320 + cos(t) * 104, 214 + sin(t) * 58
            a.shape(hew([(x - 9, y), (x - 7, y - 16 - k % 3 * 5), (x + 6, y - 19 - k % 2 * 4), (x + 9, y - 1)], 1.6), "#8a828e", "#66606c", w=1.4)
    elif room == "gate":
        for row, y in enumerate((142, 262)):
            for x in range(104, 560, 76):
                if abs(x - 320) < 50:
                    continue
                a.shape(blob(x, y, 28, 11, 8, x + row, .12), "#33262e", w=1.4)
                if cave:
                    capfungus(a, x, y + 3, 12, pal["cap"][(x // 76) % 3], pal["stem"])
                else:
                    for k in range(4):
                        leaf(a, x, y + 2, 20, -pi / 2 + (k - 1.5) * .55, pal["leaf"][k % 3], w=1.2)
    elif room == "garden":
        a.glow(320, 160, 190, 110, light, .2)
        a.shape(blob(320, 168, 138, 66, 14, 9, .08), "#33262e", "#271c24", w=2.4)
        for k in range(11):
            t = k * 2 * pi / 11 + .15
            x, y = 320 + cos(t) * 138, 168 + sin(t) * 66
            if cave:
                capfungus(a, x, y + 6, 9 + k % 3 * 2, pal["cap"][k % 3], pal["stem"])
            else:
                a.shape(hew([(x - 16, y - 5), (x + 15, y - 7), (x + 17, y + 8), (x - 14, y + 10)], 1.6), pal["wall"][0], pal["wall"][1], w=1.4)
        for k in range(7):
            t = k * 2 * pi / 7 + .5
            vine(a, [(320 + cos(t) * 30, 168 + sin(t) * 16), (320 + cos(t + .3) * 80, 168 + sin(t + .3) * 40),
                     (320 + cos(t + .15) * 132, 168 + sin(t + .15) * 62)], 7, "#8a7a9a" if cave else pal["vine"])


def write(out, name, a, box):
    x, y, w, h = box
    (out / f"{name}.svg").write_text(
        f'<svg data-inked="1" xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{x} {y} {w} {h}">{a.body()}</svg>\n',
        encoding="utf-8", newline="\n")


def paint_room(out, theme, room):
    cave = theme == "mushrooms"
    pal = CAVE if cave else GLASS
    a = Pen()
    seed = sum(map(ord, theme + room))
    floor(a, pal, seed, cave)
    features(a, pal, room, cave)
    if cave:
        cave_walls(a, pal, seed, .7 if room == "lost" else 1.0)
    else:
        glass_walls(a, pal, seed)
        growth(a, pal, seed + 1, 1.35 if room in ("nest", "garden", "lost") else 1.0)
    # Corners fall away into the dark.
    for x, y in ((0, 0), (640, 0), (0, 360), (640, 360)):
        a.glow(x, y, 220, 170, "#06040a", .75, grow=False)
    write(out, f"{theme}_{room}", a, (0, 0, W, H))


# ------------------------------------------------------------------ doorways and props
def arch_conservatory(a):
    pal = GLASS
    a.shape(spline([(-34, 0, 1), (-33, -48), (-18, -68), (2, -74), (22, -66), (34, -46), (35, 0, 1)], step=4), "#171d1a", w=2.0)
    pts = [(-38, 2), (-37, -50), (-20, -72), (2, -79), (26, -70), (39, -46), (39, 2)]
    a.stroke(pts, INK, 13, .05, .05)
    a.stroke(pts, pal["frame"][0], 8.6, .05, .05)
    for k, (x, y, t) in enumerate(((-38, -20, pi), (-30, -62, -2.4), (6, -79, -1.4), (36, -58, -.4), (40, -16, .1))):
        leaf(a, x, y, 17 + k % 2 * 4, t, pal["leaf"][k % 3], w=1.2)


def arch_mushrooms(a):
    pal = CAVE
    a.shape(spline([(-34, 0, 1), (-32, -46), (-14, -68), (6, -72), (26, -60), (34, -36), (34, 0, 1)], step=4), "#0e0b18", w=2.0)
    pts = [(-40, 4), (-39, -44), (-24, -70), (4, -80), (30, -68), (40, -40), (40, 4)]
    a.stroke(pts, INK, 17, .05, .05)
    a.stroke(pts, pal["rock"][1][0], 12, .05, .05)
    for x, y, s in ((-36, -22, 9), (-20, -68, 7), (28, -66, 10), (40, -10, 8)):
        a.glow(x, y - s, s * 2.2, s * 2, pal["glow"], .25)
        capfungus(a, x, y, s, pal["cap"][int(s) % 3], pal["stem"])


def planter(a):
    a.shape(hew([(-30, -2), (-33, -24), (31, -26), (28, 0), (2, 3)], 1.6), "#96604a", "#6e4038", w=1.8)
    a.shape(hew([(-36, -22), (-35, -31), (35, -33), (34, -24)], 1.0), "#a87058", "#7e4c40", w=1.5)
    for k, t in enumerate((-2.6, -1.9, -1.45, -.9, -.4)):
        leaf(a, -16 + k * 8, -30, 24 + (k % 3) * 7, t, GLASS["leaf"][k % 3], w=1.4)
    a.stroke([(-20, -18), (-14, -8), (-18, -2)], INK, 1.8)


def capstool(a):
    a.glow(0, -20, 42, 30, CAVE["glow"], .2)
    capfungus(a, -10, 2, 26, CAVE["cap"][0], CAVE["stem"], -3)
    capfungus(a, 19, 4, 17, CAVE["cap"][1], CAVE["stem"], 4)


def valve(a, marks):
    a.shape(hew([(-13, 2), (-10, -30), (10, -31), (14, 2)], 1.2), "#7c8078", "#585c58", w=1.6)
    a.shape(oval(0, -40, 19, 17), "#b07a4a", "#7e5036", w=2.0)
    a.shape(oval(0, -40, 9, 8), "#2a2028", w=1.2)
    for k in range(5):
        t = k * 2 * pi / 5 - .7
        a.stroke([(cos(t) * 6, -40 + sin(t) * 5), (cos(t) * 20, -40 + sin(t) * 18)], "#8a5a3a", 3.4, .2, .2)
    for k in range(marks):
        a.shape(oval(-(marks - 1) * 5 + k * 10, -10, 3.2, 3.8), GLASS["glow"], w=1.1)


def chorus(a, rank):
    size = 13 + rank * 6
    a.glow(0, -size, size * 1.9, size * 1.7, CAVE["glow"], .25)
    capfungus(a, 0, 2, size, CAVE["cap"][(rank + 1) % 3], CAVE["stem"], (rank - 1) * 2.0)


def sunvalve(a):
    a.shape(spline([(-20, 2, 1), (-14, -10), (14, -11), (21, 2, 1)], step=3), "#6c7068", "#4c504c", w=1.6)
    a.stroke([(0, -8), (-2, -34), (3, -52)], INK, 9, .1, .1)
    a.stroke([(0, -8), (-2, -34), (3, -52)], "#8a8f86", 5.6, .1, .1)
    a.glow(4, -58, 30, 28, GLASS["glow"], .55)
    for k in range(7):
        t = k * 2 * pi / 7 + .2
        a.shape(spline([(4 + cos(t - .22) * 11, -58 + sin(t - .22) * 11, 1), (4 + cos(t) * (21 + k % 2 * 4), -58 + sin(t) * (21 + k % 2 * 4), 1),
                        (4 + cos(t + .22) * 11, -58 + sin(t + .22) * 11, 1)], step=1.5), "#f0c060", "#c08a3a", w=1.2)
    a.shape(oval(4, -58, 11, 11), "#e8e0b0", "#c0a868", w=1.6)


def glowcap(a):
    a.glow(0, -26, 44, 40, CAVE["glow"], .5)
    for x, s, lean in ((-13, 14, -4), (14, 11, 5), (1, 21, 1)):
        capfungus(a, x, 2, s, ("#7ce8d4", "#3f9a92"), CAVE["stem"], lean, "#eafff6")


def potting_table(a):
    for x in (-28, 26):
        a.stroke([(x, 2), (x - 1, -26)], INK, 8, .1, .1)
        a.stroke([(x, 2), (x - 1, -26)], "#8a6450", 4.8, .1, .1)
    a.shape(hew([(-38, -26), (-37, -34), (37, -36), (36, -27)], 1.0), "#9a7058", "#6e4c40", w=1.6)
    a.shape(hew([(-24, -35), (-22, -52), (-2, -53), (0, -36)], 1.2), "#e8dcc0", "#b8aa90", w=1.4)
    for y in (-48, -44, -40):
        a.stroke([(-19, y), (-11, y - 1), (-5, y + .5)], INK, 1.3)
    a.shape(spline([(10, -35, 1), (7, -48), (24, -49), (21, -36, 1)], step=2), "#a5604a", "#764038", w=1.4)
    leaf(a, 15, -48, 18, -1.9, GLASS["leaf"][1], w=1.1)


def elder_cap(a):
    a.glow(0, -34, 46, 40, CAVE["glow"], .22)
    capfungus(a, 0, 2, 32, ("#8a7a9a", "#5e5272"), CAVE["stem"], -2)
    for x, y in ((-12, -18), (8, -26), (-2, -10)):
        a.stroke([(x, y), (x + 4, y + 3), (x + 2, y + 8)], "#6a6070", 1.6)
    a.stroke([(-20, 2), (-30, -6), (-28, -18)], "#c8bcae", 3.2, .6, .2)


def seedjar(a):
    a.shape(spline([(-15, 1, 1), (-18, -22), (-10, -34), (-11, -40, 1), (11, -41, 1), (10, -34), (18, -20), (14, 2, 1)], step=3),
            "#7aa8a4", "#567c7e", (-.2, -.1), w=1.8)
    a.shape(hew([(-12, -40), (-13, -48), (13, -49), (12, -41)], .8), "#a87058", "#7e4c40", w=1.4)
    a.glow(1, -18, 14, 14, "#fff0b0", .7)
    a.shape(oval(1, -16, 6, 8, turn=.4), "#e8d060", "#b09838", w=1.3)
    a.stroke([(2, -22), (7, -28), (4, -33)], "#6c8a3c", 2.6, .3, .2)


def sleeper(a):
    """A small stone figure curled on the cave floor."""
    a.shape(blob(0, -10, 26, 15, 9, 3, .12), "#8a828e", "#66606c", w=1.8)
    a.shape(oval(-18, -18, 11, 10, turn=.3), "#98909c", "#726c78", w=1.6)
    a.stroke([(-22, -18), (-18, -16), (-15, -18)], INK, 1.3)
    a.stroke([(-6, -16), (6, -6), (20, -10)], "#4c4854", 1.8)
    capfungus(a, 12, -18, 8, CAVE["cap"][1], CAVE["stem"], 3)


PROPS = {"planter": planter, "capstool": capstool, "valve0": lambda a: valve(a, 1), "valve1": lambda a: valve(a, 2), "valve2": lambda a: valve(a, 3),
         "cap0": lambda a: chorus(a, 0), "cap1": lambda a: chorus(a, 1), "cap2": lambda a: chorus(a, 2), "sunvalve": sunvalve, "glowcap": glowcap,
         "potting_table": potting_table, "elder_cap": elder_cap, "seedjar": seedjar, "sleeper": sleeper}
DOORS = {"arch_conservatory": arch_conservatory, "arch_mushrooms": arch_mushrooms}


def framed(out, name, draw, box):
    """A piece on a fixed canvas, so the game can anchor it without a manifest."""
    a = Pen()
    draw(a)
    write(out, name, a, box)


def build(out):
    for theme in ("conservatory", "mushrooms"):
        for room in ROOMS:
            paint_room(out, theme, room)
    for name, draw in PROPS.items():
        framed(out, name, draw, (-48, -90, 96, 100))
    for name, draw in DOORS.items():
        framed(out, name, draw, (-54, -90, 108, 100))
    return len(ROOMS) * 2 + len(PROPS) + len(DOORS)
