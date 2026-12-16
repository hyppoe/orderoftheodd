"""009C pieces: decorations, quest objects, and what neglect and restoration do to a building.
(0, 0) is where a piece meets the ground (for wall art, its lower middle)."""
from math import cos, pi, sin

import nowhere_buildings
import nowhere_folk
from nowhere_kit import (Pen, spline, hew, oval, arch, beam, lantern, icon, vine, shrub, planter, crate, barrel, banner, gear,
                         INK, PLUM, SLATE, UMBER, CREAM, ROSE, MAUVE, CLAY, SAGE, STONE, WOOD, GOLD, BANNER_PLUM, BANNER_WINE,
                         LEAF, PINE, GLOW, GLOW_HOT)

WHITE = "#f7ecd6"


# ---------------------------------------------------------------- decorations
def armchair(a):
    for x in (-19, 17):
        beam(a, x, 1, x * .96, -9, 5.4)
    a.shape(spline([(-22, -18), (-24, -48), (-12, -58), (10, -60), (22, -48), (21, -18)], step=3), "#8a4e66", "#6e3a54")
    a.shape(spline([(-20, -8), (-22, -20), (0, -24), (22, -21), (20, -8), (0, -5)], step=3), "#9d5c74", "#7a425c")
    for s, x in ((-1, -23), (1, 22)):
        a.shape(spline([(x - 7, -9), (x - 8, -28), (x, -34), (x + 8, -28), (x + 6, -9)], step=2), "#8a4e66", "#6e3a54", (-.2, -.1))
    a.stroke([(-10, -46), (0, -42), (10, -47)], "#5a2e46", 1.3)
    a.shape(oval(6, -30, 9, 7), GOLD[0], GOLD[1])


def tea_table(a):
    for x in (-18, 16):
        beam(a, x * 1.15, 1, x * .8, -24, 4.6)
    a.shape(spline([(-28, -26), (-8, -34), (18, -33), (28, -25), (10, -19), (-16, -19)], step=3), "#a5704e", "#7e4e3e", (-.02, -.2))
    a.shape(spline([(-26, -26, 1), (26, -26, 1), (22, -16), (8, -20), (-4, -13), (-14, -20), (-24, -17)], step=2), CREAM[0], CREAM[1], (0, -.1))
    a.shape(spline([(-12, -30, 1), (-15, -40), (-5, -47), (5, -40), (3, -30, 1)], step=2), "#8fbcac", "#5f8f89")
    a.stroke([(4, -38), (12, -41), (15, -46)], INK, 3.6, .9, .6)
    a.shape(hew([(11, -27), (10, -34), (19, -35), (18, -27)], .5, 3), CREAM[0], CREAM[1], w=.9)


def moon_picture(a):
    a.shape(hew([(-22, -2), (-24, -38), (20, -40), (23, -4)], 1.6), GOLD[0], GOLD[1], w=1.6)
    a.shape(hew([(-18, -6), (-19, -34), (16, -35), (18, -8)], 1), "#3e3766", "#2c274e", (-.05, -.08), w=1.0)
    a.shape(spline([(-4, -30, 1), (6, -26), (7, -17), (-2, -11, 1), (2, -19), (1, -25)], step=2), "#f4e2b0", "#d9bc7c", w=.9)
    for x, y in ((-12, -27), (10, -31), (-10, -15), (12, -16)):
        a.fill(oval(x, y, 1.4, 1.4), "#fff4d0")
    a.stroke([(-9, -43), (0, -52), (8, -43)], INK, 1.2)


def patch_map(a):
    a.shape(hew([(-30, -1), (-31, -35), (28, -38), (31, -3)], 2), "#e6c9a2", "#c29d86", w=1.4)
    for pts, c in (([(-27, -30), (-12, -34), (-8, -22), (-24, -18)], "#98a085"), ([(-4, -30), (20, -33), (24, -20), (2, -16)], "#c4909a"),
                   ([(-18, -15), (2, -13), (0, -5), (-21, -6)], "#8fbcac")):
        a.shape(hew(pts, 1.2), c, w=.9)
    a.stroke([(-20, -24), (-6, -14), (6, -24), (18, -10)], BANNER_WINE[0], 1.6)
    icon(a, 19, -9, 5, "star", BANNER_WINE)
    for x in (-27, 26):
        a.shape(oval(x, -35, 2.6, 2.6), GOLD[0], w=.8)


