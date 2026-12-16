"""Nowhere's reusable pieces: planting, street furniture, the fountain, bridges, the
training yard, old fragments, water and sky. (0, 0) is where each meets the ground."""
from math import cos, pi, sin

from nowhere_kit import (Pen, spline, hew, oval, arch, crown, scallop, beam, stones, window, banner, icon, lantern, vine,
                         shrub, planter, barrel, crate, gear, roof, awning,
                         INK, PLUM, SLATE, ROSE_ROOF, UMBER, TEAL_ROOF, MOSS_ROOF, CREAM, ROSE, MAUVE, CLAY, STONE, WOOD,
                         GOLD, BANNER_PLUM, BANNER_WINE, LEAF, PINE, BLOSSOM, AUTUMN, GLOW, GLOW_HOT)

FORMS = ([1.0, .9, 1.08, .86, .96, 1.1, .9, 1.02], [.92, 1.06, .9, 1.1, .94, .88, 1.04, .98], [1.06, .92, 1.0, 1.1, .9, .96, 1.04, .9])


def trunk(a, lean, h, thick):
    pts = [(-thick, 0, 1), (-thick * .5 + lean * .3, -h * .4), (-thick * .42 + lean, -h), (thick * .42 + lean, -h - 2), (thick * .55 + lean * .3, -h * .45), (thick * 1.2, 1, 1), (thick * .2, -3)]
    a.shape(spline(pts, step=3), "#7d5248", "#5a3a3a", (-.2, -.03))
    a.stroke([(-thick * .2, -4), (-thick * .1 + lean * .4, -h * .5), (lean, -h * .85)], "#482c30", 1.6)


def round_tree(a, pal, seed=0, lean=5, high="#aab476"):
    trunk(a, lean, 62, 9)
    clumps = [(-32 + lean, -78, 34, 29), (36 + lean, -86, 34, 31), (2 + lean, -122, 48, 40), (-12 + lean, -78, 38, 26), (22 + lean, -70, 32, 24)]
    for k, (x, y, rx, ry) in enumerate(clumps):
        a.shape(crown(x, y, rx, ry, FORMS[(k + seed) % 3], 9), pal[0] if k in (2, 3) else pal[1], pal[2], (-.09, -.15), w=1.5)
        for i, (u, v) in enumerate(((-.5, -.3), (-.14, -.55), (.24, -.2), (-.3, .2))):
            if (i + k + seed) % 3 == 0:
                continue
            px, py = x + u * rx, y + v * ry
            if i % 2:
                a.stroke([(px - 5, py - 2), (px, py + 2), (px + 6, py - 4)], pal[2], 1.4)
            else:
                a.shape(spline([(px - 7, py, 1), (px - 1, py - 5), (px + 8, py - 4, 1), (px + 1, py + 2)], step=1.5), high, w=0)


def pine(a, pal=PINE, s=1.0, lean=3):
    trunk(a, lean * .4, 30 * s, 6 * s)
    tiers = [(-22, 44, 40), (-52, 37, 42), (-82, 29, 40), (-110, 20, 38)]
    for k, (y, half, tall) in enumerate(tiers):
        x = lean * k * .7
        y, half, tall = y * s, half * s, tall * s
        pts = [(x - half, y + 3, 1), (x - half * .55, y - tall * .3), (x - half * .18, y - tall * .72), (x + 1 + lean * .5, y - tall, 1),
               (x + half * .26, y - tall * .64), (x + half * .62, y - tall * .26), (x + half * 1.04, y, 1), (x + half * .58, y - 1),
               (x + half * .34, y + 9 * s, 1), (x + half * .06, y + 1), (x - half * .24, y + 10 * s, 1), (x - half * .5, y), (x - half * .78, y + 8 * s, 1)]
        a.shape(spline(pts, step=3), pal[0] if k % 2 == 0 else pal[1], pal[2], (-.14, -.04), w=1.4)
        a.stroke([(x - half * .4, y - tall * .18), (x - half * .16, y - tall * .34), (x - half * .02, y - tall * .14)], "#80987a", 1.3)


def cypress(a):
    trunk(a, 1, 18, 5)
    pts = [(-4, -14, 1), (-21, -46), (-17, -92), (-7, -132), (7, -158, 1), (8, -132), (19, -96), (22, -50), (8, -14, 1)]
    a.shape(spline(pts, step=3), PINE[0], PINE[2], (-.2, -.02), w=1.5)
    for y, x in ((-36, -8), (-62, 6), (-88, -6), (-114, 3), (-50, -2)):
        a.stroke([(x - 8, y - 6), (x, y + 2), (x + 7, y - 8)], "#2e3c3c", 1.5)


def bare_tree(a):
    trunk(a, -4, 58, 8)
    for pts, w in (([(-5, -50), (-26, -82), (-22, -108), (-34, -128)], 7), ([(-6, -56), (12, -90), (32, -100), (40, -124)], 6),
                   ([(-24, -84), (-44, -90), (-56, -106)], 4), ([(14, -90), (10, -116), (18, -140)], 4), ([(32, -100), (50, -100), (60, -112)], 3)):
        a.stroke(pts, INK, w + 2.4, .9, .2)
        a.stroke(pts, "#7d5248", w, .9, .2)


