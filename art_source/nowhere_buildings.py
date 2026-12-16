"""Nowhere's buildings. Fifteen landmarks, each its own silhouette, and a street's worth
of smaller houses. (0, 0) is the foot of the front door's wall."""
from math import cos, pi, sin

from nowhere_kit import (Pen, spline, hew, oval, arch, beam, stones, wall, roof, gable, hip, cone, window, door, chimney,
                         awning, banner, icon, hanging_sign, lantern, vine, shrub, planter, barrel, crate, gear, shingles,
                         INK, PLUM, SLATE, ROSE_ROOF, UMBER, TEAL_ROOF, MOSS_ROOF, CREAM, ROSE, MAUVE, CLAY, SAGE, STONE,
                         WOOD, GOLD, BANNER_PLUM, BANNER_WINE, LEAF, PINE, BLOSSOM, AUTUMN, GLOW, GLOW_HOT)


# ====================================================================== homes and shops
def home(a):
    """The player's home: a plump, leaning cottage with a steep double gable."""
    chimney(a, 92, -172, 30, 96, 6)
    wall(a, -128, 112, -128, 0, CREAM, side=36, lean=3)
    hip(a, -128, 112, -122, 84, UMBER, side=36, rows=5)
    gable(a, -52, -118, 66, 112, ROSE_ROOF, lean=-6, rows=6, seed=3, face=CREAM)
    window(a, -55, -158, 30, 30, "round")
    beam(a, -112, -126, 4, -130, 8)
    for x, t in ((-120, 2), (-78, -3), (2, 1), (104, 3)):
        beam(a, x, -124, x + t, -18, 7)
    door(a, -38, 0, 40, 66, lit=False)
    window(a, -97, -56, 26, 34, "arch", shutters=("#6f7a5a", "#535c46", "#3c4434"))
    window(a, 52, -60, 40, 36, "square", lean=1.5)
    hip(a, 16, 100, -98, 26, PLUM, rows=2, crest=False, inset=.14)
    lantern(a, -2, -66, .9)
    planter(a, 54, -27, 58)
    planter(a, -97, -26, 40, "#e8b06a")
    hanging_sign(a, -154, -74, "home", 30, 26)
    vine(a, [(112, -122), (100, -96), (108, -70), (96, -42), (104, -16)], LEAF, 6)
    shrub(a, 134, 4, 26, 24, LEAF, "#e59aa8", 1)
    shrub(a, -142, 6, 20, 18, LEAF, None, 2)


def odd_shop(a):
    """The Odd Shop: a wide striped awning over a crowded window."""
    chimney(a, -108, -176, 24, 66, -5)
    wall(a, -134, 124, -124, 0, ROSE, side=38, lean=-4)
    hip(a, -134, 124, -122, 92, PLUM, side=38, rows=6, seed=2)
    gable(a, 18, -124, 52, 78, SLATE, lean=8, rows=4, seed=1, face=ROSE)
    window(a, 23, -152, 28, 34, "arch")
    door(a, -86, 0, 38, 64, ("#8e4a58", "#6a3346", "#4c2334"), lit=True)
    # The shop window, stacked with things nobody else wanted.
    a.glow(36, -42, 130, 80, GLOW, .5)
    a.shape(hew([(-44, -12), (-45, -78), (113, -82), (112, -13)], 1.6), WOOD[0], WOOD[1])
    a.shape(hew([(-37, -19), (-38, -72), (106, -75), (105, -20)], 1), GLOW, "#eaa04a", (-.1, -.2), w=.9)
    for x in (-2, 36, 72):
        a.stroke([(x, -74), (x + 1.5, -46), (x, -20)], WOOD[1], 2.4, .8, .8)
    for x, y, c, d in ((-24, -30, "#7d5a86", "#5c3f66"), (16, -28, "#8aa08c", "#657a6a"), (52, -31, "#b8606a", "#8e4454"), (88, -29, "#6c7fa0", "#4e5e7e")):
        a.shape(spline([(x - 11, y + 8, 1), (x - 8, y - 9), (x - 3, y - 12, 1), (x - 4, y - 19), (x + 5, y - 19), (x + 4, y - 12, 1), (x + 10, y - 7), (x + 11, y + 8, 1)], step=1.5), c, d, w=1.0)
    a.stroke([(-34, -52), (30, -55), (102, -54)], WOOD[2], 2.0, .8, .8)
    for x, y in ((-20, -62), (20, -63), (55, -61), (84, -64)):
        a.shape(oval(x, y, 6.5, 5.5), "#c98d5a", "#99603e", w=.9)
    awning(a, -58, 130, -82, 24, BANNER_WINE, CREAM, 9, 14)
    crate(a, 118, 8, 1.1, 2)
    crate(a, 140, 6, .85)
    barrel(a, -126, 8, 1.0)
    banner(a, 138, -116, 24, 58, BANNER_WINE, "bag")
    hanging_sign(a, -150, -92, "bag", 44, 24)
    lantern(a, -52, -76, 1.0)


def workshop(a):
    """A squat forge-house: a crooked brick stack, a patched roof, pipes and gears."""
    chimney(a, -96, -150, 38, 170, -14, CLAY)
    chimney(a, -58, -186, 20, 60, 8, STONE)
    wall(a, -138, 120, -116, 0, MAUVE, side=40, lean=2)
    hip(a, -138, 120, -112, 74, SLATE, side=40, rows=4, seed=4)
    # A tin patch and a skylight.
    a.shape(hew([(34, -170), (78, -174), (86, -138), (40, -134)], 1.4), "#8f8a9a", "#6b6778", w=1.1)
    for x, y in ((40, -166), (73, -169), (80, -143), (45, -140)):
        a.shape(oval(x, y, 2, 2), "#4a465a", w=0)
    gable(a, -20, -114, 58, 92, TEAL_ROOF, lean=10, rows=5, seed=2, face=CLAY)
    gear(a, -12, -154, 17)
    gear(a, 12, -138, 9, ("#8e8aa0", "#66627a", "#46425a"), 7)
    # Big open double doors with the forge inside.
    door(a, -18, 0, 74, 78, lit=True, kind="arch", step=True)
    a.shape(hew([(-30, -3), (-6, -4), (-4, -20), (2, -22), (1, -28), (-34, -27), (-36, -21), (-28, -19)], 1), "#584a5e", "#3b2e44", w=1.0)
    for x, y in ((-50, -50), (-40, -44), (16, -54)):
        a.stroke([(x, y - 14), (x + 2, y + 10)], "#5a3430", 3.0)
        a.shape(hew([(x - 6, y - 18), (x + 8, y - 19), (x + 7, y - 11), (x - 5, y - 10)], .6, 4), "#9a98a8", "#6e6c80", w=.8)
    window(a, -106, -56, 28, 30, "square")
    window(a, 76, -58, 34, 38, "arch")
    # Pipes climb the flank.
    for pts, t in (([(104, -4), (108, -58), (134, -72), (136, -150), (116, -158)], 9), ([(132, -10), (146, -40), (144, -96), (160, -108)], 6)):
        a.stroke(pts, INK, t + 3.4, .9, .9)
        a.stroke(pts, "#b06a50", t, .9, .9)
    for x, y in ((108, -56), (136, -112), (145, -66)):
        a.shape(oval(x, y, 7, 6), GOLD[0], GOLD[1], w=1.0)
    hanging_sign(a, -160, -84, "hammer", 40, 22)
    barrel(a, 58, 14)
    crate(a, -130, 12, 1.0, 1)
    a.shape(hew([(84, 12), (86, -8), (112, -14), (128, -6), (124, 10)], 1.6), "#8e8a98", "#66627a")
    gear(a, 108, -18, 11, ("#8e8aa0", "#66627a", "#46425a"), 8)