def floor_lamp(a):
    a.glow(0, -66, 58, 58, GLOW, .5)
    a.shape(spline([(-12, 0), (-6, -6), (7, -6), (13, 0), (0, 3)], step=2), STONE[0], STONE[1])
    a.stroke([(0, -4), (2, -34), (-1, -60)], INK, 5.0, .9, .9)
    a.stroke([(0, -4), (2, -34), (-1, -60)], GOLD[1], 2.6, .9, .9)
    a.shape(spline([(-19, -56, 1), (-10, -78), (9, -80), (18, -57, 1), (0, -52)], step=2), "#d98a62", "#aa5e48", (-.14, -.1))
    a.stroke([(-13, -62), (-1, -59), (12, -63)], CREAM[0], 1.6)


def stone_owl(a):
    a.shape(hew([(-17, 0), (-15, -9), (15, -10), (17, -1)], 1.2), STONE[1], STONE[2])
    a.shape(spline([(-13, -10), (-16, -30), (-15, -48, 1), (-7, -41), (6, -42), (14, -50, 1), (16, -30), (12, -10)], step=2), STONE[0], STONE[1])
    for x in (-6, 6):
        a.shape(oval(x, -30, 5.4, 5.6), "#d8c8d0", w=1.0)
        a.shape(oval(x + .4, -29.4, 2.2, 2.5), INK, w=0)
    a.shape(spline([(-2.6, -26, 1), (2.6, -26, 1), (.4, -20, 1)], step=1.5), GOLD[1], w=.9)
    for y, x in ((-19, -5), (-15, 3), (-21, 8)):
        a.stroke([(x - 3, y), (x, y + 2.4), (x + 3, y - .4)], STONE[2], 1.2)


def potted_fern(a):
    for pts in ([(0, -18), (-12, -36), (-25, -34)], [(0, -18), (-6, -46), (-14, -54)], [(1, -18), (4, -50), (12, -56)],
                [(1, -18), (14, -38), (26, -36)], [(0, -18), (-17, -24), (-24, -16)], [(1, -18), (18, -24), (23, -15)]):
        vine(a, pts, LEAF, 6.4)
    a.shape(hew([(-13, -21), (14, -22), (9, 0), (-9, 1)], 1.2), CLAY[0], CLAY[1])
    a.stroke([(-11, -15), (0, -13), (11, -16)], CREAM[0], 1.6)


def topiary(a):
    a.shape(hew([(-14, -18), (14, -19), (11, 0), (-11, 1)], 1.2), STONE[0], STONE[1])
    a.stroke([(0, -16), (1, -34), (-1, -50)], "#6b4038", 3.4, .9, .9)
    shrub(a, 0, -20, 17, 14, LEAF, None, 0)
    shrub(a, 1, -46, 12, 10, PINE, None, 1)
    shrub(a, -1, -64, 8, 7, LEAF, None, 2)


def flower_barrow(a):
    beam(a, 16, -14, 38, -20, 4)
    a.shape(hew([(-28, -28), (24, -30), (19, -11), (-22, -10)], 1.6), WOOD[0], WOOD[1])
    for x, y, c in ((-18, -30, "#e59aa8"), (-4, -34, "#e8d2a0"), (10, -31, "#c9b8f0"), (-10, -28, "#d98a62"), (17, -34, "#e59aa8")):
        shrub(a, x, y + 6, 10, 8, LEAF, c, int(x) % 3)
    a.shape(oval(-13, -8, 9, 9), WOOD[1], WOOD[2])
    a.shape(oval(-13, -8, 4, 4), "#b98a68", w=.9)
    beam(a, 14, -12, 17, 1, 4)


def bench(a):
    for x in (-27, 24):
        beam(a, x, 1, x + 1, -20, 6)
    beam(a, -34, -13, 32, -15, 8)
    beam(a, -32, -27, 32, -30, 7)
    for x in (-30, 29):
        beam(a, x, -13, x + 2, -36, 4.6)
    a.shape(spline([(-22, -16), (-20, -24), (-8, -26), (-4, -17)], step=2), BANNER_PLUM[0], BANNER_PLUM[1])


def paper_lantern(a):
    a.glow(0, -52, 46, 46, GLOW, .55)
    a.stroke([(-14, 0), (-13, -40), (-9, -68), (3, -74)], INK, 4.8, .9, .7)
    a.stroke([(-14, 0), (-13, -40), (-9, -68), (3, -74)], WOOD[0], 2.4, .9, .7)
    a.stroke([(3, -74), (6, -66)], INK, 1.4)
    a.shape(spline([(0, -64), (-10, -54), (-9, -40), (1, -34), (14, -40), (17, -54), (10, -64)], step=2), GLOW, "#e8983c", (-.16, -.1))
    for dy in (-57, -49, -41):
        a.stroke([(-9, dy), (3, dy + 2.6), (15, dy - .6)], "#c9704c", 1.2)
    a.stroke([(3, -34), (4, -24), (2, -18)], BANNER_WINE[0], 2.6, .9, .3)