def flowers(a, colour="#e59aa8"):
    shrub(a, 0, 3, 24, 11, LEAF, None, 1)
    for x, y, h in ((-18, -4, 12), (-7, -8, 18), (5, -6, 14), (15, -5, 19), (0, -2, 9)):
        a.stroke([(x, y), (x + 1.5, y - h * .5), (x + .5, y - h)], LEAF[2], 1.6)
        a.shape(oval(x + .5, y - h, 4.2, 3.6), colour, w=.8)
        a.fill(oval(x + .5, y - h, 1.4, 1.2), GOLD[0])


def rocks(a):
    for x, y, rx, ry in ((-10, 0, 20, 14), (14, 3, 15, 10), (2, -9, 12, 10)):
        a.shape(spline([(x - rx, y), (x - rx * .6, y - ry), (x + rx * .2, y - ry * 1.1), (x + rx, y - ry * .3), (x + rx * .7, y + ry * .25), (x - rx * .5, y + ry * .3)], step=2), STONE[0], STONE[1], (-.14, -.16))
    a.stroke([(-20, -4), (-12, -8), (-6, -6)], STONE[2], 1.3)


def tuft_piece(a):
    for x, h, b in ((-12, 16, -6), (-6, 24, -3), (0, 30, 2), (6, 22, 5), (12, 15, 8), (-2, 18, -8)):
        a.shape(spline([(x - 2.6, 1, 1), (x + b * .4, -h * .6), (x + b, -h, 1), (x + 2.6, -h * .42), (x + 3, 1, 1)], step=2), LEAF[0], LEAF[1], (-.3, -.02), w=1.0)


def reeds(a):
    for x, h, b in ((-14, 40, -8), (-6, 58, -3), (3, 46, 3), (11, 62, 6), (18, 34, 10)):
        a.stroke([(x, 0), (x + b * .3, -h * .55), (x + b, -h)], LEAF[1], 2.6, .9, .3)
        if h > 40:
            a.shape(oval(x + b, -h - 3, 3.4, 9), "#9a6a50", "#70483c", w=1.0)


# ================================================================= street furniture
def lamppost(a):
    a.glow(0, -82, 62, 62, GLOW, .42)
    a.shape(spline([(-12, 0, 1), (-9, -8), (9, -9), (12, 0, 1), (0, 3)], step=2), STONE[0], STONE[1])
    a.shape(spline([(-3.6, -7, 1), (-2.6, -40), (-3, -72, 1), (3, -73, 1), (3.4, -40), (4, -8, 1)], step=3), "#5a3e58", "#402a42", (-.3, 0), w=1.2)
    a.stroke([(-9, -66), (0, -60), (10, -68)], INK, 2.4)
    lantern(a, 0, -86, 1.15, False)


def lamppost_twin(a):
    a.glow(-20, -84, 46, 46, GLOW, .42)
    a.glow(20, -86, 46, 46, GLOW, .42)
    a.shape(spline([(-13, 0, 1), (-9, -9), (10, -10), (13, 0, 1), (0, 3)], step=2), STONE[0], STONE[1])
    a.shape(spline([(-4, -8, 1), (-3, -70), (-3, -104, 1), (3, -105, 1), (3.6, -60), (4.4, -9, 1)], step=3), "#5a3e58", "#402a42", (-.3, 0), w=1.2)
    for x, y in ((-20, -92), (20, -95)):
        a.stroke([(0, -96), (x * .6, -108), (x, y - 8)], INK, 3.2, .9, .6)
        lantern(a, x, y + 4, 1.0, False)
    a.shape(oval(1, -110, 4, 5), GOLD[0], GOLD[1])


def banner_pole_a(a):
    beam(a, 0, 0, 1, -112, 6)
    a.shape(oval(1, -116, 5, 5), GOLD[0], GOLD[1])
    banner(a, 2, -100, 28, 64, BANNER_PLUM, "star")


def banner_pole_b(a):
    beam(a, 0, 0, -1, -106, 6)
    a.shape(oval(-1, -110, 5, 5), GOLD[0], GOLD[1])
    banner(a, 0, -94, 26, 56, BANNER_WINE, "eye")


def bench(a):
    for x in (-27, 24):
        beam(a, x, 1, x + 1, -22, 6)
    beam(a, -34, -14, 32, -16, 8)
    beam(a, -33, -28, 33, -31, 7)
    beam(a, -31, -38, 31, -40, 6)
    for x in (-30, 29):
        beam(a, x, -14, x + 2, -42, 4.6)


def barrels(a):
    barrel(a, -12, 0, 1.0)
    barrel(a, 14, 3, .85)
    crate(a, 0, -22, .7, 1)


def crates(a):
    crate(a, -14, 0, 1.0, 1)
    crate(a, 15, 2, .85)
    crate(a, -4, -26, .9, -2)


