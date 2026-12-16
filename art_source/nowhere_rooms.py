"""Nowhere's four interiors. Each room is a painted shell (wall and floor) plus furniture
pieces the game sorts by depth. (0, 0) is the middle of the floor."""
import json
from random import Random

from nowhere_kit import (Pen, spline, hew, oval, arch, beam, window, door, lantern, vine, shrub, planter, barrel, crate, gear,
                         banner, icon, awning, INK, PLUM, SLATE, ROSE_ROOF, UMBER, CREAM, ROSE, MAUVE, CLAY, SAGE, STONE, WOOD, GOLD,
                         BANNER_PLUM, BANNER_WINE, LEAF, GLOW, GLOW_HOT)

# wall lit, wall shade, floor tones, rug
THEMES = {
    "home": (("#c99a8c", "#a87d7c"), ("#a8714e", "#9a6448", "#b17a55", "#935f45"), ("#8a4e66", "#6e3a54", "#d9b07a")),
    "odd_shop": (("#8a6486", "#6e4c6e"), ("#8e5f4a", "#825442", "#9a6a50", "#7a4e3e"), ("#566a72", "#41525c", "#d9b07a")),
    "workshop": (("#8d7480", "#705c6a"), ("#7d6a6c", "#736062", "#877276", "#6a595c"), ("#7a6a48", "#5e5238", "#c99a5a")),
    "town_hall": (("#a98ea4", "#8a7190"), ("#b79b97", "#a98d8d", "#c2a7a0", "#9f8486"), ("#6d3f6e", "#502c54", "#e3ae55")),
    "inn": (("#b4846c", "#94685c"), ("#9a6a50", "#8c5e48", "#a67556", "#825440"), ("#4e6a66", "#3a524e", "#e0b56c")),
    "archive": (("#6c6488", "#524c70"), ("#7a5c5c", "#6e5254", "#866664", "#644a4c"), ("#6e3048", "#522238", "#d9b07a")),
}


def shell(a, name, seed):
    wall, floor, rug = THEMES[name]
    r = Random(seed)
    a.fill([(-340, -210), (340, -210), (340, 200), (-340, 200)], "#21162a")
    back = hew([(-292, -178), (288, -182), (296, -54), (-298, -52)], 4)
    a.shape(back, wall[0], wall[1], (0, -.12), w=2.4)
    a.grad(back, [(0, "#1c0e28", .55), (.55, "#1c0e28", 0), (1, "#ffd89a", .14)])
    for x in (-238, -150, -30, 112, 214):
        a.stroke([(x, -150 + (x % 37)), (x + 9, -153 + (x % 37)), (x + 20, -149 + (x % 37))], wall[1], 2.0, opacity=.9)
    boards = hew([(-300, -54), (298, -56), (314, 172), (-316, 176)], 4)
    a.shape(boards, floor[0], floor[1], (0, -.04), w=2.4)

    def planks():
        y = -52.0
        row = 0
        while y < 176:
            tall = 22 + row * 1.6
            x = -320.0 - (row % 3) * 37
            while x < 320:
                wide = r.choice((86, 124, 152, 104))
                if name == "town_hall" or name == "workshop":
                    wide = r.choice((54, 72, 63))
                a.shape(hew([(x + 1, y + 1), (x + wide - 1, y), (x + wide - 2, y + tall - 1), (x + 2, y + tall)], 1.3, 24),
                        floor[r.randrange(4)], w=.7, ink="#4a3038")
                if r.random() < .5:
                    a.stroke([(x + 8, y + 5), (x + wide * .45, y + 4), (x + wide * .7, y + 5.5)], "#e2c0a0", 1.1, opacity=.55)
                x += wide
            y += tall
            row += 1
    a.within(boards, planks)
    a.grad(boards, [(0, "#1c0e28", .42), (.3, "#1c0e28", 0), (.8, "#1c0e28", 0), (1, "#1c0e28", .4)])
    # Skirting, ceiling beam and corner posts.
    beam(a, -300, -54, 298, -57, 12)
    beam(a, -304, -178, 300, -183, 18)
    for x in (-294, 292):
        beam(a, x, -44, x * .985, -184, 18)
    # The way out: a mat and a sill of daylight at the near edge.
    a.shape(spline([(-48, 176, 1), (-42, 146), (0, 138), (44, 144), (50, 174, 1)], step=3), "#2c1c32", w=1.6)
    a.glow(0, 168, 70, 34, "#c8b0f0", .45)
    a.shape(hew([(-52, 132), (50, 130), (56, 150), (-56, 152)], 2), rug[0], rug[1], (0, -.2), w=1.2)


