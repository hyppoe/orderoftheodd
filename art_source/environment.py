"""Mechanisms, obstacles and terrain for the environmental systems, drawn contour by contour.

Objects are 64 x 64 with their ground anchor at (32, 48). `_on` is the used state.
    python art_source/environment.py
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from world import (Art, spline, plank, pebble, tuft, leaf, INK, STONE, STONE_DARK, STONE_LIT, WOOD, WOOD_DARK,  # noqa: E402
                   WOOD_LIT, RED, RED_DARK, HONEY, HONEY_DARK, CREAM, CREAM_DARK, TEAL, TEAL_DARK, TEAL_LIT, GLOW,
                   LEAF, LEAF_DARK, LEAF_LIT)

IRON, IRON_DARK = "#7b6863", "#56474a"
CLAY, CLAY_DARK = "#a5634d", "#7a4438"
PLUM, PLUM_DARK = "#8a6a8e", "#5f4668"
W = 1.35


def art(w=64, h=64):
    return Art(w, h, W, 3)


def blob(a, pts, colour, shade=None, weight=None, lift=(-.1, -.16)):
    a.shape(spline(pts, step=1.4), colour, shade, lift, weight=weight)


def fill(a, pts, colour, opacity=1.0):
    a.fill(spline(pts, step=1.6), colour, opacity)


def soil(a, rx=19, ry=6, colour="#7d6a45"):
    fill(a, [(32 - rx, 49), (32 - rx * .55, 49 - ry), (32 + rx * .2, 48 - ry * .9), (32 + rx, 48),
             (32 + rx * .5, 49 + ry * .8), (32 - rx * .4, 50 + ry * .7)], colour, .75)


def lever(on):
    a = art(); soil(a, 16, 5)
    blob(a, [(18, 49, 1), (20, 39), (27, 35.5), (39, 36.5), (45, 41), (46, 50, 1), (31, 52)], STONE_LIT, STONE)
    tip = (45, 19) if on else (19, 21)
    a.stroke([(31.5, 40), ((31.5 + tip[0]) / 2 + .8, (40 + tip[1]) / 2), tip], INK, 4.6, .9, .8)
    a.stroke([(31.5, 40), tip], WOOD_LIT, 2.4, .9, .8)
    x, y = tip
    blob(a, [(x - 5, y), (x - 2.5, y - 4.6), (x + 3, y - 4), (x + 5, y + .5), (x + 1, y + 4), (x - 3.6, y + 3)],
         TEAL_LIT if on else RED, TEAL if on else RED_DARK)
    a.stroke([(23, 44), (29, 43), (33, 45)], STONE_DARK, W * .8)
    tuft(a, 45, 52, 3)
    return a


def plate(on):
    a = art(); soil(a, 22, 7)
    drop = 2.6 if on else 0
    blob(a, [(12, 47), (17, 39), (31, 37), (47, 39.5), (52, 47), (45, 54), (29, 55.5), (16, 53)], STONE_DARK, "#4c4d52")
    blob(a, [(16, 45 + drop), (21, 39.5 + drop), (32, 38 + drop), (44, 40 + drop), (48, 45.5 + drop), (41, 50.5 + drop), (29, 51.5 + drop), (20, 50 + drop)],
         HONEY if on else STONE_LIT, HONEY_DARK if on else STONE)
    a.stroke([(25, 45 + drop), (32, 41.5 + drop), (40, 45 + drop), (33, 48 + drop), (26.5, 46.5 + drop)], INK, W * .8)
    return a


def wall(broken):
    a = art()
    soil(a, 24, 7)
    if broken:
        for x, y, rx, ry in ((14, 50, 7, 5), (24, 53, 5, 3.6), (48, 50, 8, 5.5), (39, 54, 4, 2.8), (55, 54, 3.4, 2.4)):
            blob(a, [(x - rx, y + 1), (x - rx * .5, y - ry), (x + rx * .5, y - ry * .8), (x + rx, y + .5), (x + rx * .2, y + ry * .7)], CLAY, CLAY_DARK)
        blob(a, [(6, 49, 1), (6.5, 33), (11, 35), (13.5, 41), (17, 49, 1)], CLAY, CLAY_DARK)
        blob(a, [(48, 49, 1), (50, 40), (53, 37), (55, 29), (59, 31), (58.5, 49, 1)], CLAY, CLAY_DARK)
        return a
    blob(a, [(6, 51, 1), (5.5, 20), (11, 14), (22, 11), (33, 13.5), (44, 10), (55, 14.5), (58.5, 22), (57.5, 50, 1), (33, 53)], CLAY, CLAY_DARK)
    for pts in ([(7, 25), (20, 23.6), (33, 26), (46, 23), (57, 25)], [(6.5, 38), (19, 39.5), (31, 37), (45, 39.6), (57, 37.5)]):
        a.stroke(pts, CLAY_DARK, W)
    for pts in ([(19, 13), (20.5, 23)], [(42, 12), (41, 23)], [(12, 26), (13, 38)], [(48, 25), (47, 38)], [(24, 39), (23, 50)], [(44, 40), (45.5, 50)]):
        a.stroke(pts, CLAY_DARK, W)
    a.stroke([(33, 13.5), (29, 22), (34, 27), (28, 35), (32, 40), (29.5, 46)], INK, W * 1.5)
    a.stroke([(34, 27), (40, 31), (39, 35)], INK, W)
    a.stroke([(28, 35), (21, 33)], INK, W * .8)
    tuft(a, 10, 52, 3.6); tuft(a, 53, 53, 2.8)
    return a


def block(on):
    a = art(); soil(a, 20, 6)
    blob(a, [(13, 52, 1), (11.5, 28), (16, 19, 1), (34, 16.5), (49, 19.5, 1), (52, 30), (51, 51, 1), (33, 55)], STONE_LIT, STONE)
    blob(a, [(15.5, 26), (31, 24), (48, 25.5), (47, 46), (32, 49), (17, 47)], STONE, STONE_DARK, weight=W * .7)
    a.stroke([(24, 33), (32, 29.5), (40, 34), (31, 41), (24.5, 36)], HONEY, W * 1.3)
    a.stroke([(19, 30), (21, 33)], STONE_DARK, W)
    tuft(a, 49, 54, 3)
    return a


def bramble(burnt):
    a = art(); soil(a, 24, 7)
    if burnt:
        fill(a, [(10, 51), (18, 45), (30, 47), (43, 44), (55, 50), (40, 55), (22, 55)], "#4a3a36", .9)
        for x, y, h in ((17, 49, 11), (31, 50, 15), (44, 49, 9)):
            a.stroke([(x, y), (x - 1.5, y - h * .55), (x + 2, y - h)], "#3a2b2a", 2.6, .9, .2)
        for x, y in ((24, 52), (39, 51), (50, 52)):
            fill(a, [(x - 2, y), (x, y - 1.6), (x + 2.2, y), (x, y + 1)], HONEY_DARK, .9)
        return a
    for pts in ([(9, 52), (15, 30), (29, 24), (39, 38), (52, 50)], [(17, 53), (33, 33), (30, 16), (43, 14), (48, 24)],
                [(54, 53), (44, 34), (27, 40), (16, 22), (22, 14)], [(12, 44), (30, 48), (46, 41), (56, 30)]):
        a.stroke(pts, INK, 4.4, .7, .25)
        a.stroke(pts, "#8a6540", 2.4, .7, .2)
    for x, y, n, t in ((17, 27, 8, -2.4), (30, 17, 9, -1.2), (45, 18, 8, -.3), (52, 34, 7, .4), (22, 42, 8, 2.8), (39, 30, 9, -2.0), (33, 45, 7, 1.2), (13, 38, 7, 3.0)):
        leaf(a, x, y, n, t, LEAF, True)
    for x, y in ((24, 31), (42, 45), (38, 20)):
        blob(a, [(x - 2.2, y), (x, y - 2.4), (x + 2.4, y - .3), (x + .3, y + 2.2)], RED, RED_DARK, weight=W * .6)
    return a


def coil(on):
    a = art(); soil(a, 18, 6)
    blob(a, [(17, 52, 1), (18, 36), (23, 32), (42, 32.5), (47, 37), (48, 51, 1), (32, 54)], IRON, IRON_DARK)
    for y in (29, 24.5, 20):
        blob(a, [(23, y), (32, y - 3), (42, y + .4), (33, y + 3.4)], HONEY, HONEY_DARK, weight=W * .8)
    blob(a, [(27, 14), (31, 9), (37, 10), (39, 15), (33, 18)], GLOW if on else "#a89b8a", HONEY if on else "#776c64")
    a.stroke([(21, 43), (26, 42), (25, 47)], INK, W)
    blob(a, [(33, 40), (39, 39), (36, 45, 1), (40, 45), (33, 52, 1), (34.5, 46), (31, 46, 1)], GLOW if on else "#8d8078", weight=W * .7)
    if on:
        for pts in ([(24, 12), (19, 9), (21, 6), (15, 4)], [(41, 12), (47, 10), (45, 6), (52, 5)], [(33, 7), (34, 3), (31, 1)]):
            a.stroke(pts, GLOW, 2.2, .9, .2, True)
    return a


def lamp(on):
    a = art(); soil(a, 14, 5)
    a.stroke([(31, 50), (29, 39), (33, 29), (31.5, 24)], INK, 4.6, .9, .7)
    a.stroke([(31, 50), (29, 39), (33, 29), (31.5, 24)], LEAF, 2.4, .9, .7)
    leaf(a, 29.5, 42, 13, -2.8, LEAF, True); leaf(a, 31, 36, 11, -.5, LEAF_DARK, True)
    if on:
        for x, y, n, t in ((31, 21, 15, 3.3), (31, 20, 16, -2.2), (32, 20, 17, -1.35), (33, 21, 15, -.5), (32, 22, 13, .35)):
            leaf(a, x, y, n, t, CREAM, True)
        blob(a, [(27, 21), (31, 17), (36, 19.5), (35, 24), (29, 24.5)], GLOW, HONEY)
    else:
        blob(a, [(24, 24), (25, 14), (31.5, 7, 1), (38, 15), (37.5, 23), (31, 27)], PLUM, PLUM_DARK)
        a.stroke([(31.5, 8), (29, 17), (31, 26)], INK, W * .8)
        a.stroke([(32, 9), (35, 18)], PLUM_DARK, W * .8)
    return a


def marks(on):
    a = art()
    colour = GLOW if on else TEAL_LIT
    fill(a, [(10, 47), (18, 37), (33, 34), (49, 38), (55, 47), (45, 55), (26, 56)], colour, .16 if on else .09)
    for pts in ([(16, 47), (22, 40), (26, 48), (19, 51)], [(30, 40), (34, 36), (38, 41), (33, 46), (36, 51)],
                [(43, 41), (48, 46), (41, 48), (46, 52)], [(23, 54), (30, 52), (33, 55)]):
        a.stroke(pts, colour, 2.3 if on else 1.7, .3, .1)
    if on:
        for x, y in ((14, 36), (50, 33), (32, 27)):
            a.stroke([(x, y - 3), (x + .4, y + 3)], CREAM, 1.6)
            a.stroke([(x - 3, y), (x + 3, y - .5)], CREAM, 1.6)
    return a


def basin(on):
    a = art(); soil(a, 16, 5)
    blob(a, [(23, 52, 1), (26, 42), (28, 34), (37, 34), (39, 43), (43, 52, 1), (32, 54)], STONE_LIT, STONE)
    blob(a, [(16, 27), (24, 22), (40, 22.5), (49, 27.5), (45, 35), (33, 38), (21, 35)], STONE_LIT, STONE)
    fill(a, [(20, 27.5), (27, 24.5), (39, 25), (45, 28), (38, 31), (26, 31)], "#4a3c40")
    if on:
        blob(a, [(22, 28), (24, 18), (28, 21, 1), (30, 7, 1), (35, 17), (39, 12, 1), (43, 27), (33, 30)], GLOW, HONEY, weight=W * .7)
    else:
        a.stroke([(27, 28), (32, 26.5), (37, 28.5)], STONE_DARK, W)
    a.stroke([(21, 33), (32, 35), (43, 32)], STONE_DARK, W * .8)
    return a


def veil():
    a = art(96, 48)
    fill(a, [(3, 44), (7, 20), (14, 27), (20, 6), (29, 19), (38, 3), (46, 17), (56, 5), (62, 22), (72, 8), (79, 25), (88, 13), (93, 44), (70, 40), (50, 46), (28, 41)], "#a9d8d2", .48)
    fill(a, [(11, 43), (18, 24), (26, 33), (37, 14), (47, 31), (59, 17), (68, 33), (80, 27), (85, 43), (60, 39), (40, 43)], "#d9f2e6", .5)
    for pts in ([(14, 42), (17, 30), (13, 19)], [(33, 40), (30, 27), (37, 13)], [(52, 43), (57, 29), (53, 16)], [(74, 40), (71, 28), (78, 17)]):
        a.stroke(pts, "#eefcf2", 1.8, .3, .05)
    return a


def crack(on):
    a = art(); soil(a, 18, 6)
    blob(a, [(12, 51, 1), (13, 30), (20, 21), (34, 18), (46, 23), (52, 34), (52.5, 50, 1), (33, 53)], STONE_LIT, STONE)
    blob(a, [(25, 51, 1), (26, 42), (30, 35), (35, 37), (37, 43), (41, 50, 1), (33, 52)], "#33262c", weight=W)
    a.stroke([(31, 35), (29, 28), (33, 24)], INK, W)
    a.stroke([(37, 43), (44, 38)], INK, W * .8)
    a.stroke([(18, 33), (23, 34), (24, 39)], STONE_DARK, W)
    tuft(a, 15, 53, 3.4); tuft(a, 46, 54, 2.8)
    return a


def door(on):
    a = art()
    soil(a, 20, 6)
    blob(a, [(12, 52, 1), (12, 22), (19, 11), (32, 7), (45, 12), (51, 23), (52, 51, 1), (46, 51, 1), (45.5, 24), (32, 14), (19, 24), (18, 52, 1)], STONE_LIT, STONE)
    blob(a, [(18, 46.5, 1), (19, 24), (25, 16.5), (32, 14), (40, 17), (45.5, 25), (46, 46, 1)], WOOD, WOOD_DARK)
    for x in (25.5, 33, 39.5):
        a.stroke([(x, 18), (x + .8, 32), (x, 45)], WOOD_DARK, W)
    a.stroke([(19, 30), (32, 29), (45, 31)], IRON_DARK, 2.4)
    blob(a, [(37.5, 34), (40.5, 32.5), (42, 36), (39, 37.5)], HONEY, HONEY_DARK, weight=W * .7)
    fill(a, [(19, 47), (32, 46), (45.5, 46.5), (45.5, 51.5), (32, 52), (18.5, 51.5)], "#2f232a")
    return a


def mound(on):
    a = art(); soil(a, 23, 7, "#8a6c45")
    if on:
        blob(a, [(12, 48), (18, 38), (32, 34.5), (47, 39), (53, 48), (43, 55), (22, 55)], "#8a6a4a", "#664b37")
        blob(a, [(20, 47), (24, 41), (33, 39), (42, 42), (45, 48), (38, 52), (26, 52)], "#2e2026", weight=W)
        for x, y in ((13, 53), (50, 53), (46, 35), (17, 36)):
            pebble(a, x, y, 3.4, 2.4)
        return a
    blob(a, [(13, 51, 1), (18, 42), (25, 36), (33, 33.5), (41, 37), (48, 44), (52, 51, 1), (33, 54)], "#9a7851", "#73563c")
    for pts in ([(22, 46), (27, 41), (30, 42)], [(36, 39), (40, 45), (45, 46)], [(25, 50), (33, 47)]):
        a.stroke(pts, "#5d442f", W)
    pebble(a, 22, 52, 3, 2); pebble(a, 43, 53, 3.6, 2.4)
    tuft(a, 33, 34, 3.6)
    return a


def cache(on):
    a = art(); soil(a, 20, 6, "#8a6c45")
    if not on:
        blob(a, [(18, 50), (23, 43), (33, 41), (43, 45), (47, 51), (33, 54)], "#9a7851", "#73563c")
        a.stroke([(30, 38), (31, 44)], GLOW, 1.8)
        a.stroke([(27, 41), (34.5, 40.5)], GLOW, 1.8)
        return a
    blob(a, [(17, 52, 1), (18, 36), (32, 34), (46, 36.5), (46.5, 51, 1), (32, 54)], WOOD, WOOD_DARK)
    blob(a, [(18, 36), (16, 24), (30, 21), (44, 23), (46, 36), (32, 34)], WOOD_LIT, WOOD)
    fill(a, [(20, 36), (32, 34.8), (44, 36.4), (33, 40)], "#3f2c30")
    blob(a, [(24, 37), (28, 31), (33, 35), (38, 30), (42, 37), (33, 39)], GLOW, HONEY, weight=W * .7)
    a.stroke([(31.5, 40), (31.8, 52)], IRON_DARK, 2.6)
    return a


def eye(on):
    a = art(); soil(a, 16, 5)
    blob(a, [(19, 52, 1), (20, 24), (25, 14), (33, 11), (42, 15), (45, 26), (45, 51, 1), (32, 54)], STONE_LIT, STONE)
    blob(a, [(22, 27), (27, 20), (34, 19), (42, 27), (35, 33), (27, 33)], "#3f2c30", weight=W * .8)
    if on:
        blob(a, [(26, 27), (30, 22.5), (37, 23), (38, 28), (32, 31)], GLOW, HONEY, weight=0)
        a.stroke([(32, 23), (32.4, 30)], INK, W * 1.2)
    else:
        a.stroke([(25, 27), (32, 29), (39, 26.5)], STONE_LIT, W * 1.2)
    a.stroke([(26, 41), (32, 39), (38, 42)], STONE_DARK, W)
    tuft(a, 21, 53, 3)
    return a


def spitter(on):
    a = art(); soil(a, 17, 6)
    blob(a, [(16, 52, 1), (15, 27), (23, 17), (37, 15), (47, 23), (49, 36), (48, 51, 1), (32, 54.5)], STONE, STONE_DARK)
    blob(a, [(33, 31), (43, 28), (50, 33), (48, 41), (39, 43), (33, 39)], "#33262c", weight=W)
    a.stroke([(23, 27), (28, 25.5), (31, 28)], INK, W * 1.3)
    a.stroke([(37, 23), (42, 22), (44, 25)], INK, W * 1.3)
    if on:
        blob(a, [(38, 36), (42, 32), (47, 35), (44, 40), (40, 40)], GLOW, HONEY, weight=0)
    a.stroke([(20, 40), (25, 44), (23, 48)], STONE_DARK, W)
    return a


def drum(on):
    a = art(); soil(a, 18, 6)
    blob(a, [(16, 31), (18, 49, 1), (32, 54), (47, 48, 1), (48, 30), (32, 27)], RED, RED_DARK)
    blob(a, [(15.5, 31), (21, 25), (33, 22.5), (44, 25), (49, 30.5), (43, 36), (31, 38), (21, 36)], GLOW if on else CREAM, HONEY if on else CREAM_DARK)
    for pts in ([(19, 37), (23, 50), (28, 39), (33, 52), (38, 39), (43, 49), (46, 35)],):
        a.stroke(pts, CREAM_DARK, W, .6, .6, True)
    a.stroke([(27, 30), (33, 27.5), (38, 31), (31, 32.5)], INK, W * .8)
    return a


def pane(broken):
    a = art(); soil(a, 18, 6)
    plank(a, 14.5, 54, 13.6, 12, 5)
    plank(a, 49, 54, 50.5, 13, 5)
    plank(a, 9, 14.5, 55, 11.5, 5.4)
    if broken:
        for pts in ([(16, 14), (25, 14), (18, 27)], [(39, 13), (48, 13), (47, 30)], [(18, 52), (22, 43), (27, 53)], [(34, 53), (41, 47), (46, 52)]):
            blob(a, [(p[0], p[1], 1) for p in pts], TEAL_LIT, weight=W * .6)
        return a
    blob(a, [(16, 16, 1), (32, 14.5), (47.5, 14, 1), (47, 35), (48, 50, 1), (32, 52), (16.5, 51, 1), (17, 33)], TEAL_LIT, TEAL, weight=W * .7)
    a.stroke([(21, 30), (30, 20)], "#dcf3e6", 2.6)
    a.stroke([(23, 39), (41, 21)], "#dcf3e6", 1.5)
    a.stroke([(36, 14.5), (33, 26), (38, 31), (34, 40)], INK, W * .7)
    return a


def grave(on):
    a = art(); soil(a, 18, 6)
    blob(a, [(20, 51, 1), (19.5, 30), (23, 22), (30, 18.5), (38, 20), (43.5, 27), (44, 50.5, 1), (32, 53)], STONE_LIT, STONE)
    a.stroke([(31.5, 25), (32.5, 39)], STONE_DARK, 2.4)
    a.stroke([(26.5, 30), (37.5, 29)], STONE_DARK, 2.4)
    a.stroke([(25, 45), (31, 44), (38, 46)], STONE_DARK, W * .8)
    tuft(a, 19, 53, 3.6); tuft(a, 45, 52, 3)
    if on:
        blob(a, [(42, 24), (44, 13), (49, 9), (54, 13), (54, 21), (51, 25), (52, 31, 1), (47, 28)], "#cbeee0", "#98c8c0", weight=W * .7)
        for x in (46.5, 51):
            a.stroke([(x, 15), (x + .2, 18)], INK, W * 1.1)
    return a


def conch(on):
    a = art(); soil(a, 18, 6)
    blob(a, [(21, 52, 1), (23, 40), (31, 37), (40, 39.5), (43, 52, 1), (32, 54)], STONE_LIT, STONE)
    blob(a, [(12, 36), (17, 25), (27, 17), (40, 17), (49, 25), (48, 35), (39, 41), (27, 40)], "#d9a08c", "#b0705f")
    blob(a, [(30, 27), (38, 24), (45, 29), (41, 36), (33, 35)], "#f3cdb8", "#d9a08c", weight=W * .7)
    a.stroke([(18, 32), (24, 24), (34, 20), (43, 23)], "#8a4f48", W)
    a.stroke([(15, 36), (22, 34), (28, 37)], "#8a4f48", W)
    if on:
        for k in (0, 6, 12):
            a.stroke([(50 + k * .5, 22 - k * .4), (54 + k * .5, 29), (50 + k * .5, 37 + k * .3)], TEAL_LIT, 1.9)
    return a


def pot(on):
    a = art(); soil(a, 14, 5)
    blob(a, [(22, 52, 1), (17, 41), (19, 31), (26, 27), (25, 22), (39, 21.5), (38.5, 27), (45, 32), (47, 42), (42, 52, 1), (32, 54)], CLAY, CLAY_DARK)
    blob(a, [(22, 21), (32, 18.5), (42, 20.5), (33, 24)], CLAY, CLAY_DARK)
    a.stroke([(19, 36), (32, 39), (46, 35)], CREAM_DARK, 2.2)
    if on:
        for x in (27, 37):
            blob(a, [(x - 2.6, 32), (x, 29), (x + 2.6, 32), (x, 34.5)], "#d9f6e8", weight=W * .7)
    else:
        a.stroke([(25, 44), (30, 46), (29, 49)], CLAY_DARK, W)
    return a


def chime(on):
    """The reward post: a little bell that rings once."""
    a = art(); soil(a, 14, 5)
    plank(a, 24, 54, 23, 17, 5)
    a.stroke([(22, 18), (32, 13.5), (42, 17)], INK, 4.4, .8, .5)
    a.stroke([(22, 18), (32, 13.5), (42, 17)], WOOD_LIT, 2.2, .8, .5)
    dx = 2.5 if on else 0
    blob(a, [(34 + dx, 24), (39 + dx, 18), (45 + dx, 22), (46 + dx, 32), (49 + dx, 35, 1), (32 + dx, 36, 1), (35 + dx, 31)], HONEY, HONEY_DARK)
    a.stroke([(40.5 + dx, 36), (41 + dx, 41)], INK, W * 1.6)
    tuft(a, 26, 55, 3)
    return a


def reset(on):
    a = art(); soil(a, 15, 5)
    plank(a, 31, 54, 32.5, 28, 7)
    blob(a, [(17, 20), (23, 9), (38, 7), (48, 17), (44, 29), (31, 33), (20, 29)], TEAL_LIT, TEAL)
    a.stroke([(40, 16), (31, 12), (23, 19), (26, 27), (36, 27), (41, 22)], CREAM, 2.6)
    a.stroke([(36.5, 23), (41.5, 21.5), (43, 27)], CREAM, 2.6)
    tuft(a, 25, 55, 3.2)
    return a


def pool_tile(deep):
    a = art(128, 80)
    edge = [(4, 14), (22, 5), (50, 7.5), (78, 3), (108, 6), (123, 17), (121, 44), (125, 64), (108, 75), (80, 72), (52, 77), (20, 73), (5, 62), (8, 38)]
    blob(a, edge, "#3f6f77" if deep else "#7fb0a4", "#2f545f" if deep else "#5f968f", weight=W * 1.3, lift=(.03, .1))
    light = TEAL_LIT if deep else "#d5ecd6"
    for pts in ([(18, 22), (28, 19), (38, 22)], [(70, 17), (84, 20), (95, 16)], [(40, 42), (52, 39), (66, 43)], [(88, 52), (99, 49), (108, 53)], [(20, 58), (32, 61), (43, 57)]):
        a.stroke(pts, light, 1.8, .2, .1)
    if not deep:
        for x, y in ((28, 40), (76, 33), (58, 61), (104, 32), (90, 66)):
            pebble(a, x, y, 5.5, 3.4)
    return a


def gap_tile():
    a = art(128, 80)
    blob(a, [(3, 16), (20, 4), (47, 10), (76, 3), (105, 9), (124, 15), (119, 42), (126, 66), (104, 76), (82, 69), (50, 77), (22, 70), (4, 64), (9, 40)], "#5d4738", "#31222a", weight=W * 1.6, lift=(.02, .16))
    fill(a, [(14, 30), (34, 22), (66, 27), (96, 21), (115, 33), (110, 58), (78, 62), (46, 66), (18, 56)], "#241820")
    for pts in ([(12, 18), (17, 30), (14, 37)], [(46, 11), (50, 22)], [(98, 12), (94, 20), (99, 27)], [(117, 46), (108, 52)]):
        a.stroke(pts, "#8a6c50", 2.0)
    return a


def fence():
    a = art(64, 40)
    for x, top, lean in ((7, 8, .8), (23, 5, -.6), (41, 9, .4), (57, 6, -.9)):
        blob(a, [(x - 4.6, 37, 1), (x - 4 + lean, top + 4), (x + lean, top, 1), (x + 4.4 + lean, top + 5), (x + 4.6, 36.5, 1)], WOOD_LIT, WOOD)
    plank(a, 0, 18, 64, 16.5, 4.6)
    plank(a, 0, 29.5, 64, 30.5, 4.6)
    return a


def plankway():
    a = art(96, 48)
    for y, x0, x1 in ((8, 6, 89), (19, 3, 92), (30, 7, 90), (41, 4, 86)):
        blob(a, [(x0, y - 4.6, 1), (48, y - 5.4), (x1, y - 4, 1), (x1 + 1.6, y + 4, 1), (47, y + 5.2), (x0 - 1, y + 4.4, 1)], WOOD_LIT, WOOD)
        a.stroke([(x0 + 14, y), (x0 + 30, y + .8)], WOOD_DARK, W * .8)
        for x in (x0 + 5, x1 - 5):
            a.stroke([(x, y - .5), (x + 1, y + .5)], INK, 2.2)
    return a


def shadow_mark():
    """A padlock drawn for guests not yet met."""
    a = art(24, 24)
    a.stroke([(7, 12), (7.6, 5), (12, 3), (16.6, 5.6), (17, 12)], INK, 3.6, .9, .9)
    a.stroke([(7, 12), (7.6, 5), (12, 3), (16.6, 5.6), (17, 12)], "#c9b08a", 1.8, .9, .9)
    blob(a, [(4, 11), (12, 9.5), (20.5, 11), (19.6, 21), (12, 22.5), (4.6, 20.5)], HONEY, HONEY_DARK)
    a.stroke([(12, 14), (12.3, 18)], INK, 2.4)
    return a


STATEFUL = {"lever": lever, "plate": plate, "wall": wall, "block": block, "bramble": bramble, "coil": coil, "lamp": lamp,
            "marks": marks, "basin": basin, "crack": crack, "door": door, "mound": mound, "cache": cache, "eye": eye,
            "spitter": spitter, "drum": drum, "pane": pane, "grave": grave, "conch": conch, "pot": pot, "chime": chime, "reset": reset}

if __name__ == "__main__":
    for name, draw in STATEFUL.items():
        draw(False).save("illustrated/env_" + name)
        draw(True).save("illustrated/env_" + name + "_on")
    for name, drawing in (("veil", veil()), ("deep", pool_tile(True)), ("shallow", pool_tile(False)), ("gap", gap_tile()),
                          ("fence", fence()), ("plankway", plankway()), ("lock", shadow_mark())):
        drawing.save("illustrated/env_" + name)
    print("environment art written")