def town_hall(a):
    """The Town Hall: a broad stone front, columns under a mended pediment, long banners."""
    wall(a, -196, 180, -150, -12, ("#c9aab4", "#a3849a", "#7e627a"), side=44, lean=2)
    hip(a, -196, 180, -148, 74, PLUM, side=44, rows=4, seed=1)
    for cx in (-128, 116):
        cone(a, cx, -196, 22, 62, SLATE, bend=6 if cx < 0 else -8, rows=4)
        window(a, cx, -183, 18, 22, "arch", sill=False)
    gable(a, -6, -150, 90, 76, ROSE_ROOF, lean=4, over=10, rows=5, seed=2, face=("#d8bcc0", "#ae919f", "#85697c"), sag=4)
    a.shape(oval(-4, -178, 17, 16), GOLD[0], GOLD[1])
    icon(a, -4, -177, 10, "hall", ("#7a4a6c", "#5a3050", "#3c2038"))
    beam(a, -102, -148, 94, -152, 13, ("#b59ba8", "#8e7488", "#6a5270"))
    for i, x in enumerate((-86, -48, 40, 80)):
        h = (128, 132, 130, 126)[i]
        a.shape(spline([(x - 9, -16, 1), (x - 7, -16 - h * .5), (x - 8, -16 - h, 1), (x + 7, -18 - h, 1), (x + 9, -16 - h * .45), (x + 10, -17, 1)], step=3), "#e0c6c4", "#b394a4", (-.3, -.02))
        a.stroke([(x, -24), (x + 1.5, -80), (x - .5, -130)], "#a88a9c", 1.3)
        beam(a, x - 13, -18 - h, x + 12, -20 - h, 7, STONE)
        beam(a, x - 14, -15, x + 14, -16, 8, STONE)
    door(a, -3, -12, 54, 90, ("#8a4a44", "#683336", "#48222a"), lit=True, step=False)
    for x in (-160, 142):
        window(a, x, -104, 28, 46, "arch", lean=1)
        window(a, x, -44, 26, 30, "square")
    banner(a, -118, -138, 28, 92, BANNER_WINE, "star")
    banner(a, 112, -140, 28, 86, BANNER_PLUM, "hall")
    for i, (x0, x1, y) in enumerate(((-74, 66, -12), (-90, 82, -3), (-108, 98, 7))):
        a.shape(hew([(x0, y - 9), (x1, y - 11), (x1 + 6, y + (i % 2)), (x0 - 5, y + 2)], 1.6), STONE[0], STONE[1], (-.02, -.4), w=1.1)
    lantern(a, -40, -86, .9)
    lantern(a, 36, -90, .9)
    planter(a, -168, -6, 46, "#b98ac0")
    planter(a, 160, -8, 44, "#e59aa8")
    vine(a, [(176, -146), (188, -116), (174, -90), (186, -58), (178, -30)], LEAF, 6)


# ====================================================================== north
def clocktower(a):
    """The Clocktower: too tall, a little twisted, and telling the wrong time."""
    wing = ("#a8889e", "#826684", "#614a68")
    for side, x0, x1, h in ((-1, -168, -74, 118), (1, 70, 172, 132)):
        wall(a, x0, x1, -h, 0, wing, lean=2 * side)
        hip(a, x0, x1, -h + 2, 56, PLUM, rows=4, seed=int(x0) % 5)
        window(a, x0 + 30, -h * .5, 24, 40, "arch")
        window(a, x1 - 28, -h * .48, 22, 36, "arch")
        cone(a, x0 + 14 if side < 0 else x1 - 14, -h - 26, 17, 66, SLATE, bend=side * 9, rows=4)
    shaft = hew([(-80, 0), (-70, -138), (-66, -256), (64, -260), (70, -140), (82, 0)], 3)
    a.shape(shaft, "#b193a6", "#8a6c8a", (-.2, -.02), w=1.7)
    a.grad(shaft, [(0, "#3b2050", .34), (.4, "#3b2050", 0), (1, "#ffd89a", .18)])
    for x, y, w in ((-64, -30, 30), (30, -52, 24), (-58, -112, 20), (38, -146, 30), (-48, -206, 28), (16, -232, 22)):
        a.stroke([(x, y), (x + w * .5, y - 2), (x + w, y)], "#6d5274", 1.2)
    for y, spread in ((-132, 80), (-250, 74)):
        beam(a, -spread, y, spread - 3, y - 4, 13, ("#c3a8b2", "#997e94", "#70586f"))
    door(a, 0, 0, 56, 90, lit=True)
    window(a, -36, -172, 20, 46, "arch")
    window(a, 34, -176, 20, 46, "arch")
    window(a, 0, -116, 22, 24, "round", sill=False)
    # The belfry and its oversized, leaning face.
    wall(a, -70, 66, -398, -256, ("#a98aa0", "#836686", "#61496a"), footing=False, marks=False, lean=-3)
    beam(a, -80, -262, 78, -268, 12, ("#c3a8b2", "#997e94", "#70586f"))
    for x in (-72, 66):
        beam(a, x, -262, x - x * .03, -398, 10, STONE)
    a.shape(oval(-2, -330, 62, 60, (1.0, .97, 1.04, .98, 1.02, .95, 1.03, .99)), GOLD[0], GOLD[1], (-.12, -.14), w=1.8)
    a.glow(-2, -330, 100, 96, GLOW, .4)
    a.shape(oval(-1, -329, 49, 47), "#fbeec4", "#e6cf9e", (-.1, -.12), w=1.2)
    # Thirteen marks, unevenly spaced.
    for i in range(13):
        t = -pi / 2 + i * 2 * pi / 13 + (.06 if i % 4 == 1 else 0)
        r = 37 if i % 3 else 34
        a.stroke([(-1 + cos(t) * r, -329 + sin(t) * r), (-1 + cos(t) * 44, -329 + sin(t) * 43)], "#6a4050", 3.0 if i % 3 == 0 else 1.7, .7, .7)
    # Three hands, none of them agreeing.
    a.stroke([(-1, -329), (-19, -340), (-28, -351)], INK, 6.0, .9, .25)
    a.stroke([(-1, -329), (14, -346), (19, -368)], INK, 4.4, .9, .2)
    a.stroke([(-1, -329), (9, -316), (15, -296)], "#8e3f50", 2.6, .9, .3)
    a.shape(oval(-1, -329, 5, 5), GOLD[0], GOLD[2], w=1.1)
    # A crooked crown of roof and spire.
    hip(a, -76, 70, -396, 24, UMBER, rows=2, crest=False)
    cone(a, -4, -416, 52, 132, PLUM, bend=17, rows=8, seed=2)
    for x in (-66, 60):
        cone(a, x, -404, 15, 58, SLATE, bend=x * .08, rows=4)
    window(a, 2, -444, 20, 26, "arch", sill=False)
    banner(a, -54, -128, 26, 74, BANNER_PLUM, "eye")
    banner(a, 52, -130, 26, 68, BANNER_WINE, "star")
    lantern(a, -46, -62, 1.0)
    lantern(a, 46, -66, 1.0)