def woven_rug(a, name, cx, cy, rx, ry):
    _, _, rug = THEMES[name]
    pts = spline([(cx - rx, cy), (cx - rx * .72, cy - ry * .86), (cx, cy - ry), (cx + rx * .76, cy - ry * .84), (cx + rx, cy + 2), (cx + rx * .7, cy + ry * .9), (cx - 4, cy + ry), (cx - rx * .76, cy + ry * .82)], step=5)
    a.shape(pts, rug[0], rug[1], (-.03, -.06), w=1.8)
    a.stroke([(cx - rx * .8, cy), (cx - rx * .55, cy - ry * .66), (cx, cy - ry * .76), (cx + rx * .6, cy - ry * .62), (cx + rx * .8, cy + 2), (cx + rx * .54, cy + ry * .68), (cx, cy + ry * .76), (cx - rx * .6, cy + ry * .6), (cx - rx * .8, cy)], rug[2], 3.0, .8, .8)
    for i, (u, v) in enumerate(((-.36, -.2), (.3, .24), (.02, -.04), (-.14, .36), (.42, -.26))):
        icon(a, cx + u * rx, cy + v * ry, 9 - i % 3, "star", (rug[2], rug[1], rug[1]))


# ---------------------------------------------------------------- shells
def room_home(a):
    shell(a, "home", 3)
    window(a, -44, -122, 54, 54, "round", lit=False, sill=True)
    a.glow(-44, -122, 70, 60, "#b8a8ff", .28)
    for x, y in ((-54, -132), (-36, -116), (-30, -136)):
        a.fill(oval(x, y, 1.8, 1.8), "#fff4d0")
    # Curtains tied back.
    for s in (-1, 1):
        x = -44 + s * 36
        a.shape(spline([(x - 12 * s, -160), (x + 6 * s, -158, 1), (x + 4 * s, -124), (x + 10 * s, -86, 1), (x - 4 * s, -90), (x + s, -122), (x - 10 * s, -150)], step=2), BANNER_WINE[0], BANNER_WINE[1], w=1.2)
    beam(a, -92, -164, 6, -166, 6)
    a.stroke([(76, -168), (96, -150), (128, -152), (146, -170)], INK, 1.4)
    for x, c in ((88, "#c9798a"), (108, "#e6c9a2"), (128, "#7c9a8a")):
        a.shape(hew([(x, -154), (x + 12, -153), (x + 6, -138)], .8, 4), c, w=.9)
    woven_rug(a, "home", -6, 40, 134, 56)


