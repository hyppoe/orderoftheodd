"""Nowhere's residents. Each is drawn three times: at rest, blinking and speaking.
(0, 0) is where the feet meet the ground; everyone faces the viewer."""
from nowhere_kit import (Pen, spline, hew, oval, beam, lantern, icon, INK, PLUM, UMBER, CREAM, ROSE, MAUVE, CLAY, SAGE, STONE, WOOD,
                         GOLD, BANNER_PLUM, BANNER_WINE, LEAF, GLOW, GLOW_HOT)

WHITE = "#f7ecd6"
BLUSH = "#d98787"


def smooth(a, pts, pal, lift=(-.1, -.12), w=1.5):
    a.shape(spline(pts, step=2), pal[0], pal[1], lift, w=w)


def cut(a, pts, pal, lift=(-.1, -.12), w=1.4):
    a.shape(hew(pts, 1.1, 6), pal[0], pal[1], lift, w=w)


def feet(a, spread=8.0, y=0.0, colour=("#5c3a42", "#402a34")):
    for s, w in ((-1, 6.4), (1, 5.8)):
        x = s * spread
        smooth(a, [(x - w, y - 1), (x - w * .5, y - 5), (x + w * .6, y - 4.6), (x + w, y - .6), (x + w * .1, y + 1.6)], colour, w=1.2)


def arm(a, pts, colour, w=4.0):
    a.stroke(pts, INK, w + 2.6, .85, .65)
    a.stroke(pts, colour, w, .85, .65)


def eyes(a, x, y, gap, frame, r=2.4, ry=3.0, whites=False, brow=0.0, lids=False):
    for i, s in enumerate((-1, 1)):
        ex = x + s * gap + (0, .6)[i]
        size = r if s < 0 else r * .9
        if frame == 1:
            a.stroke([(ex - size - .6, y), (ex, y + 1.6), (ex + size + .6, y - .2)], INK, 1.8, .5, .5)
            continue
        if whites:
            a.shape(oval(ex, y, size + 2.0, ry + 1.8), WHITE, w=1.0)
        a.shape(oval(ex + .3 * whites, y + .2, size, ry if s < 0 else ry * .92), INK, w=0)
        a.fill(oval(ex - size * .35, y - ry * .42, size * .38, ry * .3), "#ffffff")
        if lids:
            a.stroke([(ex - size - 2, y - ry * .5), (ex, y - ry * .9), (ex + size + 2, y - ry * .55)], INK, 2.0, .6, .6)
        if brow:
            lift = 2.0 if frame == 2 else 0.0
            a.stroke([(ex - size - 1.4, y - ry - 3.4 - lift + brow * s), (ex + size + 1.4, y - ry - 3.4 - lift - brow * s)], INK, 1.9, .6, .6)


def mouth(a, x, y, frame, w=4.0, mood=1.0):
    if frame == 2:
        a.shape(spline([(x - w * .7, y - .6), (x, y - 1.6), (x + w * .75, y - .9), (x + w * .42, y + w * .75), (x - w * .3, y + w * .72)], step=1.2), "#6d2f42", w=1.1)
        a.fill(oval(x + w * .1, y + w * .42, w * .28, w * .18), BLUSH)
    else:
        a.stroke([(x - w, y - .4 * mood), (x - w * .2, y + 2.0 * mood), (x + w, y - 1.0 * mood)], INK, 1.7, .4, .4)


def cheeks(a, x, y, gap):
    a.fill(oval(x - gap, y, 3.2, 1.8), BLUSH, .55)
    a.fill(oval(x + gap, y - .5, 2.8, 1.6), BLUSH, .5)