def archive(a):
    """Tall, narrow and scholarly: a leaning stack of windows like shelves."""
    wall(a, 30, 128, -112, 0, ("#b29aa2", "#8d768a", "#6a566c"), side=30, lean=4)
    hip(a, 30, 128, -110, 62, SLATE, side=30, rows=4)
    window(a, 62, -58, 24, 48, "arch", lit=False)
    window(a, 102, -54, 22, 44, "boarded", lit=False)
    body = hew([(-112, 0), (-118, -132), (-108, -268), (28, -282), (40, -140), (34, 0)], 3)
    a.shape(body, "#b7969c", "#927483", (-.12, -.02), w=1.7)
    a.grad(body, [(0, "#3b2050", .3), (.5, "#3b2050", 0), (1, "#ffd89a", .15)])
    stones(a, -116, 40, 1, 20)
    for y in (-92, -184):
        beam(a, -126, y, 44, y - 8, 12, ("#c9b09a", "#a18a84", "#776470"))
    for x, y, lit in ((-82, -232, False), (-42, -238, True), (-2, -242, False)):
        window(a, x, y, 20, 50, "arch", lit=lit)
    for x, y, lit in ((-84, -138, True), (-40, -142, False), (2, -146, True)):
        window(a, x, y, 22, 52, "arch", lit=lit)
    door(a, -42, 0, 46, 74, ("#6a4a64", "#50354e", "#38213a"))
    window(a, -92, -52, 22, 40, "arch", lit=False)
    window(a, 8, -56, 22, 40, "square", lit=True)
    gable(a, -40, -272, 76, 112, TEAL_ROOF, lean=-14, rows=7, seed=4, face=("#b7969c", "#927483", "#6c5570"), sag=10)
    window(a, -44, -312, 26, 26, "round", lit=True)
    cone(a, 36, -264, 24, 96, SLATE, bend=15, rows=6)
    window(a, 35, -246, 17, 24, "arch", sill=False)
    a.shape(spline([(-76, -96, 1), (-78, -118), (-6, -124), (-4, -101, 1), (-40, -96)], step=2), "#d9c098", "#b09a7c", w=1.2)
    icon(a, -41, -110, 13, "book", ("#7a4a6c", "#5a3050", "#3c2038"))
    banner(a, -128, -170, 24, 86, BANNER_PLUM, "book")
    # Old books abandoned by the step, and ivy taking the wall.
    for i, (x, w, c) in enumerate(((-96, 26, "#8e4a54"), (-93, 22, "#5a6a80"), (-97, 24, "#8a7a4c"))):
        a.shape(hew([(x, 10 - i * 7), (x + w, 9 - i * 7), (x + w - 1, 3 - i * 7), (x + 1, 4 - i * 7)], .8), c, INK, (0, -.4), w=1.0)
    vine(a, [(-110, -10), (-120, -44), (-108, -76), (-118, -118), (-104, -154), (-114, -190), (-102, -220)], LEAF, 6.5)
    vine(a, [(128, -112), (116, -86), (126, -60), (114, -34)], LEAF, 5.5)


def laboratory(a):
    """Damaged: a green glass tank, patched pipes, a hole in the roof and scorch marks."""
    wall(a, -168, 146, -148, 0, ("#b9a4ae", "#937f93", "#6f5c74"), side=40, lean=-2)
    hip(a, -168, 146, -146, 66, PLUM, side=40, rows=4, seed=3)
    # The hole, with rafters showing.
    a.shape(spline([(48, -196, 1), (72, -204), (84, -190, 1), (102, -194), (96, -172, 1), (108, -162), (78, -158, 1), (62, -166), (44, -164, 1), (56, -180)], step=2), "#2e1e34", w=1.2)
    for x1, y1, x2, y2 in ((56, -198, 74, -160), (80, -198, 96, -164)):
        beam(a, x1, y1, x2, y2, 4.5)
    # Green tank on a drum tower.
    wall(a, -150, -66, -238, -140, ("#a78fa0", "#826c86", "#604e6a"), footing=False, marks=False)
    beam(a, -160, -238, -56, -242, 13, STONE)
    a.glow(-107, -298, 96, 100, "#a8f0a0", .55)
    tank = spline([(-146, -244, 1), (-148, -304), (-138, -338), (-108, -350), (-76, -336), (-68, -300), (-70, -244, 1)], step=3)
    a.shape(tank, "#9fd8a4", "#6aa88a", (-.22, -.04), w=1.7)
    a.grad(tank, [(0, "#e8ffd8", .7), (.5, "#e8ffd8", .1), (1, "#245048", .4)])
    a.shape(spline([(-120, -262), (-126, -282), (-112, -296), (-96, -284), (-88, -300), (-82, -272), (-98, -256)], step=2), "#5f8a72", "#476a5c", w=.9)
    for x, y, r in ((-128, -318, 4), (-96, -326, 2.6), (-112, -306, 2), (-86, -318, 3)):
        a.shape(oval(x, y, r, r), "#d8ffd0", w=.7)
    a.stroke([(-136, -330), (-139, -296), (-136, -262)], "#f0fff0", 3.4)
    for x in (-147, -108, -69):
        beam(a, x, -244, x + (x + 108) * -.05, -336 if x != -108 else -352, 6, ("#c8934e", "#9a6a3a", "#6e4a2c"))
    cone(a, -108, -346, 40, 46, SLATE, bend=-10, rows=3)
    cone(a, 112, -196, 26, 90, SLATE, bend=12, rows=6)
    window(a, 112, -178, 20, 26, "arch")
    door(a, -8, 0, 50, 80, ("#5c7078", "#425660", "#2e3e4a"))
    window(a, -108, -74, 34, 48, "arch")
    window(a, -108, -182, 26, 26, "round")
    window(a, 66, -76, 34, 48, "boarded", lit=False)
    window(a, 116, -72, 28, 44, "arch")
    gable(a, -8, -150, 52, 64, ROSE_ROOF, lean=-6, rows=4, face=("#b9a4ae", "#937f93", "#6f5c74"))
    gear(a, -7, -176, 13)
    # Unusual pipes, one of them split.
    for pts, t, c in (([(-70, -300), (-40, -296), (-34, -240), (-4, -234), (2, -216)], 8, "#c07c56"), ([(-150, -200), (-182, -196), (-186, -60), (-170, -48)], 10, "#c07c56"),
                      ([(150, -40), (178, -52), (176, -130), (156, -146), (158, -180)], 8, "#7c9a8a"), ([(38, -4), (40, -34), (58, -40)], 6, "#7c9a8a")):
        a.stroke(pts, INK, t + 3.6, .95, .95)
        a.stroke(pts, c, t, .95, .95)
    for x, y in ((-186, -128), (-36, -268), (177, -92)):
        a.shape(oval(x, y, 9, 7), "#8e8aa0", "#66627a", w=1.0)
    # Scorching above the boarded window.
    for x, y, rx, ry in ((66, -112, 24, 14), (74, -126, 14, 14), (152, -20, 20, 18)):
        a.fill(oval(x, y, rx, ry, (1.1, .8, 1.0, .7, 1.2, .9, .8, 1.05)), "#2c1c30", .42)
    awning(a, -48, 32, -88, 16, ("#5f7a6c", "#465c54", "#32443e"), CREAM, 5, 10)
    lantern(a, 34, -60, .9)
    crate(a, -154, 14, 1.1)
    barrel(a, 140, 14)
    a.shape(hew([(96, 16), (100, 4), (110, 10), (118, 0), (126, 14)], 1), "#9fd8a4", "#6aa88a", w=.9)