def room_odd_shop(a):
    shell(a, "odd_shop", 5)
    for y in (-128, -90):
        beam(a, -262, y, -96, y - 2, 7)
        beam(a, 100, y - 1, 260, y + 1, 7)
    r = Random(11)
    for y in (-132, -94):
        for x0, x1 in ((-256, -104), (108, 254)):
            x = x0
            while x < x1:
                c = r.choice((("#7d5a86", "#5c3f66"), ("#8aa08c", "#657a6a"), ("#b8606a", "#8e4454"), ("#6c7fa0", "#4e5e7e"), ("#c98d5a", "#99603e")))
                h = r.choice((18, 24, 15, 21))
                a.shape(spline([(x - 9, y, 1), (x - 8, y - h * .66), (x - 3, y - h * .8, 1), (x - 4, y - h), (x + 4, y - h), (x + 3, y - h * .8, 1), (x + 8, y - h * .62), (x + 9, y, 1)], step=2), c[0], c[1], w=1.0)
                a.stroke([(x - 5, y - h * .5), (x - 4, y - h * .2)], "#f4e8ff", 1.6, opacity=.7)
                x += r.choice((22, 27, 25))
    awning(a, -86, 86, -130, 30, BANNER_WINE, CREAM, 8, 14)
    window(a, 0, -90, 46, 38, "square", sill=False)
    for x, y in ((-62, -168), (64, -170)):
        a.stroke([(x, -182), (x + 1, y + 18)], INK, 1.4)
        lantern(a, x, y + 22, .9)
    woven_rug(a, "odd_shop", 0, 74, 120, 42)


def room_workshop(a):
    shell(a, "workshop", 9)
    window(a, 56, -122, 40, 44, "square", sill=True)
    # A pegboard of tools and a wall of gears.
    a.shape(hew([(-86, -164), (24, -168), (26, -86), (-84, -82)], 2), "#a5704e", "#7e4e3e")
    for x, h in ((-66, 50), (-42, 40), (-18, 56), (4, 34)):
        beam(a, x, -150, x + 2, -150 + h, 4.6)
        a.shape(hew([(x - 9, -154), (x + 10, -155), (x + 9, -144), (x - 8, -143)], .8, 4), "#9a98a8", "#6e6c80", w=1.0)
    for x, y, rad in ((132, -128, 30), (172, -100, 18), (108, -90, 12)):
        gear(a, x, y, rad, GOLD if rad > 20 else ("#8e8aa0", "#66627a", "#46425a"), 10)
    a.shape(hew([(196, -160), (262, -164), (264, -108), (198, -104)], 2), "#5c6e96", "#46567a")
    for pts in ([(206, -148), (228, -150), (230, -128), (252, -130)], [(208, -118), (240, -120)], [(214, -138), (216, -110)]):
        a.stroke(pts, "#d0e0f8", 1.8)
    for pts in ([(-270, -180), (-268, -130), (-226, -122), (-224, -60)], [(-250, -180), (-250, -150), (-190, -142), (-188, -58)]):
        a.stroke(pts, INK, 12, .95, .95)
        a.stroke(pts, "#b06a50", 8.4, .95, .95)


def room_town_hall(a):
    shell(a, "town_hall", 13)
    for x in (-168, 168):
        window(a, x, -116, 42, 82, "arch", sill=True)
    for x, pal, mark in ((-96, BANNER_PLUM, "star"), (96, BANNER_WINE, "hall")):
        banner(a, x, -166, 34, 88, pal, mark)
    for x in (-238, 236):
        a.shape(spline([(x - 16, -54, 1), (x - 13, -120), (x - 15, -172, 1), (x + 14, -173, 1), (x + 16, -118), (x + 17, -55, 1)], step=4), "#e0c6c4", "#b394a4", (-.3, -.02))
        for y in (-58, -170):
            beam(a, x - 22, y, x + 22, y - 2, 11, STONE)
    a.shape(oval(0, -138, 34, 32), GOLD[0], GOLD[1], w=1.8)
    a.shape(oval(0, -138, 25, 23), "#6d3f6e", "#502c54", w=1.0)
    icon(a, 0, -137, 15, "eye")
    a.shape(spline([(-42, -54, 1), (-30, 60), (-46, 132, 1), (46, 130, 1), (30, 58), (40, -56, 1)], step=6), "#7a3e62", "#5a2a4a", (-.06, -.02), w=1.8)
    for s in (-1, 1):
        a.stroke([(s * 34, -52), (s * 24, 60), (s * 38, 128)], GOLD[0], 3.0, .8, .8)