def training_banner(a):
    banner(a, 0, -52, 30, 50, BANNER_WINE, "star")


def music_box(a):
    a.shape(hew([(-20, 0), (-21, -17), (20, -19), (21, -1)], 1.2), "#7a4a5c", "#5a3048")
    a.shape(hew([(-21, -17), (-24, -38), (15, -42), (20, -19)], 1.2), "#8e5a6e", "#6c4058")
    a.shape(hew([(-17, -21), (-19, -34), (12, -37), (15, -23)], 1), "#8fbcac", "#5f8f89", w=1.0)
    a.shape(spline([(-2, -20), (-6, -30), (0, -34), (5, -29), (2, -20)], step=2), ROSE[0], ROSE[1], w=1.0)
    a.shape(oval(0, -38, 3.2, 3.4), "#f2d3b8", w=.9)
    a.shape(oval(0, -9, 4, 4), GOLD[0], GOLD[1], w=1.0)
    for x, y in ((22, -40), (30, -28)):
        a.shape(oval(x, y, 3.4, 2.8), INK, w=0)
        a.stroke([(x + 3, y), (x + 3.6, y - 12), (x + 9, y - 9)], INK, 1.6, .9, .4)


def bird_bath(a):
    a.shape(spline([(-15, 0, 1), (-7, -7), (-6, -28), (-11, -33, 1), (12, -34, 1), (7, -28), (8, -7), (15, -1, 1)], step=2), STONE[0], STONE[1])
    a.shape(spline([(-28, -38), (-16, -46), (14, -48), (28, -39), (16, -30), (-16, -30)], step=2), STONE[0], STONE[1])
    a.shape(oval(0, -40, 21, 5.4), "#6f9db0", "#57839c", w=1.0)
    a.stroke([(-10, -41), (-3, -42), (5, -40)], "#c2e2ea", 1.6)
    a.shape(spline([(8, -46), (10, -54), (17, -55), (23, -50, 1), (18, -50), (17, -45)], step=1.5), "#c98d5a", "#99603e", w=1.0)
    a.fill(oval(15, -51.6, 1.1, 1.2), INK)
    vine(a, [(-10, -6), (-9, -18), (-4, -26)], LEAF, 4.6)


def gardener_trophy(a):
    a.shape(hew([(-18, 0), (-16, -13), (15, -14), (18, -1)], 1), WOOD[0], WOOD[1])
    a.shape(hew([(-9, -5), (-8, -11), (8, -11), (9, -5)], .5, 3), GOLD[0], w=.8)
    a.shape(spline([(-5, -13), (-4, -22), (-15, -28), (-17, -44, 1), (16, -46, 1), (14, -29), (4, -22), (6, -13)], step=2), GOLD[0], GOLD[1])
    for s in (-1, 1):
        a.stroke([(s * 16, -40), (s * 25, -40), (s * 22, -31), (s * 12, -28)], GOLD[1], 3.0, .8, .8)
    a.stroke([(0, -45), (-2, -56), (4, -62)], LEAF[2], 2.6, .9, .5)
    for pts in ([(-1, -53), (-13, -60), (-12, -50)], [(2, -60), (8, -71), (15, -64)]):
        a.shape(spline(pts, step=1.5), LEAF[0], LEAF[1], w=1.0)
    icon(a, 0, -35, 5, "eye", BANNER_PLUM)


def keystone(a):
    a.shape(hew([(-19, 0), (-16, -9), (16, -10), (19, -1)], 1), STONE[1], STONE[2])
    a.shape(hew([(-13, -9), (-21, -46), (-2, -52), (20, -47), (13, -10)], 1.6), "#c6b0bc", STONE[1])
    icon(a, 0, -30, 11, "home", GOLD)
    a.stroke([(-14, -42), (-2, -45), (12, -43)], "#e8d8e0", 1.6)
    vine(a, [(14, -10), (18, -26), (13, -40)], LEAF, 4.4)


DECOR = {"armchair": armchair, "tea_table": tea_table, "moon_picture": moon_picture, "patch_map": patch_map, "floor_lamp": floor_lamp,
         "stone_owl": stone_owl, "potted_fern": potted_fern, "topiary": topiary, "flower_barrow": flower_barrow,
         "bench": bench, "paper_lantern": paper_lantern, "training_banner": training_banner, "music_box": music_box,
         "bird_bath": bird_bath, "gardener_trophy": gardener_trophy, "keystone": keystone}