# ====================================================================== east
def inn(a):
    """The Odd Inn: two welcoming gables, a jettied upper floor, lamps everywhere."""
    chimney(a, -112, -224, 30, 62, -6)
    chimney(a, 104, -212, 26, 80, 9)
    wall(a, -148, 140, -100, 0, CLAY, side=34, lean=2)
    wall(a, -168, 158, -196, -100, CREAM, side=34, lean=-4, footing=False)
    beam(a, -176, -100, 170, -104, 14)
    for x, t in ((-164, 0), (-118, 8), (-70, -2), (0, 2), (66, -3), (112, -10), (154, 0)):
        beam(a, x, -104, x + t, -196, 7.5)
    beam(a, -168, -194, 158, -198, 8)
    hip(a, -168, 158, -192, 58, ROSE_ROOF, side=34, rows=4)
    gable(a, -90, -192, 66, 96, PLUM, lean=-8, rows=5, seed=1, face=CREAM)
    gable(a, 76, -194, 58, 82, PLUM, lean=9, rows=5, seed=3, face=CREAM)
    window(a, -92, -220, 24, 30, "arch")
    window(a, 79, -218, 22, 26, "round")
    for x in (-141, -94, -33, 33, 90, 134):
        window(a, x, -148, 24, 34, "arch", shutters=None)
    planter(a, -38, -116, 36, "#e59aa8")
    planter(a, 92, -118, 36, "#e8b06a")
    door(a, -4, 0, 50, 76, lit=True)
    window(a, -92, -50, 46, 40, "square", lean=1)
    window(a, 84, -52, 50, 42, "square", lean=-1)
    hip(a, -52, 46, -84, 22, TEAL_ROOF, rows=2, crest=False, inset=.2)
    for x, y in ((-136, -92), (-44, -62), (38, -66), (132, -94)):
        lantern(a, x, y, 1.0)
    hanging_sign(a, -186, -108, "mug", 50, 26)
    barrel(a, -130, 12)
    barrel(a, -108, 18, .85)
    a.shape(hew([(116, -8), (170, -12), (172, -2), (118, 2)], 1), WOOD[0], WOOD[1])
    for x in (122, 164):
        beam(a, x, -4, x + 1, 14, 5)
    shrub(a, 178, 14, 18, 16, LEAF, "#e59aa8")


def wardrobe(a):
    """Closed: a ribbon-tied tailor's house with a tall fitting window."""
    wall(a, -96, 88, -132, 0, MAUVE, side=30, lean=-3)
    hip(a, -96, 88, -130, 70, SLATE, side=30, rows=5, seed=1)
    gable(a, -34, -132, 52, 104, PLUM, lean=7, rows=6, seed=2, face=ROSE, sag=11)
    window(a, -31, -168, 22, 38, "arch", lit=False)
    cone(a, 66, -156, 25, 80, ROSE_ROOF, bend=-12, rows=5)
    window(a, 66, -140, 18, 24, "arch", lit=False, sill=False)
    door(a, 46, 0, 36, 68, ("#6a4a74", "#50355a", "#3a2442"))
    window(a, -38, -62, 62, 66, "arch", lit=False, lean=0)
    # A dress form waiting in the window.
    a.shape(spline([(-48, -38), (-50, -58), (-44, -68), (-48, -80), (-38, -84), (-28, -79), (-32, -68), (-25, -58), (-28, -38), (-38, -34)], step=1.5), "#c9a0b4", "#9a748e", w=1.0)
    a.stroke([(-38, -34), (-37, -30), (-38, -26)], INK, 2.4)
    beam(a, -70, -26, -6, -104, 5)
    awning(a, -84, 8, -104, 16, BANNER_PLUM, ("#d8a8b8", "#b08496", "#8a6476"), 6, 11)
    banner(a, -108, -118, 22, 66, BANNER_PLUM, "hanger")
    hanging_sign(a, 114, -86, "hanger", 36, -2)
    a.stroke([(34, -76), (46, -66), (60, -78)], "#d9677c", 4.0)
    a.stroke([(46, -68), (42, -52)], "#d9677c", 3.0)
    a.stroke([(47, -68), (54, -54)], "#d9677c", 3.0)
    shrub(a, -96, 8, 22, 20, LEAF, "#b98ac0", 1)
    planter(a, -14, 10, 38, "#b98ac0")