def cart(a):
    beam(a, 30, -18, 62, -4, 5)
    a.shape(hew([(-36, -34), (34, -38), (30, -14), (-32, -12)], 1.6), WOOD[0], WOOD[1])
    for x in (-16, 2, 18):
        a.stroke([(x, -34), (x - 1, -14)], WOOD[2], 1.6)
    for x, y, c in ((-20, -40, "#c98d5a"), (-4, -43, "#b8606a"), (14, -41, "#8aa08c"), (-10, -50, "#c98d5a")):
        a.shape(oval(x, y, 9, 8), c, INK, (-.3, -.3), w=1.1)
    for x in (-22, 18):
        a.shape(oval(x, -9, 12, 12), WOOD[1], WOOD[2])
        a.shape(oval(x, -9, 7, 7), "#b98a68", w=.9)
        for t in (0, 1.1, 2.2):
            a.stroke([(x - cos(t) * 7, -9 - sin(t) * 7), (x + cos(t) * 7, -9 + sin(t) * 7)], WOOD[2], 1.6, .9, .9)


def stall(a, cloth=BANNER_WINE, goods=("#c98d5a", "#8aa08c", "#b8606a", "#6c7fa0")):
    for x, h in ((-52, 80), (50, 84)):
        beam(a, x, 0, x + 1, -h, 6.5)
    a.shape(hew([(-56, -36), (54, -39), (52, -8), (-54, -6)], 1.6), WOOD[0], WOOD[1])
    a.stroke([(-52, -22), (50, -24)], WOOD[2], 1.8)
    for i, x in enumerate((-38, -16, 8, 30)):
        a.shape(spline([(x - 9, -37, 1), (x - 7, -48), (x, -53), (x + 8, -46), (x + 9, -38, 1)], step=1.5), goods[i], INK, (0, -.3), w=1.0)
    awning(a, -66, 66, -76, 24, cloth, CREAM, 7, 13)
    lantern(a, 34, -62, .8)


def stall_b(a):
    stall(a, BANNER_PLUM, ("#e59aa8", "#e0a244", "#7c9a8a", "#c9b8f0"))


def signpost(a):
    beam(a, 0, 1, -2, -68, 7)
    a.shape(hew([(-30, -66), (24, -70), (36, -60), (24, -50), (-29, -52)], 1.2), "#a5704e", "#7e4e3e")
    a.shape(hew([(-26, -46), (-38, -38), (-26, -28), (24, -31), (23, -46)], 1.2), "#a5704e", "#7e4e3e")
    for y in (-61, -38):
        a.stroke([(-16, y), (-4, y - 2), (8, y), (18, y - 1)], INK, 1.6)


def pillar(a):
    a.shape(hew([(-13, 0), (-10, -42), (10, -44), (13, -1)], 1.4), STONE[0], STONE[1], (-.2, -.03))
    a.shape(hew([(-17, -42), (-14, -52), (15, -54), (17, -44)], 1), "#b9a5b2", STONE[1])
    a.shape(oval(0, -59, 8, 8), STONE[0], STONE[1])
    a.stroke([(-7, -22), (-2, -26), (5, -21)], STONE[2], 1.2)


def fence_h(a):
    for x, h in ((-42, 34), (-1, 30), (40, 35)):
        beam(a, x, 2, x + .8, -h, 8)
        a.shape(oval(x + 1, -h - 3, 5, 4), WOOD[0], WOOD[1], w=1.0)
    beam(a, -44, -24, 42, -26, 6)
    beam(a, -43, -11, 41, -10, 5)


def fence_v(a):
    beam(a, 0, -2, 0, -46, 6)
    for y in (2, -36):
        beam(a, 0, y + 2, .6, y - 30, 8)
        a.shape(oval(.6, y - 33, 5, 4), WOOD[0], WOOD[1], w=1.0)


def rail_h(a):
    """A stone balustrade for terrace and cliff edges."""
    for i, x in enumerate((-36, -18, 0, 18, 36)):
        h = (18, 20, 17, 19, 18)[i]
        a.shape(spline([(x - 4, 0, 1), (x - 6, -h * .4), (x - 3, -h, 1), (x + 3, -h - 1, 1), (x + 6, -h * .42), (x + 4, -1, 1)], step=2), STONE[0], STONE[1], (-.2, -.02), w=1.0)
    a.shape(hew([(-46, -19), (-45, -28), (46, -29), (45, -20)], 1.2), "#bba7b4", STONE[1], (-.02, -.3))


def garden(a):
    """A raised bed of crooked vegetables."""
    a.shape(hew([(-52, -26), (50, -30), (54, 2), (-50, 6)], 2), "#6e4a42", "#553638")
    for row, y in enumerate((-18, -5)):
        for i, x in enumerate((-38, -18, 2, 22, 40)):
            if (i + row) % 3 == 0:
                a.shape(oval(x, y - 3, 8, 7), "#c98548", "#9a5e34", w=1.0)
                a.stroke([(x, y - 9), (x - 3, y - 16)], LEAF[1], 2.0)
            else:
                shrub(a, x, y + 3, 8, 7, LEAF, None, i)
    beam(a, -54, 4, 56, 0, 5)