# ---------------------------------------------------------------- the eight
def quill(a, f):
    """Clerk of restorations: a tall, stooped fountain pen who has read every form."""
    feet(a, 7)
    smooth(a, [(-13, -4), (-15, -30), (-10, -56), (3, -62), (13, -52), (15, -26), (12, -5), (0, -2)], ("#46507a", "#323a5e"))
    cut(a, [(-12, -27), (14, -30), (14, -23), (-12, -20)], GOLD)
    # Nib hat, split down the middle and tipped forward.
    smooth(a, [(-9, -60), (-7, -72), (1, -86), (7, -73), (10, -59), (1, -56)], ("#d8c9a2", "#ab9670"))
    a.stroke([(1, -84), (.6, -72), (.4, -66)], INK, 1.6, .2, .8)
    a.shape(oval(.6, -65, 2.0, 2.2), INK, w=0)
    smooth(a, [(-11, -55), (-12, -44), (-4, -36), (8, -38), (12, -48), (9, -56), (0, -59)], (WHITE, "#d9c6b4"), w=1.3)
    eyes(a, 0, -49, 5, f, 1.6, 1.9)
    for s in (-1, 1):
        a.stroke([(s * 5 - 4.6, -49), (s * 5 - 2, -53.4), (s * 5 + 3, -53), (s * 5 + 4.6, -48.6), (s * 5 + 2, -45), (s * 5 - 3, -45.4), (s * 5 - 4.6, -49)], "#8a5a30", 1.5, .8, .8)
    a.stroke([(-1, -50), (1, -51)], "#8a5a30", 1.4)
    mouth(a, .5, -41.5, f, 3.0, .6)
    arm(a, [(-12, -30), (-21, -22), (-18, -12)], "#46507a", 3.6)
    arm(a, [(12, -32), (20, -26), (17, -20)], "#46507a", 3.6)
    cut(a, [(10, -28), (24, -30), (26, -11), (12, -9)], CREAM, w=1.2)
    for y in (-24, -20, -16):
        a.stroke([(14, y), (18, y - .6), (22, y - .2)], "#7a5a68", 1.0)


def mortar(a, f):
    """A mason: a broad flowerpot with a sprout she insists is a helmet plume."""
    feet(a, 11, 0, ("#6a5048", "#4a3630"))
    smooth(a, [(-17, -8), (-22, -34), (-19, -40), (20, -42), (23, -36), (17, -7), (0, -3)], CLAY)
    cut(a, [(-24, -46), (23, -49), (25, -37), (-23, -34)], ("#c88a70", "#a0645a"))
    smooth(a, [(-17, -47), (-6, -51), (8, -50), (18, -48), (8, -44), (-9, -44)], ("#4e342e", "#3a2624"), w=1.0)
    a.stroke([(1, -48), (-1, -58), (3, -66)], LEAF[2], 2.8, .9, .5)
    for pts in ([(2, -62), (-9, -72), (-15, -66), (-7, -60)], [(3, -65), (10, -78), (18, -74), (12, -66)]):
        smooth(a, pts, LEAF, w=1.1)
    eyes(a, -1, -25, 7, f, 2.5, 2.8, brow=1.2)
    cheeks(a, -1, -19, 12)
    mouth(a, 0, -17, f, 5.0)
    cut(a, [(-15, -13), (13, -14), (12, -5), (-13, -4)], ("#7c8a7c", "#5c6a60"), w=1.1)
    arm(a, [(-20, -28), (-28, -18), (-24, -12)], "#a86a5c")
    arm(a, [(20, -30), (29, -28), (31, -36)], "#a86a5c")
    a.stroke([(31, -36), (33, -44)], WOOD[0], 3.6, .9, .9)
    cut(a, [(30, -45), (41, -58), (37, -44)], ("#aeb0bc", "#82849a"), w=1.1)