def curiosity_shop(a):
    """A patched striped tent-roof over an eight-sided stall, all oddments."""
    wall(a, -112, 104, -104, 0, ("#a57590", "#805672", "#5e3c56"), side=34, lean=2)
    body = [(-146, -96, 1), (-84, -136), (-34, -196), (-4, -282, 1), (20, -214), (70, -150), (146, -112, 1), (96, -94), (50, -104), (0, -90), (-52, -103), (-98, -88)]
    a.shape(spline(body, step=3), BANNER_WINE[0], BANNER_WINE[1], (-.14, -.02), w=1.8)

    def stripes():
        for i, (x0, x1) in enumerate(((-118, -86), (-52, -24), (14, 46), (86, 130))):
            a.fill(spline([(-5, -282, 1), (x0 * .42, -188), (x0, -84, 1), (x1, -84, 1), (x1 * .42, -186)], step=3), "#c9798a" if i % 2 else "#d8a088")
    a.within(spline(body, step=3), stripes)
    a.grad(spline(body, step=3), [(0, "#ffd0b0", .2), (.6, "#ffd0b0", 0), (1, "#2a1030", .3)])
    for x0, x1 in ((-142, -98), (-98, -52), (-52, 0), (0, 50), (50, 96), (96, 144)):
        y = -92
        a.shape(spline([(x0, y - 8, 1), (x1, y - 12, 1), (x1 - 4, y - 2), ((x0 + x1) * .5, y + 13, 1), (x0 + 4, y)], step=2), GOLD[0], GOLD[1], w=1.0)
    a.stroke([(-4, -282), (-2, -306), (-7, -318)], INK, 3.6, .9, .6)
    a.shape(spline([(-3, -308, 1), (30, -316, 1), (20, -306, 1), (32, -296, 1), (-2, -298, 1)], step=2), BANNER_PLUM[0], BANNER_PLUM[1])
    window(a, -5, -176, 34, 34, "round")
    door(a, -52, 0, 40, 68, ("#6a4a74", "#50355a", "#3a2442"))
    window(a, 40, -46, 66, 44, "square", lean=2)
    for x, y, c in ((18, -36, "#8fbcac"), (38, -34, "#d9677c"), (62, -37, "#e0a244")):
        a.shape(spline([(x - 8, y + 8, 1), (x - 6, y - 8), (x + 2, y - 13), (x + 8, y - 5), (x + 7, y + 8, 1)], step=1.5), c, INK, (0, -.3), w=.9)
    window(a, -94, -52, 22, 30, "round", lit=False)
    beam(a, -74, -76, -28, -46, 5.5)
    beam(a, -76, -42, -26, -72, 5.5)
    a.shape(hew([(-66, -62), (-36, -64), (-35, -52), (-65, -50)], .8), CREAM[0], CREAM[1], w=.9)
    a.stroke([(-60, -57), (-42, -58)], INK, 1.3)
    hanging_sign(a, -142, -60, "star", 40, -4)
    crate(a, 118, 10, 1.15, -2)
    crate(a, 108, -14, .8, 2)
    barrel(a, -122, 12, .9)
    gear(a, 138, 6, 12, ("#8e8aa0", "#66627a", "#46425a"), 8)
    lantern(a, -18, -74, 1.0)
    lantern(a, 96, -76, .9)


# ====================================================================== outskirts
def observatory(a):
    """A drum tower with a split dome and one enormous brass telescope."""
    wall(a, -128, 108, -92, 0, ("#b09cae", "#8a7692", "#675674"), side=28, lean=2)
    hip(a, -128, -52, -90, 34, SLATE, rows=2)
    drum = hew([(-76, -84), (-72, -206), (66, -210), (74, -86)], 3)
    a.shape(drum, "#bba6b4", "#958098", (-.2, -.02), w=1.7)
    a.grad(drum, [(0, "#3b2050", .3), (.5, "#3b2050", 0), (1, "#ffd89a", .12)])
    beam(a, -86, -206, 82, -212, 14, ("#c9a05a", "#9e763e", "#72522c"))
    beam(a, -82, -90, 80, -94, 10, STONE)
    for x, y in ((-44, -150), (2, -152), (46, -152)):
        window(a, x, y, 20, 40, "arch", lit=False)
    door(a, -16, 0, 44, 70, ("#4e5578", "#383d5e", "#282a46"))
    window(a, -92, -44, 22, 34, "arch", lit=True)
    window(a, 62, -48, 22, 34, "arch", lit=False)
    dome = [(-80, -212, 1), (-72, -268), (-42, -310), (-4, -322), (38, -308), (68, -266), (74, -214, 1), (0, -204)]
    shape = spline(dome, step=3)
    a.shape(shape, "#9c8aa8", "#736388", (-.2, -.12), w=1.8)
    a.grad(shape, [(0, "#f8e0d0", .3), (.5, "#f8e0d0", 0), (1, "#241038", .3)])
    for pts in ([(-46, -214), (-40, -272), (-12, -320)], [(44, -214), (42, -274), (14, -318)], [(-74, -250), (0, -262), (70, -248)]):
        a.stroke(pts, "#5a4a6e", 2.0, .5, .5)
    a.shape(spline([(-8, -321), (10, -320), (24, -262), (26, -214), (2, -210), (6, -262)], step=3), "#32284a", w=1.4)
    # The telescope leans out of the slit.
    a.shape(hew([(4, -268), (84, -348), (116, -320), (30, -242)], 1.5), "#d8a453", "#a8763a", (-.1, -.14), w=1.8)
    a.shape(hew([(80, -350), (104, -374), (138, -344), (114, -316)], 1.2), "#e6bc6a", "#b4884a", (-.1, -.14), w=1.8)
    a.shape(spline([(104, -374), (122, -368), (138, -344), (126, -346)], step=2), "#8fb0d0", "#5a7a9e", w=1.2)
    for p1, p2 in (((34, -298), (58, -270)), ((62, -327), (87, -299))):
        a.stroke([p1, p2], "#7a5028", 4.5, .9, .9)
    a.stroke([(2, -336), (0, -352), (8, -360)], INK, 3.0)
    icon(a, 9, -365, 9, "star")
    a.shape(oval(-16, -88, 13, 12), GOLD[0], GOLD[1])
    icon(a, -16, -88, 8, "star", ("#6a4a74", "#50355a", "#3a2442"))
    vine(a, [(-126, -88), (-114, -64), (-124, -40), (-112, -16)], PINE, 6)
    vine(a, [(70, -200), (80, -176), (70, -150), (82, -124)], PINE, 5)
    # A rope across the steps: not for visitors yet.
    for x in (-58, 26):
        beam(a, x, 16, x, -14, 7)
    a.stroke([(-58, -10), (-32, -2), (-12, -1), (10, -3), (26, -11)], "#9a5a50", 3.4, .9, .9)