# ---------------------------------------------------------------- quest things
def quest_key(a):
    a.glow(0, -8, 24, 20, GLOW, .5)
    a.stroke([(-6, -4), (6, -8), (16, -12)], INK, 5.4, .9, .9)
    a.stroke([(-6, -4), (6, -8), (16, -12)], GOLD[0], 2.8, .9, .9)
    a.stroke([(10, -10), (13, -4)], GOLD[0], 2.6)
    a.shape(oval(-10, -3, 6.4, 5.6), GOLD[0], GOLD[1])
    a.fill(oval(-10, -3, 2.4, 2.0), "#6c6450")


def rope_post(a):
    beam(a, 0, 1, -1, -66, 8)
    beam(a, -2, -62, 26, -68, 6)
    a.stroke([(22, -66), (24, -46), (21, -24)], "#8a6a46", 3.4, .9, .9)
    a.shape(spline([(15, -24), (27, -26), (25, -15), (17, -13)], step=2), BANNER_WINE[0], BANNER_WINE[1])


def hatch(a):
    a.shape(arch(0, 0, 40, 46), STONE[0], STONE[1])
    a.shape(arch(0, -2, 30, 36), WOOD[0], WOOD[1], w=1.1)
    for y in (-10, -24):
        a.stroke([(-13, y), (0, y - 1.6), (13, y)], "#4a3a48", 3.0, .8, .8)
    a.shape(oval(7, -18, 2.8, 2.8), GOLD[0], w=.9)


def dark_lamp(a, lit, charm):
    a.shape(spline([(-11, 0, 1), (-8, -7), (8, -8), (11, 0, 1), (0, 3)], step=2), STONE[0], STONE[1])
    a.shape(spline([(-3.4, -6, 1), (-2.4, -36), (-2.8, -58, 1), (2.8, -59, 1), (3.2, -34), (3.8, -7, 1)], step=3), "#5a3e58", "#402a42", (-.3, 0), w=1.2)
    if lit:
        a.glow(0, -68, 48, 48, GLOW, .6)
    a.shape(hew([(-9, -76), (9, -77), (7, -58), (-7, -57)], .8, 4), GLOW if lit else "#57486a", "#e8983c" if lit else "#3e3152", (-.2, -.1), w=1.2)
    a.shape(hew([(-13, -75), (-1, -86), (13, -77)], .8, 4), PLUM[1], PLUM[2])
    a.stroke([(3, -44), (13, -46), (13, -40)], INK, 1.8)
    if charm == "moon":
        a.shape(spline([(14, -40, 1), (20, -36), (18, -29), (11, -28, 1), (14, -33)], step=1.5), "#e8e0c0", w=1.0)
    elif charm == "bell":
        a.shape(spline([(9, -28, 1), (10, -36), (14, -40), (18, -36), (19, -28, 1)], step=1.5), GOLD[0], GOLD[1], w=1.0)
    else:
        icon(a, 14, -33, 7, "star")


def valve(a):
    a.stroke([(-18, -2), (-6, -4), (0, -16)], INK, 9, .95, .95)
    a.stroke([(-18, -2), (-6, -4), (0, -16)], "#8a9a98", 6, .95, .95)
    a.shape(oval(0, -23, 13, 11), "#a84b57", "#81343f")
    a.shape(oval(0, -23, 7.4, 6), "#6c6450", w=1.0)
    for t in (.3, 1.9, 3.5, 5.1):
        a.stroke([(0, -23), (cos(t) * 12, -23 + sin(t) * 10)], "#c4707a", 2.2, .9, .9)
    a.shape(oval(0, -23, 3, 2.8), GOLD[0], w=.9)


def spout(a, flowing):
    a.stroke([(0, 2), (-1, -20), (2, -30), (13, -30)], INK, 8.4, .95, .95)
    a.stroke([(0, 2), (-1, -20), (2, -30), (13, -30)], "#8a9a98", 5.4, .95, .95)
    if flowing:
        a.stroke([(15, -29), (23, -20), (25, -4)], "#8fc4dc", 4.4, .6, .9)
        for x, y in ((20, -6), (31, -5), (27, -12), (17, -2)):
            a.shape(oval(x, y, 2.4, 2.2), "#c2e2ea", w=.6)
    else:
        a.fill(oval(15, -27, 1.6, 2.4), "#6f9db0")