def pincushion(a, f):
    """Drill sergeant: round, stuffed, moustached and bristling."""
    feet(a, 12)
    for pts, c in (([(-12, -46), (-24, -68)], "#e3ae55"), ([(2, -52), (4, -74)], "#8fbcac"), ([(16, -46), (28, -64)], "#c9b8f0"), ([(-20, -34), (-34, -44)], "#d9a0b0")):
        a.stroke(pts, INK, 2.8, .9, .9)
        a.stroke(pts, "#cfd2dc", 1.2, .9, .9)
        a.shape(oval(pts[1][0], pts[1][1], 4.2, 4.0), c, w=1.1)
    smooth(a, [(-23, -12), (-25, -32), (-14, -48), (3, -52), (20, -45), (26, -28), (21, -10), (2, -4)], ("#a84b57", "#81343f"), (-.12, -.14), 1.7)
    for pts in ([(-9, -49), (-13, -38), (-12, -30)], [(10, -49), (16, -38), (17, -28)]):
        a.stroke(pts, "#5e2430", 1.4)
    eyes(a, 0, -30, 8, f, 2.2, 2.6, brow=-1.8)
    smooth(a, [(-16, -16), (-10, -23), (-1, -20), (8, -24), (16, -17), (6, -16), (0, -18), (-7, -15)], ("#5a3a38", "#3c2626"), w=1.0)
    if f == 2:
        mouth(a, 0, -13, f, 4.6)
    # Peaked cap and a whistle on a cord.
    cut(a, [(-12, -49), (-10, -59), (11, -61), (14, -50)], ("#55676a", "#3c4c52"))
    a.stroke([(-15, -48), (0, -51), (19, -48)], INK, 3.4, .5, .8)
    a.stroke([(-11, -10), (2, -5), (12, -11)], GOLD[0], 1.4)
    a.shape(oval(3, -5, 3.6, 2.8), GOLD[0], GOLD[1], w=1.0)
    arm(a, [(-23, -26), (-31, -20), (-27, -14)], "#a84b57")
    arm(a, [(23, -28), (32, -36), (28, -46)], "#a84b57")


def posy(a, f):
    """Sells growing things. A watering can with a straw hat and opinions about soil."""
    feet(a, 8)
    a.stroke([(13, -34), (26, -38), (32, -52)], INK, 8.4, .9, .9)
    a.stroke([(13, -34), (26, -38), (32, -52)], "#7fa79c", 5.4, .9, .9)
    smooth(a, [(27, -55), (37, -59), (40, -52), (31, -48)], ("#7fa79c", "#5d8279"), w=1.1)
    smooth(a, [(-16, -5), (-18, -28), (-13, -40), (13, -41), (18, -27), (15, -5), (0, -2)], ("#8fbcac", "#669287"))
    a.stroke([(-15, -22), (-27, -30), (-24, -44), (-12, -40)], INK, 6.6, .9, .9)
    a.stroke([(-15, -22), (-27, -30), (-24, -44), (-12, -40)], "#7fa79c", 3.8, .9, .9)
    eyes(a, 0, -27, 6.4, f, 2.3, 3.0)
    cheeks(a, 0, -20, 11)
    mouth(a, 0, -19, f, 4.0)
    smooth(a, [(-15, -12), (0, -14), (15, -12), (13, -5), (0, -3), (-13, -5)], ("#e6c9a2", "#c29d86"), w=1.1)
    a.shape(oval(-1, -8, 3.0, 2.8), "#c4909a", w=.9)
    smooth(a, [(-28, -40), (-10, -46), (14, -47), (29, -42), (10, -37), (-11, -36)], ("#d9b36a", "#b58a48"), (-.04, -.2))
    smooth(a, [(-12, -44), (-9, -56), (2, -60), (12, -55), (13, -44), (0, -42)], ("#e2bd74", "#b58a48"))
    cut(a, [(-12, -47), (13, -48), (13, -43), (-12, -42)], BANNER_WINE, w=1.0)
    for x, y, c in ((9, -50, "#e59aa8"), (15, -46, "#e8d2a0")):
        a.shape(oval(x, y, 4.2, 3.8), c, w=1.0)
        a.fill(oval(x, y, 1.4, 1.3), GOLD[0])