def forgotten_well(a):
    """Three broken arches around a well that glows from a long way down."""
    stone = ("#a89cb4", "#80748e", "#5e526e")
    for x, w, h, lean, broken in ((-104, 64, 158, -5, False), (2, 88, 192, 2, False), (108, 62, 138, 8, True)):
        for side in (-1, 1):
            px = x + side * w * .5
            top = -h * .62 if not (broken and side > 0) else -h * .42
            a.shape(hew([(px - 13, -20), (px - 11 + lean, top), (px + 12 + lean, top - 3), (px + 14, -21)], 2.4), stone[0], stone[1], (-.16, -.04))
            for k in range(1, int(-top / 30)):
                a.stroke([(px - 10 + lean * k / 5, -20 - k * 30), (px + 11 + lean * k / 5, -22 - k * 30)], stone[2], 1.4)
        if broken:
            a.shape(spline([(x - w * .6 + lean, -h * .6), (x - w * .3 + lean, -h * .92), (x + w * .1, -h, 1), (x - w * .02, -h * .84, 1), (x - w * .28, -h * .76), (x - w * .34 + lean, -h * .58)], step=3), stone[0], stone[1])
        else:
            a.shape(spline([(x - w * .66 + lean, -h * .6, 1), (x - w * .46 + lean, -h * .9), (x + lean, -h, 1), (x + w * .48 + lean, -h * .88), (x + w * .66 + lean, -h * .6, 1),
                            (x + w * .36 + lean, -h * .6, 1), (x + w * .24 + lean, -h * .78), (x + lean, -h * .82), (x - w * .26 + lean, -h * .76), (x - w * .36 + lean, -h * .6, 1)], step=3), stone[0], stone[1])
    a.glow(0, -70, 110, 130, "#9fd8ff", .6)
    a.shape(spline([(-46, -28), (-28, -44), (8, -47), (42, -38), (50, -22), (28, -6), (-10, -4), (-40, -12)], step=2), "#c2b6c8", "#958aa2", w=1.5)
    a.shape(spline([(-33, -27), (-20, -38), (8, -40), (32, -33), (36, -24), (20, -14), (-8, -12), (-28, -18)], step=2), "#8fd0f0", "#3a5a8a", (-.1, -.3), w=1.1)
    beam_ = spline([(-9, -26, 1), (-6, -82), (-1, -148), (4, -90), (10, -28, 1)], step=3)
    a.grad(beam_, [(0, "#e8fbff", 0), (.6, "#c8ecff", .55), (1, "#ffffff", .9)])
    front = [(-46, -22, 1), (-30, -5), (8, -2), (40, -12), (50, -24, 1), (48, 6), (26, 18), (-12, 20), (-42, 8)]
    a.shape(spline(front, step=2), stone[0], stone[1], (-.08, -.2))
    for x, y in ((-28, 2), (0, 6), (28, 1)):
        a.stroke([(x, y), (x + 1.5, y + 12)], stone[2], 1.4)
    for x, y, rx in ((-128, 2, 22), (-72, -12, 14), (70, -8, 16), (130, 6, 24), (-40, 24, 13)):
        shrub(a, x, y + 8, rx, rx * .72, PINE, "#a9b8e8" if x % 2 else None, abs(x) % 3)
    vine(a, [(-134, -96), (-122, -74), (-132, -52), (-122, -26)], PINE, 6)
    vine(a, [(40, -168), (50, -142), (40, -120)], PINE, 5)
    # The mark above the middle arch.
    icon(a, 4, -170, 13, "eye", ("#cfc4da", "#a498b6", "#7a6e90"))


def locked_house(a):
    """Much older than its neighbours: black timber, small shut windows, a chained door."""
    old = ("#8a7080", "#675266", "#4a384c")
    chimney(a, -74, -186, 26, 70, -9, STONE, False)
    wall(a, -112, 98, -126, 0, old, side=34, lean=5)
    hip(a, -112, 98, -124, 96, ("#4e3c56", "#382a40", "#2a1e32"), side=34, rows=7, seed=6, sag=17)
    gable(a, 26, -126, 62, 106, ("#56405a", "#3e2c44", "#2e2034"), lean=-9, rows=7, seed=4, face=old, sag=13)
    window(a, 22, -164, 20, 28, "boarded", lit=False, frame=("#5a3c40", "#40282e", "#2c1a20"))
    for x, t in ((-108, 3), (-58, -4), (8, 2), (70, -3), (94, 4)):
        beam(a, x, -122, x + t, -20, 8, ("#4e3438", "#38242a", "#281820"))
    beam(a, -108, -68, 92, -76, 7.5, ("#4e3438", "#38242a", "#281820"))
    door(a, -26, 0, 42, 70, ("#5a3c44", "#422a34", "#2e1c26"))
    for pts in ([(-50, -52), (-28, -34), (-2, -26)], [(-50, -24), (-26, -36), (-2, -54)]):
        a.stroke(pts, INK, 5.6, .9, .9)
        a.stroke(pts, "#9a96a8", 3.0, .9, .9)
    a.shape(hew([(-33, -40), (-19, -41), (-18, -26), (-32, -25)], .6, 4), GOLD[1], GOLD[2], w=1.1)
    window(a, -82, -44, 22, 26, "square", lit=False, frame=("#5a3c40", "#40282e", "#2c1a20"))
    window(a, 44, -46, 22, 28, "boarded", lit=False, frame=("#5a3c40", "#40282e", "#2c1a20"))
    # One pane, high in the flank, is very faintly lit.
    a.glow(106, -96, 26, 30, "#b8a0e8", .5)
    a.shape(arch(106, -82, 14, 26), "#b9a6e0", "#8a76b8", w=1.2)
    vine(a, [(-114, -8), (-124, -36), (-110, -66), (-120, -96), (-102, -124), (-108, -148)], ("#5f5a66", "#48444f", "#322e3a"), 6.5)
    vine(a, [(98, -126), (86, -100), (96, -74), (84, -44), (92, -18)], ("#5f5a66", "#48444f", "#322e3a"), 6)
    # Seven strokes cut low beside the door. Nobody remarks on them.
    for i in range(7):
        x = 4 + i * 4.2 + (3 if i > 4 else 0)
        a.stroke([(x + (i % 2), -28), (x - 1 + (i % 3) * .5, -16)], "#cdb6b0", 1.3, .4, .4)


def lost_doorway(a):
    """A door frame standing by itself, older than the paving under it."""
    stone = ("#b0a2b8", "#897c96", "#655a74")
    a.shape(spline([(-46, -2), (-20, -14), (22, -13), (48, -1), (30, 12), (-22, 13)], step=2), stone[1], stone[2], (-.05, -.3))
    a.glow(0, -54, 56, 74, "#d8b8ff", .45)
    portal = arch(0, -6, 48, 92, 1)
    a.shape(portal, "#4a3668", "#2e2048", (-.2, -.1), w=1.2)
    a.grad(portal, [(0, "#b898e8", .15), (.7, "#d8b8ff", .45), (1, "#ffe8ff", .75)])
    for pts in ([(-14, -34), (-4, -48), (10, -40), (8, -28), (-2, -26), (-6, -36)], [(-10, -70), (2, -80), (14, -70)]):
        a.stroke(pts, "#e8d8ff", 1.6, .2, .1, opacity=.8)
    for side, top in ((-1, -74), (1, -80)):
        x = side * 33
        a.shape(hew([(x - 10, -4), (x - 9, top), (x + 8, top - 3), (x + 10, -5)], 2), stone[0], stone[1], (-.2, -.03))
        for k in range(1, 3):
            a.stroke([(x - 8, -4 - k * 26), (x + 8, -6 - k * 26)], stone[2], 1.4)
    a.shape(spline([(-46, -76, 1), (-38, -98), (-14, -114), (6, -117, 1), (30, -106), (45, -84, 1), (26, -80, 1), (14, -96), (-4, -101), (-20, -94), (-28, -72, 1)], step=3), stone[0], stone[1], (-.1, -.14))
    icon(a, -2, -108, 8, "eye", ("#e8dcf0", "#b8acc8", "#8a7ea0"))
    vine(a, [(-44, -4), (-48, -28), (-38, -48), (-46, -72)], PINE, 5.5)
    shrub(a, 46, 12, 15, 12, PINE, "#c9b8f0")