def blooms(a, open_):
    """A garden bed: parched until the water comes back."""
    a.shape(hew([(-46, 2), (-42, -14), (44, -16), (47, 1)], 2), "#6e4a40" if open_ else "#8a6c58", "#503430" if open_ else "#6e5244")
    for i, (x, h) in enumerate(((-34, 16), (-20, 24), (-6, 18), (8, 27), (21, 19), (35, 23), (-27, 9), (15, 10))):
        if open_:
            a.stroke([(x, -7), (x + 1.5, -7 - h * .5), (x + .4, -7 - h)], LEAF[2], 1.8)
            a.shape(spline([(x, -10), (x - 8, -16), (x - 1, -13)], step=1.5), LEAF[0], w=.8)
            c = ("#e59aa8", "#e8d2a0", "#c9b8f0", "#d98a62")[i % 4]
            a.shape(oval(x + .5, -8 - h, 5.2, 4.6), c, w=1.0)
            a.fill(oval(x + .5, -8 - h, 1.8, 1.6), GOLD[0])
        else:
            a.stroke([(x, -7), (x + 3, -7 - h * .5), (x + 9, -7 - h * .36)], "#8a7450", 1.8, .9, .3)


def rubble(a):
    """Weeds, a toppled pot and loose boards: what nobody has tidied."""
    for x, h, b in ((-30, 18, -7), (-22, 26, 3), (-14, 14, 8), (18, 22, -6), (28, 30, 4), (36, 15, 9)):
        a.shape(spline([(x - 2.6, 1, 1), (x + b * .4, -h * .6), (x + b, -h, 1), (x + 2.6, -h * .42), (x + 3, 1, 1)], step=2), "#8f8a5c", "#6c684a", (-.3, -.02), w=1.0)
    beam(a, -10, 4, 14, -3, 6)
    a.shape(spline([(2, -2), (6, -12), (16, -11), (17, -1)], step=2), CLAY[0], CLAY[1])


def boards(a):
    """Planks nailed over an opening."""
    beam(a, -30, -44, 30, -26, 9)
    beam(a, -28, -16, 31, -38, 9)
    beam(a, -31, -8, 28, -10, 8)
    for x, y in ((-25, -42), (24, -28), (-23, -18), (26, -36), (-25, -8), (22, -10)):
        a.fill(oval(x, y, 1.6, 1.6), "#3a2a36")


def bunting(a):
    """Restoration's flourish: a swag of little flags and two lanterns."""
    a.stroke([(-84, -30), (-44, -10), (0, -18), (42, -8), (86, -32)], INK, 2.0, .7, .7)
    for i, (x, y) in enumerate(((-72, -23), (-55, -14.6), (-36, -11.6), (-17, -15), (5, -17), (24, -12), (43, -9), (60, -15), (74, -23))):
        pal = (BANNER_WINE, GOLD, BANNER_PLUM)[i % 3]
        a.shape(spline([(x - 6, y, 1), (x + 6, y + .6, 1), (x + 1, y + 13, 1)], step=2), pal[0], pal[1], w=1.0)
    lantern(a, -88, -26, .9)
    lantern(a, 90, -28, .9)


def window_box(a):
    planter(a, 0, 0, 34, "#e59aa8")


def doorway_stone(a, awake):
    nowhere_buildings.lost_doorway(a)
    if awake:
        a.glow(0, -44, 54, 66, "#b8a8ff", .7)
        for x, y, r in ((-9, -52, 2.2), (6, -38, 1.6), (2, -66, 1.8), (10, -54, 1.2), (-4, -30, 1.4)):
            a.fill(oval(x, y, r, r), "#fff4d0")
    a.enlarge(.74)


def build(manifest):
    nowhere_folk.build(manifest)

    def save(name, draw, *extra):
        pen = Pen()
        draw(pen, *extra)
        pen.save(name, manifest)

    for name, draw in DECOR.items():
        save("deco_" + name, draw)
    for name, draw in (("quest_key", quest_key), ("quest_rope", rope_post), ("quest_hatch", hatch), ("quest_valve", valve),
                       ("rubble", rubble), ("boards", boards), ("bunting", bunting), ("window_box", window_box)):
        save(name, draw)
    for charm in ("moon", "bell", "star"):
        save(f"quest_lamp_{charm}0", dark_lamp, False, charm)
        save(f"quest_lamp_{charm}1", dark_lamp, True, charm)
    for on in (0, 1):
        save(f"quest_spout{on}", spout, bool(on))
        save(f"quest_bed{on}", blooms, bool(on))
        save(f"doorway{on}", doorway_stone, bool(on))