def clothesline(a):
    for x in (-58, 56):
        beam(a, x, 0, x + 2, -70, 5)
    a.stroke([(-56, -66), (-20, -56), (20, -55), (58, -67)], INK, 1.3, .9, .9)
    for x, y, w, c in ((-40, -61, 18, "#c9798a"), (-14, -56, 22, "#e6c9a2"), (16, -55, 14, "#7c9a8a"), (36, -60, 16, "#9d7690")):
        a.shape(hew([(x, y), (x + w, y + 1), (x + w - 2, y + 25), (x + w * .5, y + 22), (x + 1, y + 26)], 1.4), c, INK, (0, -.22), w=1.0)


def mailbox(a):
    beam(a, 0, 0, 1, -34, 6)
    a.shape(spline([(-14, -32, 1), (-14, -48), (-2, -55), (13, -49), (14, -34, 1)], step=2), ROSE_ROOF[0], ROSE_ROOF[1])
    a.stroke([(-7, -42), (6, -43)], INK, 2.0)
    a.shape(hew([(12, -48), (22, -52), (22, -44), (12, -42)], .5, 3), GOLD[0], GOLD[1], w=.9)


# ================================================================= training yard
def target(a):
    for x in (-18, 18):
        beam(a, x, 2, x * .2, -44, 5)
    a.shape(oval(0, -46, 27, 28), "#d8b98a", "#b4906a", (-.1, -.1))
    a.shape(oval(1, -46, 19, 20), "#a84a54", "#823844", (-.1, -.1), w=1.0)
    a.shape(oval(0, -45, 11, 12), CREAM[0], CREAM[1], w=1.0)
    a.shape(oval(1, -46, 4, 4), "#a84a54", w=.8)
    a.stroke([(8, -52), (26, -66)], INK, 2.2, .9, .9)
    for t in (-.3, .35):
        a.stroke([(26, -66), (28 + t * 8, -74 + t * 8)], "#e6c9a2", 3.0)


def rack(a):
    for x in (-30, 30):
        beam(a, x, 2, x, -46, 6)
    beam(a, -36, -38, 36, -40, 5)
    beam(a, -36, -12, 36, -13, 5)
    for x, top, head in ((-18, -66, "#9a98a8"), (-2, -72, "#c48a58"), (14, -62, "#9a98a8")):
        beam(a, x, -4, x + 4, top, 3.6)
        a.shape(spline([(x + 4, top - 14, 1), (x + 10, top - 2), (x + 4, top + 4), (x - 2, top - 2)], step=2), head, "#66627a", w=1.0)


def training_arch(a):
    """The yard's gate: two posts, a crooked lintel and the Order's pennants."""
    for x, h in ((-62, 120), (62, 114)):
        stones(a, x - 14, x + 14, 2, 14)
        beam(a, x, -6, x + x * .03, -h, 13)
    a.shape(spline([(-78, -112, 1), (-40, -132), (2, -138), (44, -128), (80, -106, 1), (76, -92, 1), (40, -110), (2, -118), (-38, -112), (-74, -96, 1)], step=3), UMBER[0], UMBER[1])
    a.shape(oval(1, -130, 17, 16), GOLD[0], GOLD[1])
    icon(a, 1, -130, 10, "hammer", ("#7a4a6c", "#5a3050", "#3c2038"))
    for x, pal in ((-40, BANNER_WINE), (-4, BANNER_PLUM), (34, BANNER_WINE)):
        banner(a, x, -108 + abs(x) * .12, 18, 30, pal, "star", pole=False)