def room_inn(a):
    shell(a, "inn", 17)
    for x in (-184, 188):
        window(a, x, -118, 44, 50, "square", sill=True)
    # A key board with its hooks full again, and a welcome.
    a.shape(hew([(-58, -164), (60, -167), (62, -104), (-56, -101)], 2), "#a5704e", "#7e4e3e")
    for i, x in enumerate(range(-42, 56, 19)):
        for y in (-148, -124):
            a.fill(oval(x, y - 5, 2.2, 2.2), "#3a2a36")
            a.stroke([(x, y - 4), (x + 1, y + 6)], GOLD[0], 2.4, .9, .9)
            a.shape(oval(x + 1, y + 9, 3.6, 3.4), GOLD[i % 2], w=.9)
    for x in (-108, 112):
        a.stroke([(x, -182), (x + 1, -150)], INK, 1.4)
        lantern(a, x, -144, .9)
    woven_rug(a, "inn", 6, 62, 116, 46)


def room_archive(a):
    shell(a, "archive", 23)
    r = Random(31)
    # Shelves climbing out of sight either side of a tall round window.
    for x0, x1 in ((-274, -84), (86, 276)):
        for y in (-140, -106, -70):
            x = x0 + 4
            while x < x1 - 8:
                c = r.choice(("#8e4a54", "#5a6a80", "#8a7a4c", "#6d4a6e", "#5f7b6d", "#a5704e"))
                h = r.choice((22, 27, 19, 25))
                a.shape(hew([(x, y), (x + 1, y - h), (x + 9, y - h - 1), (x + 9, y)], .7, 5), c, INK, (-.2, 0), w=.9)
                x += r.choice((10, 11, 16, 10))
            beam(a, x0, y + 3, x1, y + 1, 6)
        for x in (x0, x1):
            beam(a, x, -54, x, -178, 9)
    window(a, 0, -116, 62, 62, "round", lit=False, sill=True)
    a.glow(0, -116, 90, 80, "#c8d8ff", .3)
    woven_rug(a, "archive", -4, 54, 128, 48)


# ---------------------------------------------------------------- furniture
def bed(a):
    a.shape(hew([(-62, -12), (60, -16), (64, 6), (-60, 10)], 1.8), WOOD[1], WOOD[2])
    for x, h in ((-62, 66), (60, 46)):
        beam(a, x, 14, x, -h, 10)
        a.shape(oval(x, -h - 6, 7, 7), GOLD[0], GOLD[1])
    a.shape(spline([(-56, -10, 1), (-58, -40), (-20, -48), (24, -42), (56, -38), (58, -6, 1), (4, -2)], step=3), "#e8d6c0", "#c4ac9e")
    a.shape(spline([(-20, -46, 1), (20, -44), (57, -38), (62, 0, 1), (30, 8), (-4, 4), (-28, 8, 1), (-24, -22)], step=3), "#8a4e7a", "#6a3660", (-.1, -.08))
    for x, y, c in ((-6, -28, "#c98d5a"), (26, -20, "#7c9a8a"), (42, -4, "#c4909a")):
        a.shape(hew([(x, y), (x + 15, y - 2), (x + 14, y + 12), (x - 1, y + 13)], 1), c, w=1.0)
    a.shape(spline([(-52, -34), (-46, -54), (-28, -52), (-24, -38), (-36, -30)], step=2), CREAM[0], CREAM[1])