LANDMARKS = {
    "home": home, "odd_shop": odd_shop, "workshop": workshop, "town_hall": town_hall, "clocktower": clocktower,
    "archive": archive, "laboratory": laboratory, "inn": inn, "wardrobe": wardrobe, "curiosity_shop": curiosity_shop,
    "observatory": observatory, "forgotten_well": forgotten_well, "locked_house": locked_house, "lost_doorway": lost_doorway,
}


# ====================================================================== houses
def house_narrow(a):
    chimney(a, 34, -150, 18, 56, 4)
    wall(a, -48, 36, -134, 0, ROSE, side=24, lean=3)
    gable(a, -6, -130, 44, 92, PLUM, lean=-7, rows=6, face=ROSE, sag=9)
    window(a, -8, -156, 18, 22, "round")
    window(a, -22, -92, 20, 28, "arch")
    window(a, 14, -94, 18, 26, "arch", lit=False)
    door(a, 4, 0, 30, 56)
    window(a, -29, -38, 18, 22, "square")
    vine(a, [(60, -124), (50, -100), (58, -74), (48, -48)], LEAF, 5)


def house_wide(a):
    chimney(a, -62, -116, 22, 54, -6)
    wall(a, -88, 76, -78, 0, CREAM, side=30, lean=2)
    hip(a, -88, 76, -76, 66, TEAL_ROOF, side=30, rows=4, sag=12)
    gable(a, 26, -78, 34, 46, TEAL_ROOF, lean=4, over=8, rows=3, face=CREAM)
    window(a, 27, -94, 16, 18, "round", sill=False)
    door(a, -18, 0, 32, 54)
    window(a, -58, -38, 26, 26, "square")
    window(a, 40, -40, 34, 28, "square", lean=-1)
    planter(a, 40, -14, 44)
    for x in (-84, -2, 72):
        beam(a, x, -76, x + 2, -16, 6)


def house_turret(a):
    wall(a, -20, 70, -94, 0, MAUVE, side=22, lean=-2)
    hip(a, -20, 70, -92, 58, ROSE_ROOF, side=22, rows=4)
    wall(a, -70, -14, -140, 0, CREAM, lean=2, marks=False)
    cone(a, -42, -138, 34, 88, SLATE, bend=-13, rows=6)
    window(a, -42, -104, 18, 30, "arch")
    window(a, -42, -46, 18, 24, "arch", lit=False)
    door(a, 14, 0, 30, 54)
    window(a, 48, -44, 24, 30, "arch")


def house_tall(a):
    chimney(a, -30, -206, 18, 40, -4)
    wall(a, -46, 40, -104, 0, CLAY, side=22, lean=2)
    wall(a, -58, 50, -188, -104, SAGE, side=22, lean=-5, footing=False)
    beam(a, -64, -104, 68, -110, 11)
    hip(a, -58, 50, -186, 54, UMBER, side=22, rows=4, sag=10)
    window(a, -24, -146, 22, 32, "arch")
    window(a, 22, -148, 22, 32, "arch", lit=False)
    door(a, -12, 0, 30, 56)
    window(a, 21, -52, 22, 26, "square")
    for x, t in ((-52, 6), (-1, -2), (48, -7)):
        beam(a, x, -108, x + t, -184, 6)
    a.stroke([(52, -96), (78, -98), (104, -90)], INK, 1.3, .8, .8)
    for x, c in ((60, "#c9798a"), (74, "#e6c9a2"), (90, "#7c9a8a")):
        a.shape(hew([(x, -96), (x + 11, -97), (x + 10, -80), (x + 1, -79)], 1.4), c, INK, (0, -.3), w=.8)


def house_boarded(a):
    wall(a, -66, 52, -86, 0, ("#a1909c", "#7e6e80", "#5e5064"), side=26, lean=6)
    hip(a, -66, 52, -82, 54, MOSS_ROOF, side=26, rows=4, sag=19, seed=3)
    a.shape(spline([(-38, -122), (-18, -130), (-6, -116), (8, -118), (2, -102), (-20, -98), (-34, -106)], step=2), "#2e1e34", w=1.1)
    beam(a, -34, -126, -6, -100, 4)
    door(a, -24, 0, 30, 52)
    beam(a, -44, -44, -4, -26, 6)
    window(a, 24, -42, 24, 28, "boarded", lit=False)
    vine(a, [(-68, -4), (-74, -30), (-62, -56), (-72, -84), (-52, -100)], LEAF, 6)
    shrub(a, 56, 8, 24, 20, LEAF, None, 2)


def house_round(a):
    """A round little hut under a mushroom of a roof."""
    body = spline([(-52, 0, 1), (-58, -38), (-48, -74), (0, -84), (46, -76), (56, -40), (50, 0, 1), (0, 6)], step=3)
    a.shape(body, CREAM[0], CREAM[1], (-.14, -.04), w=1.5)
    stones(a, -50, 50, 2, 13)
    cap = [(-78, -66, 1), (-62, -112), (-22, -144), (10, -152), (50, -130), (76, -92), (80, -68, 1), (38, -76), (-4, -66), (-42, -76)]
    roof(a, cap, ROSE_ROOF, 5, 2)
    for x, y, r in ((-36, -108, 8), (20, -126, 6), (46, -96, 7)):
        a.shape(oval(x, y, r, r * .8), CREAM[0], CREAM[1], w=.9)
    door(a, -6, 0, 30, 52)
    window(a, 30, -40, 20, 20, "round")
    window(a, -38, -42, 14, 18, "arch", lit=False)


def house_porch(a):
    chimney(a, 48, -122, 20, 48, 6)
    wall(a, -70, 62, -92, 0, SAGE, side=26)
    hip(a, -70, 62, -90, 62, ROSE_ROOF, side=26, rows=4)
    window(a, -36, -54, 24, 30, "arch")
    window(a, 30, -56, 24, 30, "arch")
    door(a, -2, 0, 30, 54)
    hip(a, -76, 70, -68, 24, UMBER, rows=2, crest=False, inset=.1)
    for x, t in ((-68, -2), (-26, 1), (24, -1), (64, 3)):
        beam(a, x, -66, x + t, 8, 6)
    for x0, x1 in ((-66, -30), (28, 62)):
        beam(a, x0, -10, x1, -12, 5)
    lantern(a, 22, -46, .8)