# ================================================================= fountain and bridges
def fountain(a):
    """The city's fountain: a small hooded figure holding a lamp nobody lit, on two basins."""
    base = [(-108, -22, 1), (-86, -52), (-30, -68), (40, -66), (96, -46), (108, -18, 1), (84, 12), (28, 30), (-40, 28), (-92, 8)]
    a.shape(spline(base, step=3), "#c3b0bc", "#9a8596", (-.05, -.2), w=1.8)
    water = [(-90, -24), (-70, -46), (-24, -57), (34, -55), (80, -40), (91, -20), (70, 2), (22, 16), (-32, 15), (-74, -2)]
    a.shape(spline(water, step=3), "#86b4c8", "#4e6e90", (-.05, -.22), w=1.2)
    front = [(-108, -20, 1), (-92, 8), (-40, 28), (28, 30), (84, 12), (108, -18, 1), (104, 10), (82, 36), (28, 54), (-42, 52), (-92, 32), (-105, 8)]
    a.shape(spline(front, step=3), "#b19cab", "#8a7488", (-.02, -.14), w=1.8)
    for x, y, h in ((-74, 26, 18), (-36, 40, 22), (6, 46, 23), (48, 42, 20), (82, 26, 17)):
        a.stroke([(x, y - 3), (x + 1.5, y + h * .5)], "#6e586e", 1.6)
    a.stroke([(-102, 4), (-42, 32), (30, 34), (100, 0)], "#d8c6d0", 2.0)
    a.shape(spline([(-20, -30, 1), (-15, -64), (-19, -88, 1), (18, -90, 1), (15, -60), (23, -28, 1), (2, -20)], step=3), "#c3b0bc", "#917c90", (-.2, -.02))
    bowl = [(-56, -100, 1), (-20, -112), (26, -110), (58, -98, 1), (36, -80), (2, -74), (-34, -82)]
    a.shape(spline(bowl, step=3), "#c9b6c0", "#97839a", (-.02, -.24))
    a.shape(spline([(-46, -100), (-18, -107), (22, -106), (47, -98), (16, -91), (-22, -92)], step=3), "#9cc8d8", "#6488a4", w=1.0)
    # The statue: a small hooded figure, its lamp held a little too high.
    cloak = [(-19, -102, 1), (-15, -128), (-18, -146), (-4, -168, 1), (13, -152), (12, -132), (21, -103, 1), (2, -98)]
    a.shape(spline(cloak, step=3), "#d8c8d0", "#a5909f", (-.22, -.06), w=1.6)
    a.shape(oval(-2, -148, 8, 9), "#7c6880", w=1.0)
    a.stroke([(-5, -149), (-4, -147)], "#f2e8ee", 2.4)
    a.stroke([(2, -150), (3, -148)], "#f2e8ee", 2.4)
    arm = [(8, -126), (24, -142), (28, -172)]
    a.stroke(arm, INK, 11.0, .9, .7)
    a.stroke(arm, "#d8c8d0", 8.0, .9, .65)
    a.glow(27, -182, 42, 42, GLOW, .6)
    lantern(a, 27, -184, .9, False)
    a.stroke([(-9, -122), (-4, -110), (-7, -100)], "#8a748a", 1.4)


def fountain_water(a, phase):
    """One frame of the falling water, laid over the fountain."""
    for i, (x0, x1) in enumerate(((-52, -74), (-30, -40), (34, 46), (52, 72))):
        top = -97 - (i % 2) * 2
        mid = (x1, top + 22)
        a.stroke([(x0, top), ((x0 + x1) * .5 - 1, top + 6), mid, (x1 + (1 if x1 > 0 else -1), -38)], "#d4f0f8", 4.6 - (i % 2), .8, .5, opacity=.75)
        for k in range(3):
            u = ((k + phase / 3) % 3) / 3
            a.fill(oval((x0 + x1) * .5 + (x1 - x0) * u * .5, top + 4 + u * 56, 1.6, 3.4), "#ffffff", .85)
    for x, y in ((-72, -32), (-40, -28), (44, -28), (70, -32)):
        r = 6 + phase * 3.2
        a.stroke([(x - r, y), (x, y - r * .34), (x + r, y), (x, y + r * .34), (x - r * .7, y + 1)], "#e8f8ff", 1.6, .2, .2, opacity=max(0.15, .8 - phase * .22))


def bridge_h(a, length=190.0):
    """A humped wooden bridge walked from west to east, over water running north to south."""
    half = length * .5

    def deck(y0, lift=14):
        return [(-half, y0), (-half * .4, y0 - lift), (half * .4, y0 - lift - 1), (half, y0 - 1)]
    a.shape(spline([(*p, 1) if i in (0, 3) else p for i, p in enumerate(deck(-46))] + [(*p, 1) if i in (0, 3) else p for i, p in enumerate(deck(40)[::-1])], step=4), "#a5704e", "#7e4e3e", (-.02, -.04), w=1.8)
    x = -half + 8
    i = 0
    while x < half - 6:
        lift = 14 * min(1.0, (1 - abs(x) / half) * 1.8)
        a.stroke([(x + (i % 3), -45 - lift), (x - (i % 2), 39 - lift)], "#5f3c36", 1.6, .6, .6)
        x += (13, 16, 11, 15)[i % 4]
        i += 1
    a.shape(spline([(-half, 40, 1), (-half * .4, 26), (half * .4, 25), (half, 39, 1), (half, 52, 1), (half * .5, 42), (0, 54), (-half * .5, 42), (-half, 53, 1)], step=4), WOOD[1], WOOD[2], w=1.6)
    for y0 in (-46, 40):
        for k, x in enumerate((-half + 6, -half * .34, half * .36, half - 6)):
            lift = 12 if abs(x) < half * .5 else 2
            beam(a, x, y0 - lift + 2, x + .6, y0 - lift - 27 - (k % 2) * 3, 7)
            a.shape(oval(x + .6, y0 - lift - 31 - (k % 2) * 3, 5, 4), GOLD[0], GOLD[1], w=1.0)
        a.stroke([(-half + 5, y0 - 24), (-half * .34, y0 - 34), (0, y0 - 37), (half * .36, y0 - 35), (half - 6, y0 - 25)], INK, 7.4, .9, .9)
        a.stroke([(-half + 5, y0 - 24), (-half * .34, y0 - 34), (0, y0 - 37), (half * .36, y0 - 35), (half - 6, y0 - 25)], "#a5704e", 4.6, .9, .9)