def hearth(a):
    a.glow(0, -20, 110, 80, "#ffb860", .5)
    a.shape(spline([(-52, 0, 1), (-50, -62), (-34, -86), (32, -88), (50, -60), (54, 0, 1)], step=3), STONE[0], STONE[1])
    for x, y, w in ((-44, -20, 16), (30, -40, 15), (-30, -66, 18), (20, -70, 14), (-46, -46, 12)):
        a.stroke([(x, y), (x + w * .5, y - 2), (x + w, y)], STONE[2], 1.4)
    a.shape(arch(0, 0, 58, 56), "#2e1a26", w=1.4)
    for pts, c in (([(-20, -2, 1), (-24, -20), (-12, -16, 1), (-8, -40), (0, -24, 1), (10, -46), (14, -20, 1), (24, -26), (20, -2, 1)], "#e8843c"),
                   ([(-12, -2, 1), (-12, -14), (-4, -12, 1), (0, -28), (8, -10, 1), (13, -17), (12, -2, 1)], GLOW_HOT)):
        a.shape(spline(pts, step=2), c, w=.8)
    beam(a, -20, -4, 20, -10, 7)
    beam(a, -64, -88, 62, -92, 11)
    for x, c in ((-44, "#8fbcac"), (34, "#c4909a")):
        a.shape(spline([(x - 7, -94, 1), (x - 9, -108), (x - 3, -114), (x + 5, -108), (x + 6, -95, 1)], step=2), c, INK, (0, -.2), w=1.0)


def table(a):
    for x in (-34, 30):
        beam(a, x, 0, x - 1, -32, 7)
    a.shape(spline([(-48, -34), (-20, -46), (24, -47), (46, -35), (18, -24), (-24, -23)], step=3), "#a5704e", "#7e4e3e", (-.02, -.2))
    a.shape(spline([(-16, -40, 1), (-20, -52), (-8, -62), (4, -52), (2, -40, 1)], step=2), "#8fbcac", "#5f8f89")
    a.stroke([(3, -50), (13, -54), (17, -60)], INK, 4.0, .9, .6)
    for x in (16, 30):
        a.shape(hew([(x - 5, -36), (x - 6, -45), (x + 5, -46), (x + 4, -36)], .5, 3), CREAM[0], CREAM[1], w=.9)


def chair(a):
    for x in (-13, 12):
        beam(a, x, 0, x, -22, 5)
    a.shape(hew([(-17, -26), (15, -28), (17, -19), (-16, -17)], 1), "#a5704e", "#7e4e3e")
    for x in (-13, 12):
        beam(a, x, -24, x + 1, -52, 4.6)
    beam(a, -16, -50, 16, -53, 6)


def shelf(a):
    a.shape(hew([(-42, 0), (-44, -104), (40, -108), (42, -1)], 2), WOOD[0], WOOD[1])
    r = Random(4)
    for y in (-76, -44, -10):
        a.fill(hew([(-36, y - 26), (34, -28 + y), (34, y - 1), (-36, y)], 1), "#3a2430")
        x = -33
        while x < 28:
            c = r.choice(("#8e4a54", "#5a6a80", "#8a7a4c", "#6d4a6e", "#5f7b6d"))
            h = r.choice((20, 24, 17))
            a.shape(hew([(x, y - 2), (x + 1, y - h), (x + 8, y - h - 1), (x + 8, y - 2)], .8, 5), c, INK, (-.2, 0), w=.9)
            x += r.choice((9, 10, 14))
        beam(a, -42, y + 2, 40, y, 6)


def dresser(a):
    a.shape(hew([(-38, 0), (-40, -50), (36, -53), (38, -1)], 2), "#8a5a6c", "#6a4054")
    for y in (-34, -14):
        beam(a, -36, y, 34, y - 2, 4)
        for x in (-14, 14):
            a.shape(oval(x, y + 9, 2.8, 2.8), GOLD[0], GOLD[1], w=.9)
    a.shape(oval(-18, -62, 9, 10), "#c4909a", "#9e6c80")
    lantern(a, 16, -66, .9)


def pot_plant(a):
    shrub(a, 0, -16, 20, 20, LEAF, "#e59aa8", 1)
    a.shape(hew([(-15, -22), (15, -23), (10, 0), (-11, 1)], 1.2), CLAY[0], CLAY[1])


def display_stand(a):
    """An empty plinth waiting for something worth keeping."""
    a.shape(spline([(-20, 0, 1), (-12, -8), (-10, -34), (-20, -40, 1), (20, -42, 1), (10, -34), (12, -8), (20, -1, 1)], step=2), STONE[0], STONE[1])
    a.shape(oval(0, -42, 19, 5), "#8a4e66", "#6e3a54")