def orrin(a, f):
    """Lamplighter: a walking lantern in a long coat, carrying the pole."""
    a.glow(-1, -46, 40, 40, GLOW, .5)
    feet(a, 7)
    a.stroke([(22, 0), (24, -40), (25, -82)], INK, 5.4, .9, .9)
    a.stroke([(22, 0), (24, -40), (25, -82)], WOOD[0], 3.0, .9, .9)
    a.stroke([(25, -82), (33, -88), (36, -80)], INK, 2.8)
    a.shape(oval(36, -77, 3.2, 3.8), GLOW_HOT, w=1.0)
    smooth(a, [(-15, -2), (-12, -20), (-9, -32), (9, -33), (13, -18), (16, -2), (2, -6)], ("#4c3d66", "#362a4c"))
    a.stroke([(0, -30), (1, -18), (-1, -6)], GOLD[1], 1.4)
    cut(a, [(-13, -34), (-16, -57), (14, -59), (12, -35)], (GLOW, "#eea24e"), (-.16, -.1), 1.8)
    a.grad(hew([(-13, -34), (-16, -57), (14, -59), (12, -35)], 1.1, 6), [(0, GLOW_HOT, .1), (.55, GLOW_HOT, .8), (1, "#f0944a", .3)])
    for x in (-10, 9):
        a.stroke([(x, -35), (x - 1, -57)], "#8a4a2c", 1.8, .9, .9)
    cut(a, [(-20, -57), (-3, -72), (18, -60)], PLUM)
    a.stroke([(-4, -70), (-2, -78), (4, -77)], INK, 2.4)
    cut(a, [(-16, -36), (15, -37), (13, -30), (-13, -29)], PLUM, w=1.1)
    eyes(a, -1, -48, 5.4, f, 2.1, 2.8)
    mouth(a, -1, -41, f, 3.4)
    arm(a, [(-9, -28), (-19, -20), (-15, -13)], "#4c3d66", 3.8)
    arm(a, [(9, -28), (18, -25), (22, -30)], "#4c3d66", 3.8)


def pim(a, f):
    """A very small person in a paper crown, one sock of a cape, and no patience."""
    feet(a, 5.5)
    smooth(a, [(-11, -18), (-19, -4), (-6, -8), (2, -2), (8, -9), (18, -5), (10, -20)], ("#7a4e86", "#5a3664"), w=1.2)
    smooth(a, [(-8, -3), (-9, -16), (0, -20), (9, -16), (8, -3), (0, -1)], SAGE)
    smooth(a, [(-15, -28), (-13, -42), (-2, -46), (12, -42), (15, -29), (8, -18), (-7, -17)], ("#c9b8f0", "#9d8ac8"), (-.12, -.12), 1.6)
    cut(a, [(-11, -41), (-12, -55), (-6, -47), (-1, -58), (4, -47), (11, -54), (11, -42)], GOLD, w=1.2)
    eyes(a, 0, -31, 6.4, f, 3.0, 3.8, whites=True)
    mouth(a, 0, -22.5, f, 3.0, .8)
    cheeks(a, 0, -25, 11)
    arm(a, [(-8, -14), (-16, -10), (-15, -5)], "#c9b8f0", 2.8)
    arm(a, [(8, -15), (17, -18), (21, -26)], "#c9b8f0", 2.8)
    a.stroke([(21, -26), (24, -34), (22, -42)], INK, 1.1, .8, .8)
    cut(a, [(15, -44), (22, -52), (29, -43), (22, -37)], ("#e59aa8", "#c06c80"), w=1.0)