def bridge_v(a, length=170.0):
    """A stone footbridge walked from north to south."""
    half = length * .5
    deck = [(-52, -half, 1), (52, -half - 2, 1), (58, -half * .2), (50, half, 1), (-50, half + 2, 1), (-57, half * .1)]
    a.shape(spline(deck, step=4), "#b89aa0", "#94788a", (-.04, -.02), w=1.8)
    y = -half + 14
    i = 0
    while y < half - 8:
        a.stroke([(-46, y + (i % 2) * 2), (-6, y - 2), (46, y + 1)], "#7a5e70", 1.5, .4, .4)
        a.stroke([((-20, 12, -2, 24)[i % 4], y), ((-19, 13, -3, 23)[i % 4], y + 15)], "#7a5e70", 1.3)
        y += (17, 20, 15)[i % 3]
        i += 1
    for side in (-1, 1):
        x = side * 56
        a.shape(spline([(x - 7, -half + 2, 1), (x + 7, -half, 1), (x + 10, 0), (x + 7, half, 1), (x - 7, half + 2, 1), (x - 3, 0)], step=4), STONE[0], STONE[1])
        for y in (-half - 2, half - 4):
            a.shape(hew([(x - 10, y + 12), (x - 9, y - 18), (x + 9, y - 19), (x + 10, y + 11)], 1.2), "#b9a5b2", STONE[1])
            lantern(a, x, y - 30, .8)


# ================================================================= old things
def column_stump(a):
    old = ("#b4aabc", "#8c829a", "#655c76")
    a.shape(spline([(-18, 0, 1), (-15, -30), (-17, -52), (-8, -44, 1), (-3, -58), (6, -49, 1), (16, -56), (15, -26), (19, -1, 1), (0, 4)], step=2), old[0], old[1], (-.18, -.03))
    for x in (-8, 1, 10):
        a.stroke([(x, -3), (x - 1, -40)], old[2], 1.5)
    a.shape(hew([(16, 6), (18, -8), (40, -10), (42, 4)], 1.4), old[0], old[1])
    shrub(a, -20, 6, 12, 9, LEAF, None, 2)


def broken_arch(a):
    old = ("#b4aabc", "#8c829a", "#655c76")
    a.shape(hew([(-48, 0), (-46, -92), (-26, -94), (-24, -1)], 2), old[0], old[1], (-.2, -.03))
    a.shape(hew([(30, 0), (32, -48), (40, -40), (50, -52), (50, 1)], 2), old[0], old[1], (-.2, -.03))
    a.shape(spline([(-50, -90, 1), (-38, -116), (-12, -130), (8, -128, 1), (4, -114, 1), (-10, -112), (-22, -100), (-24, -90, 1)], step=3), old[0], old[1])
    for y in (-30, -60):
        a.stroke([(-45, y), (-27, y - 2)], old[2], 1.4)
    vine(a, [(-48, -6), (-54, -34), (-44, -60), (-52, -88)], LEAF, 5)


def tally_stone(a):
    a.shape(spline([(-24, 0, 1), (-25, -30), (-12, -46), (8, -48), (23, -32), (22, 1, 1), (0, 4)], step=2), STONE[0], STONE[1], (-.14, -.08))
    for i, x in enumerate((-15, -10, -5, 0, 6, 11, 16)):
        a.stroke([(x, -30 + (i % 2) * 2), (x - 1.4, -14 + (i % 3))], "#e0d2dc", 1.6, .4, .4)
    shrub(a, 22, 6, 12, 9, LEAF, "#c9b8f0", 1)


def name_plaque(a):
    """A plaque on a low post. One name has been scratched through."""
    beam(a, -20, 0, -19, -34, 6)
    beam(a, 20, 0, 21, -36, 6)
    a.shape(hew([(-34, -58), (33, -61), (35, -30), (-33, -28)], 1.4), "#b0925c", "#86693e")
    for y, pts in ((-52, (-24, -12, -2, 10, 22)), (-37, (-20, -8, 4, 18, 24))):
        a.stroke([(x, y + (i % 2) * 1.6 - .8) for i, x in enumerate(pts)], "#4a3428", 1.8, .6, .6)
    a.stroke([(-23, -44), (-4, -46), (22, -43)], "#4a3428", 1.8, .6, .6)
    a.stroke([(-27, -41), (-6, -47), (26, -45)], "#8e3f50", 3.0)


def eye_mark(a):
    """Chalked low on a fallen stone."""
    a.shape(spline([(-28, 0, 1), (-24, -22), (-4, -30), (20, -24), (28, -2, 1), (0, 6)], step=2), STONE[1], STONE[2], (-.1, -.12))
    icon(a, 0, -13, 13, "eye", ("#e8dcf0", "#e8dcf0", "#e8dcf0"))