def counter(a):
    a.shape(hew([(-104, 0), (-106, -44), (102, -47), (104, -2)], 2.4), WOOD[0], WOOD[1])
    for x in (-68, -22, 26, 70):
        a.shape(hew([(x - 17, -8), (x - 17, -34), (x + 16, -35), (x + 16, -9)], 1.2), "#a5704e", "#7e4e3e", w=1.0)
        icon(a, x, -21, 8, ("bag", "star", "eye", "flask")[(x + 70) // 46 % 4])
    a.shape(hew([(-114, -44), (110, -48), (112, -38), (-112, -34)], 2), "#bd8a60", "#96644a")
    a.shape(spline([(-84, -48, 1), (-88, -66), (-76, -74), (-62, -66), (-64, -48, 1)], step=2), "#8fbcac", "#5f8f89")
    a.stroke([(52, -48), (52, -72)], INK, 3.0)
    a.stroke([(34, -70), (70, -74)], INK, 3.0)
    for x, y in ((34, -58), (70, -62)):
        a.stroke([(x, y - 12), (x - 9, y)], INK, 1.2)
        a.stroke([(x, y - 12), (x + 9, y)], INK, 1.2)
        a.shape(oval(x, y + 1, 11, 4), GOLD[0], GOLD[1], w=1.0)


def crate_stack(a):
    crate(a, -16, 0, 1.25, 2)
    crate(a, 18, 4, 1.0)
    crate(a, -6, -32, 1.0, -2)
    a.shape(spline([(8, -26), (12, -46), (22, -52), (28, -40), (24, -24)], step=2), "#8a6a9e", "#65487a")


def barrel_pair(a):
    barrel(a, -14, 0, 1.2)
    barrel(a, 16, 5, 1.0)


def workbench(a):
    for x in (-66, 62):
        beam(a, x, 4, x, -40, 9)
    a.shape(hew([(-80, -44), (78, -48), (80, -36), (-78, -32)], 2), "#a5704e", "#7e4e3e")
    beam(a, -66, -16, 62, -18, 7)
    gear(a, -44, -56, 12)
    a.shape(hew([(-18, -46), (-16, -72), (10, -74), (14, -46)], 1.4), "#8e8aa0", "#66627a")
    a.shape(oval(-3, -60, 7, 7), "#9fd8ff", w=1.0)
    a.glow(-3, -60, 26, 26, "#9fd8ff", .5)
    a.stroke([(10, -68), (26, -82), (38, -74)], INK, 2.6)
    beam(a, 30, -50, 62, -54, 5)
    a.shape(hew([(56, -62), (70, -63), (68, -50), (57, -49)], .6, 4), "#9a98a8", "#6e6c80")


def anvil(a):
    a.shape(hew([(-16, 0), (-12, -18), (12, -19), (18, 0)], 1.4), WOOD[0], WOOD[1])
    a.shape(spline([(-34, -36, 1), (26, -40, 1), (30, -30, 1), (12, -28), (8, -18, 1), (-10, -18, 1), (-14, -28), (-24, -30)], step=2), "#6a5a74", "#48384e", (-.02, -.3))
    a.stroke([(-26, -36), (10, -38)], "#a99ab4", 2.0)


def forge(a):
    a.glow(0, -30, 120, 90, "#ff9848", .55)
    a.shape(hew([(-46, 0), (-44, -52), (44, -55), (46, -1)], 2), CLAY[0], CLAY[1])
    a.shape(spline([(-30, -55, 1), (-20, -88), (-14, -142, 1), (16, -144, 1), (22, -90), (32, -56, 1)], step=3), STONE[0], STONE[1])
    a.shape(arch(0, -8, 52, 36), "#2e1a26", w=1.3)
    for x, y, r in ((-12, -16, 9), (6, -14, 11), (0, -24, 7), (16, -20, 6)):
        a.shape(oval(x, y, r, r * .7), "#e8843c", "#b8502c", w=.7)
        a.fill(oval(x - 1, y - 1, r * .4, r * .3), GLOW_HOT)


def contraption(a):
    """Half built. Nobody remembers what it was for."""
    a.shape(hew([(-36, 0), (-34, -16), (32, -18), (34, -1)], 1.4), WOOD[0], WOOD[1])
    a.shape(spline([(-24, -16, 1), (-28, -52), (-6, -70), (18, -58), (20, -18, 1)], step=3), "#7c9a8a", "#5a766a")
    gear(a, 20, -48, 15)
    a.stroke([(-14, -66), (-20, -92), (2, -104), (8, -94)], INK, 9, .95, .8)
    a.stroke([(-14, -66), (-20, -92), (2, -104), (8, -94)], "#b06a50", 5.6, .95, .8)
    a.shape(oval(-6, -40, 10, 10), "#fbeec4", "#d8c090")
    a.stroke([(-6, -40), (-2, -46)], INK, 1.8)


def ledger_desk(a):
    a.shape(hew([(-86, 0), (-90, -46), (86, -50), (88, -2)], 2.4), "#7a4a5c", "#5a3048")
    for x in (-46, 0, 46):
        a.shape(hew([(x - 17, -8), (x - 17, -36), (x + 16, -37), (x + 16, -9)], 1.2), "#8e5a6e", "#6c4058", w=1.0)
    icon(a, 0, -22, 10, "hall")
    a.shape(hew([(-98, -46), (94, -51), (96, -41), (-96, -36)], 2), "#bd8a60", "#96644a")
    a.shape(spline([(-30, -52, 1), (-6, -60), (2, -54, 1), (10, -60), (32, -54, 1), (28, -50), (2, -48), (-26, -49)], step=2), CREAM[0], CREAM[1], w=1.0)
    for y in (-56, -53):
        a.stroke([(-22, y), (-8, y - 1)], "#5a3a48", 1.0, straight=True)
        a.stroke([(10, y - 1), (24, y)], "#5a3a48", 1.0, straight=True)
    a.stroke([(46, -52), (56, -76), (68, -82)], "#e8d6c0", 4.0, .9, .1)
    lantern(a, -66, -62, .9)


def notice_board(a):
    for x in (-42, 40):
        beam(a, x, 2, x, -96, 7)
    a.shape(hew([(-52, -98), (50, -102), (52, -34), (-50, -31)], 2), "#a5704e", "#7e4e3e")
    for i, (x, y, w, h) in enumerate(((-44, -92, 26, 32), (-12, -94, 30, 24), (24, -92, 20, 34), (-40, -54, 30, 18), (-4, -64, 24, 28), (26, -52, 18, 16))):
        a.shape(hew([(x, y), (x + w, y - 2), (x + w - 1, y + h), (x + 1, y + h + 1)], .8), CREAM[0] if i % 2 else "#e8d6c0", CREAM[1], (0, -.1), w=.9)
        for k in range(3):
            a.stroke([(x + 4, y + 8 + k * 6), (x + w * .5, y + 7 + k * 6), (x + w - 5, y + 8 + k * 6)], "#7a5a68", 1.1)
    a.stroke([(-8, -82), (14, -86)], "#8e3f50", 2.6)
    beam(a, -58, -102, 56, -108, 8)


def hall_bench(a):
    for x in (-40, 38):
        beam(a, x, 2, x, -18, 7)
    a.shape(hew([(-52, -24), (50, -27), (52, -16), (-50, -13)], 1.4), "#8a4e66", "#6e3a54")


PIECES = {
    "bed": bed, "hearth": hearth, "table": table, "chair": chair, "shelf": shelf, "dresser": dresser, "pot_plant": pot_plant,
    "display_stand": display_stand, "counter": counter, "crate_stack": crate_stack, "barrel_pair": barrel_pair,
    "workbench": workbench, "anvil": anvil, "forge": forge, "contraption": contraption, "ledger_desk": ledger_desk,
    "notice_board": notice_board, "hall_bench": hall_bench,
}

SHELLS = {"home": room_home, "odd_shop": room_odd_shop, "workshop": room_workshop, "town_hall": room_town_hall, "inn": room_inn, "archive": room_archive}

# name, x, y, footprint (w, h) with 0 meaning walk-through
FURNITURE = {
    "home": [("bed", -190, 10, 130, 30), ("dresser", -110, -40, 78, 20), ("shelf", 214, -36, 86, 22), ("hearth", 96, -40, 106, 24),
             ("table", 150, 80, 92, 26), ("chair", 92, 92, 34, 14), ("chair", 212, 84, 34, 14), ("pot_plant", -246, -30, 30, 14),
             ("pot_plant", -240, 122, 30, 14), ("pot_plant", 252, 130, 30, 14)],
    "odd_shop": [("counter", 0, -4, 222, 34), ("crate_stack", -232, -12, 70, 26), ("barrel_pair", 232, -14, 62, 24),
                 ("shelf", -226, 104, 86, 22), ("crate_stack", 224, 100, 70, 26), ("pot_plant", -132, 134, 30, 14), ("display_stand", 140, 24, 40, 14)],
    "workshop": [("forge", -190, -34, 96, 26), ("workbench", 150, -22, 164, 30), ("anvil", -112, 34, 56, 18), ("contraption", 214, 92, 72, 26),
                 ("barrel_pair", -244, 92, 62, 24), ("crate_stack", -190, 128, 70, 26), ("shelf", 252, -26, 80, 20)],
    "town_hall": [("ledger_desk", 0, -10, 188, 34), ("notice_board", -176, -22, 112, 18), ("shelf", 196, -34, 86, 22), ("hall_bench", -150, 62, 104, 18),
                  ("hall_bench", 150, 60, 104, 18), ("hall_bench", -158, 118, 104, 18), ("hall_bench", 156, 116, 104, 18), ("pot_plant", -262, -30, 30, 14), ("pot_plant", 262, -28, 30, 14)],
    "inn": [("bed", -210, -18, 130, 30), ("bed", 204, -18, 130, 30), ("counter", -4, -14, 222, 34), ("table", -170, 100, 92, 26),
            ("chair", -228, 104, 34, 14), ("chair", -112, 108, 34, 14), ("hall_bench", 180, 112, 104, 18), ("pot_plant", 258, 62, 30, 14), ("pot_plant", -256, 40, 30, 14)],
    "archive": [("shelf", -238, -20, 86, 22), ("shelf", -148, -30, 86, 22), ("shelf", 154, -30, 86, 22), ("shelf", 244, -20, 86, 22),
                ("ledger_desk", 0, -8, 188, 34), ("table", -180, 104, 92, 26), ("chair", -118, 112, 34, 14), ("hall_bench", 178, 104, 104, 18), ("pot_plant", 260, 140, 30, 14)],
}


def build(manifest):
    for name, draw in PIECES.items():
        pen = Pen()
        draw(pen)
        pen.save("in_" + name, manifest)
    for name, draw in SHELLS.items():
        pen = Pen()
        draw(pen)
        pen.save("shell_" + name, manifest)
    return {name: [["in_" + n, x, y, w, h] for n, x, y, w, h in rows] for name, rows in FURNITURE.items()}


def preview(out, art, inline):
    parts, i = [], 0
    for name, rows in FURNITURE.items():
        ox, oy = 340 + (i % 2) * 680, 210 + (i // 2) * 420
        body = inline("shell_" + name, art, 0, 0) + "".join(inline("in_" + n, art, x, y) for n, x, y, _, _ in sorted(rows, key=lambda r: r[2]))
        parts.append(f'<g transform="translate({ox} {oy})">{body}</g>')
        i += 1
    out.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="1360" height="840">{"".join(parts)}</svg>\n', encoding="utf-8")