def bell(a, f):
    """The oldest voice in town: a dented hand bell, shawled and half asleep."""
    feet(a, 9)
    a.stroke([(1, -44), (-1, -56), (3, -66)], INK, 9.6, .9, .9)
    a.stroke([(1, -44), (-1, -56), (3, -66)], WOOD[0], 6.6, .9, .9)
    a.shape(oval(3, -68, 6.4, 5.6), WOOD[0], WOOD[1])
    smooth(a, [(-22, -5), (-17, -16), (-14, -38), (-6, -48), (8, -48), (16, -37), (19, -17), (25, -7), (2, -3)], ("#b9924e", "#8c6a38"), (-.14, -.08), 1.7)
    a.stroke([(-9, -40), (-12, -28), (-12, -18)], "#e8cc88", 2.6, .2, .2)
    a.stroke([(11, -22), (14, -16), (12, -12)], "#6e5030", 1.4)
    eyes(a, 0, -30, 6.4, f, 2.0, 2.0, lids=True)
    for s in (-1, 1):
        smooth(a, [(s * 2, -40), (s * 9, -42), (s * 13, -36), (s * 7, -37)], (WHITE, "#cbbfb0"), w=.9)
    mouth(a, 0, -20, f, 3.6, .5)
    smooth(a, [(-20, -13), (-8, -17), (0, -10), (9, -18), (22, -13), (14, -4), (0, -2), (-13, -4)], BANNER_PLUM, (-.06, -.16), 1.3)
    a.stroke([(-14, -8), (-8, -6)], GOLD[1], 1.2)
    a.stroke([(7, -6), (14, -9)], GOLD[1], 1.2)
    a.stroke([(27, 0), (25, -20), (22, -26), (26, -28)], INK, 4.6, .9, .9)
    a.stroke([(27, 0), (25, -20), (22, -26), (26, -28)], WOOD[0], 2.2, .9, .9)


def marlow(a, f):
    """A traveller who has been about to leave for years: a snail under a suitcase."""
    smooth(a, [(-30, -2), (-24, -10), (-4, -13), (16, -12), (22, -24), (26, -38), (38, -38), (40, -24), (34, -8), (20, 0), (-10, 2)], ("#a8b487", "#7f8c66"))
    for x, tx, ty in ((29, 24, -54), (36, 42, -53)):
        a.stroke([(x, -37), (tx, ty)], INK, 5.4, .9, .9)
        a.stroke([(x, -37), (tx, ty)], "#a8b487", 3.0, .9, .9)
        a.shape(oval(tx, ty - 2, 4.8, 4.8), WHITE, w=1.1)
        if f == 1:
            a.stroke([(tx - 3.4, ty - 2), (tx + 3.4, ty - 1.4)], INK, 1.8)
        else:
            a.shape(oval(tx + .8, ty - 1.6, 2.0, 2.4), INK, w=0)
    mouth(a, 32, -26, f, 3.6, .8)
    cheeks(a, 32, -30, 6)
    cut(a, [(-27, -10), (-30, -47), (13, -50), (16, -12)], ("#a5704e", "#7e4e3e"), (-.06, -.1), 1.7)
    cut(a, [(-20, -49), (-18, -56), (-2, -57), (0, -50)], ("#6b4038", "#4d2c2c"), w=1.1)
    for x in (-18, 3):
        cut(a, [(x, -49), (x + 6, -49.4), (x + 7, -11), (x + 1, -10.6)], ("#6b4038", "#4d2c2c"), w=1.0)
    for x, y, c in ((-9, -34, "#8fbcac"), (-12, -19, "#d9a0b0")):
        a.shape(oval(x, y, 6, 5), c, w=1.0)
    icon(a, -9, -34, 3.6, "star")
    a.stroke([(-32, -44), (-38, -36), (-35, -30)], INK, 1.6)
    a.shape(oval(-35, -26, 4, 4.4), GOLD[0], GOLD[1], w=1.0)


FOLK = {"quill": quill, "mortar": mortar, "pincushion": pincushion, "posy": posy, "orrin": orrin, "pim": pim, "bell": bell, "marlow": marlow}


def build(manifest):
    for name, draw in FOLK.items():
        for frame in range(3):
            pen = Pen()
            draw(pen, frame)
            pen.save(f"folk_{name}{frame}", manifest)