def root_mouth(a):
    """The temporary way down to Rotten Roots: roots parting round a dark stair."""
    a.shape(spline([(-84, 0, 1), (-70, -52), (-34, -90), (8, -98), (52, -80), (80, -38), (88, 2, 1), (40, 14), (-40, 14)], step=3), "#6b5468", "#4c3a50", (-.1, -.1))
    a.shape(arch(0, 4, 66, 78), "#2a1a2e", w=1.6)
    a.glow(0, -20, 44, 36, "#d890c8", .4)
    for i in range(3):
        y = -2 - i * 11
        a.shape(hew([(-27 + i * 5, y), (27 - i * 5, y - 1), (24 - i * 5, y - 6), (-24 + i * 5, y - 5)], .8), "#6e5670", "#503c56", w=.9)
    for pts, t in (([(-90, 8), (-58, -18), (-52, -60), (-22, -84), (8, -78)], 13), ([(92, 10), (62, -14), (60, -52), (28, -88), (-6, -106)], 11),
                   ([(-62, 12), (-40, -20), (-36, -48), (-14, -62)], 6), ([(58, 14), (44, -12), (40, -42)], 6), ([(-20, -84), (-30, -112), (-18, -126)], 5)):
        a.stroke(pts, INK, t + 3.4, .9, .25)
        a.stroke(pts, "#8a5a52", t, .9, .25)
    for x, y in ((-66, -30), (58, -28), (-24, -96), (34, -90)):
        a.shape(oval(x, y, 4, 3.4), "#c9798a", "#9a5670", w=.9)


def gate_woods(a):
    """The road to the Discarded Woods, choked for now."""
    for x, h, s in ((-86, 116, -1), (86, 126, 1)):
        stones(a, x - 17, x + 17, 2, 18)
        a.shape(hew([(x - 13, -10), (x - 11, -h), (x + 11, -h - 3), (x + 13, -11)], 2), STONE[0], STONE[1], (-.2, -.03))
        a.shape(hew([(x - 18, -h + 2), (x - 14, -h - 14), (x + 16, -h - 17), (x + 18, -h - 2)], 1.2), "#b9a5b2", STONE[1])
        lantern(a, x - s * 22, -h + 26, 1.0)
    for pts, t in (([(-96, -20), (-40, -62), (6, -34), (58, -76), (98, -60)], 10), ([(-92, -74), (-30, -30), (28, -66), (90, -22)], 8),
                   ([(-84, -44), (0, -14), (86, -44)], 6), ([(-60, -4), (-24, -48), (-30, -92)], 6), ([(62, -6), (30, -40), (36, -84)], 5)):
        a.stroke(pts, INK, t + 3.2, .7, .4)
        a.stroke(pts, "#76544a", t, .7, .4)
    for x, y in ((-44, -52), (10, -38), (54, -70), (-20, -34), (40, -58)):
        a.shape(spline([(x - 9, y, 1), (x, y - 7), (x + 10, y - 3, 1), (x + 1, y + 4)], step=1.5), PINE[0], PINE[1], w=.9)
    a.shape(hew([(-30, -28), (28, -31), (30, -10), (-29, -8)], 1.2), "#a5704e", "#7e4e3e")
    a.stroke([(-20, -20), (-8, -22), (4, -19), (18, -21)], INK, 1.8)


def gate_dust(a):
    """The eastern bridgehead towards the Dustlands, roped off."""
    for x, h in ((-8, 92), (10, 88)):
        yy = -40 if x < 0 else 40
        a.shape(hew([(x - 13, yy), (x - 10, yy - h), (x + 11, yy - h - 3), (x + 13, yy - 1)], 2), "#c4a284", "#9e7e68", (-.2, -.03))
        a.shape(oval(x, yy - h - 9, 10, 10), GOLD[0], GOLD[1])
    a.stroke([(-8, -116), (6, -66), (2, -26), (10, -34)], "#9a5a50", 4.0, .9, .9)
    for y in (-96, -70, -46):
        a.shape(spline([(2, y, 1), (18, y + 5), (4, y + 16, 1)], step=2), BANNER_WINE[0], BANNER_WINE[1], w=1.0)


# ================================================================= water, sky, effects
def waterfall(a, phase, width=96.0, drop=250.0):
    half = width * .5
    body = spline([(-half, 0, 1), (half, -3, 1), (half * .92, drop * .5), (half * 1.08, drop, 1), (-half * 1.04, drop + 4, 1), (-half * .9, drop * .46)], step=4)
    a.grad(body, [(0, "#9cc4d4", 1), (.55, "#7ea4c4", .85), (1, "#b8a8d0", 0)])
    for i, x in enumerate((-half * .7, -half * .3, half * .05, half * .42, half * .76)):
        start = ((i * 53 + phase * drop / 4) % (drop * .5))
        for k in range(2):
            y = start + k * drop * .45
            run = 34 + (i * 17) % 26
            if y + run < drop * .93:
                a.stroke([(x, y), (x + 2, y + run * .5), (x + (i - 2) * .6, y + run)], "#eafaff", 4.4 - (i % 2) * 1.6, .1, .1, opacity=.85)
    a.stroke([(-half, 2), (-half * .4, -5), (half * .2, -1), (half, -6)], "#f4fcff", 4.0, .5, .5)
    for i, x in enumerate((-half * .8, -half * .25, half * .3, half * .85)):
        r = 14 + ((i + phase) % 4) * 3
        a.fill(oval(x, drop * .9 + (i % 2) * 9, r, r * .7), "#e8e0f4", .34)