def house_shed(a):
    wall(a, -50, 44, -62, 0, ("#a5704e", "#7e4e3e", "#5a3430"), side=20, footing=False)
    for x in (-32, -12, 10, 28):
        a.stroke([(x, -58), (x + 2, -30), (x, -3)], "#5a3430", 1.6)
    roof(a, [(-62, -54, 1), (-54, -86), (-18, -96), (30, -104, 1), (70, -82), (66, -56, 1), (2, -62)], MOSS_ROOF, 3, 1)
    door(a, -12, 0, 28, 46, step=False, kind="square", frame=WOOD)
    window(a, 24, -34, 16, 16, "square", lit=False)
    barrel(a, 62, 8, .8)
    crate(a, -62, 8, .8, 1)


def house_bay(a):
    chimney(a, -44, -160, 20, 46, -5)
    wall(a, -68, 62, -126, 0, ("#c2a0a0", "#9c7c88", "#785e6e"), side=28, lean=-3)
    hip(a, -68, 62, -124, 56, SLATE, side=28, rows=4, sag=10)
    gable(a, 22, -126, 36, 56, PLUM, lean=6, over=8, rows=4, face=CREAM)
    window(a, 24, -142, 18, 20, "arch", sill=False)
    # A bay window bulging over the street.
    a.shape(hew([(-58, -62), (-52, -108), (-6, -110), (2, -63)], 1.6), WOOD[0], WOOD[1])
    for x, w in ((-41, 13), (-26, 15), (-10, 12)):
        window(a, x, -86, w, 32, "square", sill=False, halo=x == -26)
    beam(a, -62, -60, 6, -62, 8)
    hip(a, -60, 4, -108, 18, ROSE_ROOF, rows=2, crest=False)
    door(a, 30, 0, 30, 54)
    window(a, -30, -30, 22, 22, "square", lit=False)


def house_tower_a(a):
    """A thin lookout with a bent hat."""
    wall(a, -30, 26, -152, 0, ("#ab8fa0", "#866c86", "#65506a"), side=16, lean=2)
    cone(a, -1, -148, 36, 110, TEAL_ROOF, bend=20, rows=8)
    window(a, -2, -124, 16, 24, "arch")
    window(a, -3, -78, 14, 20, "round", lit=False)
    door(a, -2, 0, 26, 48)
    vine(a, [(40, -140), (30, -112), (38, -82)], LEAF, 5)


def house_arch(a):
    """A house bridging an alley: two feet and a room over the gap."""
    wall(a, -88, -40, -70, 0, STONE, footing=False, marks=False)
    wall(a, 40, 84, -70, 0, STONE, side=18, footing=False, marks=False)
    wall(a, -96, 90, -132, -70, CREAM, side=20, footing=False, lean=-4)
    a.shape(spline([(-42, -70, 1), (-34, -52), (-4, -62), (30, -52), (42, -70, 1)], step=3), STONE[0], STONE[1])
    hip(a, -96, 90, -130, 52, PLUM, side=20, rows=4, sag=11)
    for x in (-62, -4, 54):
        window(a, x, -102, 20, 24, "arch", lit=x != -4)
    for x, t in ((-92, 2), (-32, -3), (28, 3), (86, -2)):
        beam(a, x, -72, x + t, -130, 6)
    beam(a, -100, -70, 96, -74, 9)
    lantern(a, -2, -46, .9)


def house_green(a):
    """A patched glasshouse going gently to seed."""
    body = [(-70, 0, 1), (-72, -52, 1), (-34, -92), (2, -108, 1), (40, -88), (70, -50, 1), (68, 0, 1)]
    shape = spline(body, step=3)
    a.glow(0, -40, 96, 74, "#f0e8a0", .35)
    a.shape(shape, "#a8c4b8", "#7c9c98", (-.14, -.06), w=1.5)
    for x, y, rx in ((-44, -4, 20), (-6, -6, 26), (38, -4, 22)):
        shrub(a, x, y, rx, rx * .9, LEAF, "#e59aa8" if x < 0 else None, abs(x) % 3)
    a.grad(shape, [(0, "#f4fff0", .5), (.6, "#f4fff0", .12), (1, "#f4fff0", 0)])
    for pts in ([(-72, -52), (0, -58), (70, -50)], [(-36, -90), (-37, -46), (-36, 0)], [(2, -108), (1, -54), (3, 0)], [(38, -88), (39, -46), (38, 0)]):
        a.stroke(pts, WOOD[1], 3.2, .8, .8)
    a.stroke([(-72, -52), (-34, -92), (2, -108), (40, -88), (70, -50)], WOOD[0], 6.0, .8, .8)
    stones(a, -74, 72, 3, 12)


def windmill(a):
    """The old mill's tower; its sails are a separate, turning piece."""
    body = hew([(-52, 0), (-36, -176), (34, -180), (54, 0)], 3)
    a.shape(body, CREAM[0], CREAM[1], (-.2, -.02), w=1.7)
    a.grad(body, [(0, "#3b2050", .28), (.45, "#3b2050", 0), (1, "#ffd89a", .14)])
    stones(a, -56, 56, 2, 18)
    for x, y, w in ((-30, -50, 18), (14, -100, 22), (-18, -140, 16)):
        a.stroke([(x, y), (x + w * .5, y - 2), (x + w, y)], CREAM[2], 1.2)
    door(a, -4, 0, 30, 52)
    window(a, 0, -96, 20, 26, "arch")
    cone(a, -1, -172, 46, 66, ROSE_ROOF, bend=-8, rows=4)
    a.shape(oval(0, -176, 9, 9), WOOD[0], WOOD[1])


def sails(a):
    for i, (length, turn) in enumerate(((104, -.06), (96, .04), (108, 0), (99, -.03))):
        t = i * pi / 2 + .5 + turn
        c, s = cos(t), sin(t)

        def p(u, v):
            return (c * u - s * v, s * u + c * v)
        a.shape(hew([p(26, 2), p(length, 3), p(length - 4, 30), p(30, 24)], 1.6), CREAM[0] if i % 2 else "#d8b0a8", CREAM[1], (-.05, -.1), w=1.2)
        for u in (48, 70, 90):
            a.stroke([p(u, 3), p(u - 2, 26)], WOOD[1], 1.8)
        beam(a, *p(4, 0), *p(length + 4, 0), 5.5)
    a.shape(oval(0, 0, 10, 10), GOLD[0], GOLD[1])


HOUSES = {
    "house_narrow": house_narrow, "house_wide": house_wide, "house_turret": house_turret, "house_tall": house_tall,
    "house_boarded": house_boarded, "house_round": house_round, "house_porch": house_porch, "house_shed": house_shed,
    "house_bay": house_bay, "house_tower": house_tower_a, "house_arch": house_arch, "house_green": house_green,
    "windmill": windmill, "windmill_sails": sails,
}


def build(manifest):
    for name, draw in {**LANDMARKS, **HOUSES}.items():
        pen = Pen()
        draw(pen)
        pen.save(name, manifest)