def cloud(a, form):
    lobes = ([(-160, 6, 70, 34), (-80, -18, 92, 56), (20, -30, 100, 66), (112, -6, 84, 46), (180, 14, 54, 28), (10, 16, 190, 34)],
             [(-110, 0, 74, 40), (-20, -26, 88, 58), (70, -4, 90, 46), (0, 18, 150, 30)],
             [(-190, 10, 60, 26), (-120, -8, 70, 40), (-30, -2, 96, 36), (60, -24, 80, 52), (140, 2, 92, 40), (0, 20, 210, 28)])[form]
    for colour, lift, opacity in (("#7a5c8e", 0, .9), ("#a88aae", -9, .95), ("#d6b4c0", -18, .8)):
        for x, y, rx, ry in lobes[:-1] if lift < -10 else lobes:
            s = 1.0 if lift == 0 else (.86 if lift > -10 else .6)
            a.fill(crown(x, y + lift, rx * s, ry * s, FORMS[int(abs(x)) % 3], 9 * s), colour, opacity)


def smoke(a):
    a.fill(crown(0, 0, 13, 11, FORMS[0], 3.4), "#d8c4d4", .75)
    a.fill(crown(-2, -2, 9, 7, FORMS[1], 2.4), "#f0e0e8", .8)


def glow_disc(a):
    a.glow(0, 0, 64, 64, "#ffd890", 1.0, grow=True)


def ripple(a):
    a.stroke([(-20, 0), (-8, -3), (6, -2), (20, 1)], "#e4f6fc", 2.6, .05, .05, opacity=.9)
    a.stroke([(-8, 7), (2, 5), (12, 7)], "#e4f6fc", 1.8, .05, .05, opacity=.6)


FOUNTAIN = 1.42

PROPS = {
    "tree_green": lambda a: round_tree(a, LEAF, 0, 5),
    "tree_blossom": lambda a: round_tree(a, BLOSSOM, 1, -6, "#e8b8c0"),
    "tree_autumn": lambda a: round_tree(a, AUTUMN, 2, 3, "#dc9a6a"),
    "tree_plum": lambda a: round_tree(a, ("#80607e", "#604866", "#44344e"), 1, -3, "#b08cae"),
    "pine_a": pine, "pine_b": lambda a: pine(a, ("#4e6468", "#384a52", "#28343e"), .8, -3), "cypress": cypress, "tree_bare": bare_tree,
    "bush_a": lambda a: shrub(a, 0, 4, 30, 25, LEAF, "#e59aa8", 0), "bush_b": lambda a: shrub(a, 0, 4, 36, 20, PINE, None, 1),
    "bush_c": lambda a: shrub(a, 0, 3, 22, 20, BLOSSOM, None, 2),
    "flowers_a": flowers, "flowers_b": lambda a: flowers(a, "#c9b8f0"), "flowers_c": lambda a: flowers(a, "#f0b860"),
    "rocks": rocks, "tuft": tuft_piece, "reeds": reeds,
    "lamppost": lamppost, "lamppost_twin": lamppost_twin, "banner_a": banner_pole_a, "banner_b": banner_pole_b, "bench": bench,
    "barrels": barrels, "crates": crates, "cart": cart, "stall_a": stall, "stall_b": stall_b, "signpost": signpost, "pillar": pillar,
    "fence_h": fence_h, "fence_v": fence_v, "rail": rail_h, "garden": garden, "clothesline": clothesline, "mailbox": mailbox,
    "target": target, "rack": rack, "training_arch": training_arch,
    "fountain": fountain, "bridge_h": bridge_h, "bridge_v": bridge_v,
    "column": column_stump, "broken_arch": broken_arch, "tally_stone": tally_stone, "plaque": name_plaque, "eye_stone": eye_mark,
    "root_mouth": root_mouth, "gate_woods": gate_woods, "gate_dust": gate_dust,
    "fountain_water0": lambda a: fountain_water(a, 0), "fountain_water1": lambda a: fountain_water(a, 1), "fountain_water2": lambda a: fountain_water(a, 2),
    "fall0": lambda a: waterfall(a, 0), "fall1": lambda a: waterfall(a, 1), "fall2": lambda a: waterfall(a, 2), "fall3": lambda a: waterfall(a, 3),
    "cloud0": lambda a: cloud(a, 0), "cloud1": lambda a: cloud(a, 1), "cloud2": lambda a: cloud(a, 2),
    "smoke": smoke, "glow": glow_disc, "ripple": ripple,
}


def build(manifest):
    for name, draw in PROPS.items():
        pen = Pen()
        draw(pen)
        if name.startswith("fountain"):
            pen.enlarge(FOUNTAIN)
        pen.save(name, manifest)
